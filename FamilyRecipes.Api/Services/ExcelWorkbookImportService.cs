using System.Data;
using System.Security.Cryptography;
using FamilyRecipes.Api.Data;
using FamilyRecipes.Api.Entities;
using Microsoft.EntityFrameworkCore;

namespace FamilyRecipes.Api.Services;

public sealed record WorkbookImportResult(int BatchId,bool AlreadyImported,int ScheduleRows,int CompositionRows,int ShoppingRows,int WeeklyRows,int IncompleteDishes);

/// <summary>Persists workbook source facts only for the authenticated household in TenantContext.</summary>
public sealed class ExcelWorkbookImportService(FamilyRecipesContext db,TenantContext tenant,WorkbookImportParser parser)
{
    public async Task<WorkbookImportResult> ImportAsync(Stream workbookStream,string suppliedFileName,CancellationToken ct)
    {
        if(tenant.HouseholdId is not int householdId||householdId<=0||!tenant.IsAuthenticated)
            throw new UnauthorizedAccessException("An authenticated household context is required.");
        var sourceFile=Path.GetFileName(suppliedFileName.Replace('\\','/'));
        if(string.IsNullOrWhiteSpace(sourceFile)||sourceFile.Length>260)
            throw new InvalidDataException("A valid workbook filename is required.");

        using var buffer=new MemoryStream();
        await workbookStream.CopyToAsync(buffer,ct);
        if(buffer.Length is < 4 or > 15_000_000)throw new InvalidDataException("The workbook must be between 4 bytes and 15 MB.");
        buffer.Position=0;
        if(buffer.ReadByte()!=0x50||buffer.ReadByte()!=0x4b)throw new InvalidDataException("Only an .xlsx workbook is supported.");
        buffer.Position=0;
        var hash=Convert.ToHexString(SHA256.HashData(buffer.ToArray())).ToLowerInvariant();
        buffer.Position=0;
        var data=parser.Parse(buffer);
        if(data.Schedule.Count==0&&data.Compositions.Count==0&&data.Shopping.Count==0&&data.Weekly.Count==0)
            throw new InvalidDataException("The workbook contains no importable menu or shopping rows.");

        await using var transaction=await db.Database.BeginTransactionAsync(IsolationLevel.Serializable,ct);
        var lockResource=$"FamilyRecipes.ExcelImport:{householdId}:{hash}";
        await db.Database.ExecuteSqlInterpolatedAsync($"DECLARE @lockResult int; EXEC @lockResult=sys.sp_getapplock @Resource={lockResource},@LockMode=N'Exclusive',@LockOwner=N'Transaction',@LockTimeout=15000; IF @lockResult<0 THROW 58100,'Could not acquire the workbook import lock.',1;",ct);
        var existing=await db.SourceImportBatches.AsNoTracking().FirstOrDefaultAsync(x=>x.HouseholdId==householdId&&x.SourceFile==sourceFile&&x.SourceHash==hash,ct);
        if(existing is not null)
        {
            await transaction.CommitAsync(ct);
            return new WorkbookImportResult(existing.Id,true,0,0,0,0,0);
        }

        var categoryKeys=data.Dishes.Select(x=>x.CategoryKey).Distinct(StringComparer.Ordinal).ToList();
        var categories=await db.DishCategories.Where(x=>categoryKeys.Contains(x.Key)).ToDictionaryAsync(x=>x.Key,x=>x.Id,ct);
        if(categoryKeys.Any(x=>!categories.ContainsKey(x)))
            throw new InvalidDataException("The database is missing a required dish category. Import was rolled back.");

        var batch=new SourceImportBatch
        {
            HouseholdId=householdId,SourceFile=sourceFile,SourceHash=hash,
            Notes="Imported through the authenticated API. Workbook facts are retained as source references; no complete recipe or current price is inferred."
        };
        db.SourceImportBatches.Add(batch);
        await db.SaveChangesAsync(ct);

        var names=data.Dishes.Select(x=>x.Name).Distinct(StringComparer.OrdinalIgnoreCase).ToList();
        var existingDishes=await db.Dishes.Where(x=>names.Contains(x.Name)).ToListAsync(ct);
        var dishMap=new Dictionary<string,Dish>(StringComparer.OrdinalIgnoreCase);
        foreach(var dish in existingDishes)
        {
            var categoryKey=await db.DishCategories.Where(c=>c.Id==dish.CategoryId).Select(c=>c.Key).FirstOrDefaultAsync(ct);
            if(categoryKey is not null)dishMap[$"{categoryKey}|{dish.Name}"]=dish;
        }
        var newDishes=new List<Dish>();
        foreach(var reference in data.Dishes)
        {
            var key=$"{reference.CategoryKey}|{reference.Name}";
            if(dishMap.ContainsKey(key))continue;
            var dish=new Dish
            {
                Name=reference.Name,CategoryId=categories[reference.CategoryKey],Status="NeedsCompletion",IsActive=true,
                Description="Импортированная запись источника. Рецептура требует подтверждения.",Source=sourceFile
            };
            dishMap[key]=dish;newDishes.Add(dish);
        }
        if(newDishes.Count>0)
        {
            db.Dishes.AddRange(newDishes);
            await db.SaveChangesAsync(ct);
        }

        db.ImportedMenuSchedule.AddRange(data.Schedule.Select(row=>new ImportedMenuSchedule
        {
            HouseholdId=householdId,BatchId=batch.Id,Worksheet="на месяц",SourceRow=row.SourceRow,SourceColumn=row.SourceColumn,
            PlannedDate=row.PlannedDate,MealTypeKey=row.MealTypeKey,RawText=row.RawText,DishName=row.DishName,PreparationNote=row.PreparationNote
        }));
        db.ImportedShoppingReferences.AddRange(data.Shopping.Select(row=>new ImportedShoppingReference
        {
            HouseholdId=householdId,BatchId=batch.Id,Worksheet="список покупок",SourceRow=row.SourceRow,Category=row.Category,
            ProductName=row.ProductName,RawQuantity=row.RawQuantity,Quantity=row.Quantity,Unit=row.Unit,UnitPrice=row.UnitPrice,
            Formula=row.Formula,CalculatedLineTotal=row.CalculatedLineTotal
        }));
        db.ImportedWeeklyShoppingItems.AddRange(data.Weekly.Select(row=>new ImportedWeeklyShoppingItem
        {
            HouseholdId=householdId,BatchId=batch.Id,SourceRow=row.SourceRow,WeekNumber=row.WeekNumber,WeekLabel=row.WeekLabel,
            ProductName=row.ProductName,QuantityText=row.QuantityText,Purpose=row.Purpose
        }));

        var compositions=new List<DishSourceComposition>();
        foreach(var row in data.Compositions)
        {
            var dish=dishMap[$"Salads|{row.Name}"];
            compositions.Add(new DishSourceComposition{HouseholdId=householdId,DishId=dish.Id,BatchId=batch.Id,Worksheet="салаты",SourceRow=row.SourceRow,RawComposition=row.Composition,PreparationTimeText=row.PreparationTime});
        }
        db.DishSourceCompositions.AddRange(compositions);

        var pricedRows=data.Shopping.Where(x=>x.UnitPrice.HasValue&&!string.IsNullOrWhiteSpace(x.Unit)).ToList();
        var ingredients=new Dictionary<string,CatalogIngredient>(StringComparer.OrdinalIgnoreCase);
        if(pricedRows.Count>0)
        {
            var normalizedNames=pricedRows.Select(x=>(x.ProductName.Length>150?x.ProductName[..150]:x.ProductName).Trim()).Where(x=>!string.IsNullOrEmpty(x)).Distinct(StringComparer.OrdinalIgnoreCase).ToList();
            foreach(var ingredient in await db.IngredientCatalog.Where(x=>normalizedNames.Contains(x.Name)).ToListAsync(ct))ingredients[ingredient.Name]=ingredient;
            // Categories of the existing catalog rows are already set by the migrations; new rows are
            // classified by name so the shopping list keeps working grouped by category.
            var categoriesByName=(await db.IngredientCategories.AsNoTracking().ToListAsync(ct)).GroupBy(x=>x.Name).ToDictionary(g=>g.Key,g=>g.First());
            foreach(var name in normalizedNames)
            {
                if(ingredients.ContainsKey(name))continue;
                var sampleRow=pricedRows.First(x=>string.Equals((x.ProductName.Length>150?x.ProductName[..150]:x.ProductName).Trim(),name,StringComparison.OrdinalIgnoreCase));
                var unit=sampleRow.Unit!;
                var ingredient=new CatalogIngredient{Name=name,DefaultUnit=unit,AveragePrice=null,PriceUnit=null,IsActive=true};
                var categoryName=IngredientClassifier.Classify(name);
                if(categoryName is not null&&categoriesByName.TryGetValue(categoryName,out var category))ingredient.CategoryId=category.Id;
                ingredients[name]=ingredient;db.IngredientCatalog.Add(ingredient);
            }
            await db.SaveChangesAsync(ct);
            db.IngredientPriceHistory.AddRange(pricedRows.Select(row=>
            {
                var rawName=row.ProductName.Length>150?row.ProductName[..150]:row.ProductName;
                var ingredientName=rawName.Trim();
                return new IngredientPriceHistory{HouseholdId=householdId,IngredientId=ingredients[ingredientName].Id,Price=row.UnitPrice!.Value,PriceUnit=row.Unit!,PricePeriod="Исходная таблица",SourceBatchId=batch.Id,SourceSheet="список покупок",SourceRow=row.SourceRow};
            }));
        }

        await db.SaveChangesAsync(ct);
        await transaction.CommitAsync(ct);
        return new WorkbookImportResult(batch.Id,false,data.Schedule.Count,compositions.Count,data.Shopping.Count,data.Weekly.Count,newDishes.Count);
    }
}
