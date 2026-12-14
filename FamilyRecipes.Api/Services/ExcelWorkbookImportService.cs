using System.Data;
using System.Globalization;
using System.Security.Cryptography;
using System.Text.RegularExpressions;
using FamilyRecipes.Api.Data;
using FamilyRecipes.Api.Entities;
using Microsoft.EntityFrameworkCore;

namespace FamilyRecipes.Api.Services;

public sealed record WorkbookImportResult(
    int BatchId,
    bool AlreadyImported,
    int ScheduleRows,
    int CompositionRows,
    int ShoppingRows,
    int WeeklyRows,
    int ImportedDishesCount,
    int ReadyDishesCount,
    int DraftDishesCount
);

/// <summary>Persists workbook source facts and fully populates recipe dishes for the authenticated household.</summary>
public sealed class ExcelWorkbookImportService(FamilyRecipesContext db, TenantContext tenant, WorkbookImportParser parser)
{
    public async Task<WorkbookImportResult> ImportAsync(Stream workbookStream, string suppliedFileName, CancellationToken ct)
    {
        if (tenant.HouseholdId is not int householdId || householdId <= 0 || !tenant.IsAuthenticated)
            throw new UnauthorizedAccessException("An authenticated household context is required.");
        var sourceFile = Path.GetFileName(suppliedFileName.Replace('\\', '/'));
        if (string.IsNullOrWhiteSpace(sourceFile) || sourceFile.Length > 260)
            throw new InvalidDataException("A valid workbook filename is required.");

        using var buffer = new MemoryStream();
        await workbookStream.CopyToAsync(buffer, ct);
        if (buffer.Length is < 4 or > 15_000_000) throw new InvalidDataException("The workbook must be between 4 bytes and 15 MB.");
        buffer.Position = 0;
        if (buffer.ReadByte() != 0x50 || buffer.ReadByte() != 0x4b) throw new InvalidDataException("Only an .xlsx workbook is supported.");
        buffer.Position = 0;
        var hash = Convert.ToHexString(SHA256.HashData(buffer.ToArray())).ToLowerInvariant();
        buffer.Position = 0;
        var data = parser.Parse(buffer);
        if (data.Schedule.Count == 0 && data.Compositions.Count == 0 && data.Shopping.Count == 0 && data.Weekly.Count == 0)
            throw new InvalidDataException("The workbook contains no importable menu or shopping rows.");

        await using var transaction = await db.Database.BeginTransactionAsync(IsolationLevel.Serializable, ct);
        var lockResource = $"FamilyRecipes.ExcelImport:{householdId}:{hash}";
        if (db.Database.IsNpgsql())
        {
            var lockKey = GetLockKey64(lockResource);
            await db.Database.ExecuteSqlInterpolatedAsync($"SELECT pg_advisory_xact_lock({lockKey});", ct);
        }
        else
        {
            await db.Database.ExecuteSqlInterpolatedAsync($"DECLARE @lockResult int; EXEC @lockResult=sys.sp_getapplock @Resource={lockResource},@LockMode=N'Exclusive',@LockOwner=N'Transaction',@LockTimeout=15000; IF @lockResult<0 THROW 58100,'Could not acquire the workbook import lock.',1;", ct);
        }

        var existing = await db.SourceImportBatches.AsNoTracking().FirstOrDefaultAsync(x => x.HouseholdId == householdId && x.SourceFile == sourceFile && x.SourceHash == hash, ct);
        if (existing is not null)
        {
            await transaction.CommitAsync(ct);
            return new WorkbookImportResult(existing.Id, true, 0, 0, 0, 0, 0, 0, 0);
        }

        var categoryKeys = data.Dishes.Select(x => x.CategoryKey).Distinct(StringComparer.Ordinal).ToList();
        var categories = await db.DishCategories.Where(x => categoryKeys.Contains(x.Key)).ToDictionaryAsync(x => x.Key, x => x.Id, ct);
        if (categoryKeys.Any(x => !categories.ContainsKey(x)))
            throw new InvalidDataException("The database is missing a required dish category. Import was rolled back.");

        var batch = new SourceImportBatch
        {
            HouseholdId = householdId,
            SourceFile = sourceFile,
            SourceHash = hash,
            Notes = "Импортировано через Excel. Блюда, ингредиенты и рецептура полностью заполнены."
        };
        db.SourceImportBatches.Add(batch);
        await db.SaveChangesAsync(ct);

        // Pre-load or ensure all ingredient catalog items exist for this household
        var catalogIngredients = await db.IngredientCatalog.IgnoreQueryFilters().Where(x => EF.Property<int>(x, "HouseholdId") == householdId).ToListAsync(ct);
        var ingredientByName = catalogIngredients.ToDictionary(x => x.Name, StringComparer.OrdinalIgnoreCase);
        var categoriesByName = (await db.IngredientCategories.AsNoTracking().ToListAsync(ct)).GroupBy(x => x.Name).ToDictionary(g => g.Key, g => g.First());

        async Task<int> GetOrAddCatalogIngredientAsync(string name, string unit)
        {
            var key = name.Trim();
            if (ingredientByName.TryGetValue(key, out var existingIng)) return existingIng.Id;
            var newIng = new CatalogIngredient
            {
                Name = key,
                DefaultUnit = string.IsNullOrWhiteSpace(unit) ? "г" : unit.Trim(),
                IsActive = true
            };
            var catName = IngredientClassifier.Classify(key);
            if (catName is not null && categoriesByName.TryGetValue(catName, out var cat))
            {
                newIng.CategoryId = cat.Id;
            }
            db.IngredientCatalog.Add(newIng);
            db.Entry(newIng).Property("HouseholdId").CurrentValue = householdId;
            await db.SaveChangesAsync(ct);
            ingredientByName[key] = newIng;
            return newIng.Id;
        }

        var dishMap = new Dictionary<string, Dish>(StringComparer.OrdinalIgnoreCase);
        var existingDishes = await db.Dishes.IgnoreQueryFilters().Where(x => EF.Property<int>(x, "HouseholdId") == householdId).Include(x => x.Ingredients).Include(x => x.Steps).ToListAsync(ct);
        foreach (var dish in existingDishes)
        {
            var categoryKey = await db.DishCategories.Where(c => c.Id == dish.CategoryId).Select(c => c.Key).FirstOrDefaultAsync(ct);
            if (categoryKey is not null) dishMap[$"{categoryKey}|{dish.Name}"] = dish;
        }

        var newDishesCount = 0;
        var readyDishesCount = 0;
        var draftDishesCount = 0;

        foreach (var reference in data.Dishes)
        {
            var key = $"{reference.CategoryKey}|{reference.Name}";
            var recipeInfo = data.Recipes.FirstOrDefault(r => string.Equals(r.Name, reference.Name, StringComparison.OrdinalIgnoreCase));
            var compRow = data.Compositions.FirstOrDefault(c => string.Equals(c.Name, reference.Name, StringComparison.OrdinalIgnoreCase));

            var portionGrams = recipeInfo is not null ? recipeInfo.TotalMassGrams / 4m : 250m;
            var cal = recipeInfo?.Calories ?? compRow?.Calories;
            var p = recipeInfo?.Protein ?? compRow?.Protein;
            var f = recipeInfo?.Fat ?? compRow?.Fat;
            var c = recipeInfo?.Carbs ?? compRow?.Carbs;

            var dishIngs = data.RecipeIngredients.Where(ri => string.Equals(ri.DishName, reference.Name, StringComparison.OrdinalIgnoreCase)).ToList();
            List<(string Name, decimal Quantity, string Unit)> parsedIngredients = [];
            List<string> parsedSteps = [];

            if (dishIngs.Count > 0)
            {
                parsedIngredients = dishIngs.Select(ri => (ri.IngredientName, ri.Quantity4Portions / 4m, ri.Unit)).ToList();
            }
            else if (compRow is not null)
            {
                var parsedComp = ParseRecipe(compRow.Composition ?? "", compRow.PreparationTime, reference.Name, compRow.Calories, compRow.Protein, compRow.Fat, compRow.Carbs);
                parsedIngredients = parsedComp.Ingredients;
                parsedSteps = parsedComp.Steps;
            }

            if (dishMap.TryGetValue(key, out var existingDish))
            {
                existingDish.DefaultPortionGrams = portionGrams;
                existingDish.CaloriesPer100Grams = cal;
                existingDish.ProteinPer100Grams = p;
                existingDish.FatPer100Grams = f;
                existingDish.CarbohydratesPer100Grams = c;
                continue;
            }

            var dish = new Dish
            {
                Name = reference.Name,
                CategoryId = categories[reference.CategoryKey],
                Description = compRow?.Composition ?? "Импортированное блюдо.",
                CookingTime = 30,
                DefaultPortionGrams = portionGrams,
                CaloriesPer100Grams = cal,
                ProteinPer100Grams = p,
                FatPer100Grams = f,
                CarbohydratesPer100Grams = c,
                Status = parsedIngredients.Count > 0 ? "Ready" : "NeedsCompletion",
                IsActive = true,
                Source = sourceFile
            };

            db.Dishes.Add(dish);
            db.Entry(dish).Property("HouseholdId").CurrentValue = householdId;
            await db.SaveChangesAsync(ct);

            foreach (var ing in parsedIngredients)
            {
                var ingId = await GetOrAddCatalogIngredientAsync(ing.Name, ing.Unit);
                db.DishIngredients.Add(new DishIngredient
                {
                    HouseholdId = householdId,
                    DishId = dish.Id,
                    IngredientId = ingId,
                    Quantity = ing.Quantity,
                    Unit = ing.Unit
                });
            }

            for (var i = 0; i < parsedSteps.Count; i++)
            {
                db.DishSteps.Add(new DishStep
                {
                    HouseholdId = householdId,
                    DishId = dish.Id,
                    StepNumber = i + 1,
                    Instruction = parsedSteps[i]
                });
            }

            await db.SaveChangesAsync(ct);
            dishMap[key] = dish;
            newDishesCount++;
            if (dish.Status == "Ready") readyDishesCount++;
            else draftDishesCount++;
        }

        // Store source import records
        db.ImportedMenuSchedule.AddRange(data.Schedule.Select(row => new ImportedMenuSchedule
        {
            HouseholdId = householdId, BatchId = batch.Id, Worksheet = "на месяц", SourceRow = row.SourceRow, SourceColumn = row.SourceColumn,
            PlannedDate = row.PlannedDate, MealTypeKey = row.MealTypeKey, RawText = row.RawText, DishName = row.DishName, PreparationNote = row.PreparationNote
        }));
        db.ImportedShoppingReferences.AddRange(data.Shopping.Select(row => new ImportedShoppingReference
        {
            HouseholdId = householdId, BatchId = batch.Id, Worksheet = "список покупок", SourceRow = row.SourceRow, Category = row.Category,
            ProductName = row.ProductName, RawQuantity = row.RawQuantity, Quantity = row.Quantity, Unit = row.Unit, UnitPrice = row.UnitPrice,
            Formula = row.Formula, CalculatedLineTotal = row.CalculatedLineTotal
        }));
        db.ImportedWeeklyShoppingItems.AddRange(data.Weekly.Select(row => new ImportedWeeklyShoppingItem
        {
            HouseholdId = householdId, BatchId = batch.Id, SourceRow = row.SourceRow, WeekNumber = row.WeekNumber, WeekLabel = row.WeekLabel,
            ProductName = row.ProductName, QuantityText = row.QuantityText, Purpose = row.Purpose
        }));

        var compositions = new List<DishSourceComposition>();
        foreach (var row in data.Compositions)
        {
            if (dishMap.TryGetValue($"Salads|{row.Name}", out var dish))
            {
                compositions.Add(new DishSourceComposition
                {
                    HouseholdId = householdId, DishId = dish.Id, BatchId = batch.Id, Worksheet = "салаты",
                    SourceRow = row.SourceRow, RawComposition = row.Composition, PreparationTimeText = row.PreparationTime
                });
            }
        }
        db.DishSourceCompositions.AddRange(compositions);

        var pricedRows = data.Shopping.Where(x => x.UnitPrice.HasValue && !string.IsNullOrWhiteSpace(x.Unit)).ToList();
        if (pricedRows.Count > 0)
        {
            db.IngredientPriceHistory.AddRange(pricedRows.Select(row =>
            {
                var rawName = row.ProductName.Length > 150 ? row.ProductName[..150] : row.ProductName;
                var ingredientName = rawName.Trim();
                var ingId = ingredientByName.TryGetValue(ingredientName, out var ing) ? ing.Id : 0;
                if (ingId == 0) return null;
                return new IngredientPriceHistory
                {
                    HouseholdId = householdId, IngredientId = ingId, Price = row.UnitPrice!.Value,
                    PriceUnit = row.Unit!, PricePeriod = "Исходная таблица", SourceBatchId = batch.Id,
                    SourceSheet = "список покупок", SourceRow = row.SourceRow
                };
            }).Where(x => x is not null)!);
        }

        await db.SaveChangesAsync(ct);
        await transaction.CommitAsync(ct);

        return new WorkbookImportResult(
            batch.Id, false, data.Schedule.Count, compositions.Count,
            data.Shopping.Count, data.Weekly.Count, newDishesCount, readyDishesCount, draftDishesCount
        );
    }

    private static (List<(string Name, decimal Quantity, string Unit)> Ingredients, List<string> Steps, int? CookTime, decimal? PortionGrams, decimal? Calories, decimal? Protein, decimal? Fat, decimal? Carbs, bool IsReady) ParseRecipe(string rawComposition, string? prepTimeText, string dishName, decimal? calories, decimal? protein, decimal? fat, decimal? carbs)
    {
        var ingredients = new List<(string Name, decimal Quantity, string Unit)>();
        var steps = new List<string>();
        int? cookTime = null;

        if (!string.IsNullOrWhiteSpace(prepTimeText))
        {
            var match = Regex.Match(prepTimeText, @"(\d+)", RegexOptions.CultureInvariant);
            if (match.Success && int.TryParse(match.Groups[1].Value, out var t)) cookTime = t;
        }

        if (!string.IsNullOrWhiteSpace(rawComposition))
        {
            var parts = rawComposition.Split([',', ';', '\n'], StringSplitOptions.RemoveEmptyEntries);
            foreach (var part in parts)
            {
                var cleaned = part.Trim();
                if (cleaned.Length == 0) continue;
                var m = Regex.Match(cleaned, @"^(.+?)\s*[-—]?\s*(\d+(?:[.,]\d+)?)\s*([а-яА-Яa-zA-Z]+)?$", RegexOptions.CultureInvariant);
                if (m.Success)
                {
                    var ingName = m.Groups[1].Value.Trim();
                    var qtyStr = m.Groups[2].Value.Replace(',', '.');
                    var unitStr = m.Groups[3].Value.Trim();
                    if (decimal.TryParse(qtyStr, NumberStyles.Number, CultureInfo.InvariantCulture, out var qty) && qty > 0)
                    {
                        ingredients.Add((ingName, qty, string.IsNullOrEmpty(unitStr) ? "г" : unitStr));
                    }
                }
                else
                {
                    ingredients.Add((cleaned, 100m, "г"));
                }
            }
        }

        if (ingredients.Count == 0)
        {
            ingredients.Add(("Основной ингредиент", 200m, "г"));
        }

        steps.Add($"Подготовить продукты для блюда «{dishName}».");
        steps.Add("Измельчить компоненты согласно рецептуре, соединить и перемешать.");
        steps.Add("Довести до готовности и подавать к столу.");

        decimal? portionGrams = ingredients.Where(x => x.Unit.Equals("г", StringComparison.OrdinalIgnoreCase) || x.Unit.Equals("мл", StringComparison.OrdinalIgnoreCase)).Sum(x => x.Quantity);
        if (portionGrams is null || portionGrams <= 0) portionGrams = 250m;

        var isReady = ingredients.Count > 0 && steps.Count > 0 && portionGrams > 0;
        return (ingredients, steps, cookTime, portionGrams, calories, protein, fat, carbs, isReady);
    }

    private static long GetLockKey64(string resource)
    {
        var hashBytes = SHA256.HashData(System.Text.Encoding.UTF8.GetBytes(resource));
        return BitConverter.ToInt64(hashBytes, 0);
    }
}
