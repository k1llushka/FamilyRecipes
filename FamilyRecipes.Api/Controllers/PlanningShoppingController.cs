using FamilyRecipes.Api.Data;
using FamilyRecipes.Api.Entities;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Text;
using FamilyRecipes.Api.Services;

namespace FamilyRecipes.Api.Controllers;

public sealed record ShoppingListInput(string Name,DateOnly StartDate,DateOnly EndDate,int? MenuPlanId);
public sealed record AddManualShoppingItemInput(string Name,decimal Quantity,string Unit,int? IngredientId=null,decimal? UnitPrice=null);
public sealed record UpdateManualShoppingItemInput(string Name,decimal Quantity,string Unit,decimal? UnitPrice,bool IsPurchased);
public sealed record PantryInput(int IngredientId,decimal Quantity,string Unit,DateOnly? ExpirationDate);
public sealed record PlanningItemUpdate(decimal AvailableQuantity,bool IsAvailable,bool IsPurchased,decimal? ActualPrice,string? Note);

[ApiController,Route("api/planning/pantry")]
[Microsoft.AspNetCore.Mvc.ServiceFilter(typeof(FamilyRecipes.Api.Services.RequireActiveHouseholdFilter))]
public sealed class PantryController(FamilyRecipesContext db):ControllerBase
{
    [HttpGet] public async Task<IActionResult> Get(CancellationToken ct)=>Ok(await db.PantryItems.AsNoTracking().Include(x=>x.Ingredient).OrderBy(x=>x.Ingredient!.Name).ToListAsync(ct));
    [HttpPost] public async Task<IActionResult> Add(PantryInput input,CancellationToken ct){if(input.Quantity<0||string.IsNullOrWhiteSpace(input.Unit)||input.Unit.Length>30)return BadRequest(new{error="Проверьте количество и единицу."});if(!await db.IngredientCatalog.AnyAsync(x=>x.Id==input.IngredientId,ct))return NotFound(new{error="Ингредиент не найден."});var row=new PantryItem{IngredientId=input.IngredientId,Quantity=input.Quantity,Unit=input.Unit.Trim(),ExpirationDate=input.ExpirationDate,UpdatedAt=DateTime.UtcNow};db.PantryItems.Add(row);await db.SaveChangesAsync(ct);return Ok(row);}
    [HttpPut("{id:int}")] public async Task<IActionResult> Update(int id,PantryInput input,CancellationToken ct){var row=await db.PantryItems.FindAsync([id],ct);if(row is null)return NotFound();if(input.Quantity<0||string.IsNullOrWhiteSpace(input.Unit))return BadRequest();row.Quantity=input.Quantity;row.Unit=input.Unit.Trim();row.ExpirationDate=input.ExpirationDate;row.UpdatedAt=DateTime.UtcNow;await db.SaveChangesAsync(ct);return NoContent();}
    [HttpDelete("{id:int}")] public async Task<IActionResult> Delete(int id,CancellationToken ct){var row=await db.PantryItems.FindAsync([id],ct);if(row is null)return NotFound();db.Remove(row);await db.SaveChangesAsync(ct);return NoContent();}
}

[ApiController,Route("api/planning/shopping-lists")]
[Microsoft.AspNetCore.Mvc.ServiceFilter(typeof(FamilyRecipes.Api.Services.RequireActiveHouseholdFilter))]
public sealed class PlanningShoppingController(FamilyRecipesContext db):ControllerBase
{
    [HttpGet] public async Task<IActionResult> Get(CancellationToken ct)=>Ok(await db.PlanningShoppingLists.AsNoTracking().Include(x=>x.Items).ThenInclude(x=>x.Ingredient).ThenInclude(x=>x!.Category).OrderByDescending(x=>x.CreatedAt).Select(x=>new{id=x.Id,name=x.Name,startDate=x.StartDate,endDate=x.EndDate,createdAt=x.CreatedAt,totalEstimatedCost=x.TotalEstimatedCost,totalActualCost=x.TotalActualCost,status=x.Status,menuPlanId=x.MenuPlanId,items=x.Items.Select(i=>new{id=i.Id,ingredientId=i.IngredientId,name=i.Ingredient!.Name,category=i.Ingredient.Category==null?null:i.Ingredient.Category.Name,requiredQuantity=i.RequiredQuantity,availableQuantity=i.AvailableQuantity,purchaseQuantity=i.PurchaseQuantity,unit=i.Unit,estimatedPrice=i.EstimatedPrice,actualPrice=i.ActualPrice,isAvailable=i.IsAvailable,isPurchased=i.IsPurchased,isManual=i.IsManual,note=i.Note})}).ToListAsync(ct));

    /// <summary>Read-only preview of "what has to be bought" for a stored plan, without saving anything.</summary>
    [HttpGet("preview")]
    public async Task<IActionResult> Preview([FromQuery]int menuPlanId,[FromQuery]DateOnly? from,[FromQuery]DateOnly? to,CancellationToken ct)
    {
        var plan=await db.MenuPlans.AsNoTracking().Include(x=>x.Entries).ThenInclude(x=>x.Dish).ThenInclude(x=>x!.Ingredients).FirstOrDefaultAsync(x=>x.Id==menuPlanId,ct);
        if(plan is null)return NotFound(new{error="План меню не найден."});
        var items=await BuildFromPlanAsync(plan,from??plan.StartDate,to??plan.EndDate,ct);
        return Ok(new{menuPlanId=plan.Id,startDate=from??plan.StartDate,endDate=to??plan.EndDate,items=items.Select(i=>new{ingredientId=i.Item.IngredientId,name=i.IngredientName,category=i.Category,requiredQuantity=i.Item.RequiredQuantity,availableQuantity=i.Item.AvailableQuantity,purchaseQuantity=i.Item.PurchaseQuantity,unit=i.Item.Unit,estimatedPrice=i.Item.EstimatedPrice,isAvailable=i.Item.IsAvailable})});
    }

    [HttpPost] public async Task<IActionResult> Create(ShoppingListInput input,CancellationToken ct)
    {
        if(input.EndDate<input.StartDate||string.IsNullOrWhiteSpace(input.Name)||input.Name.Length>160)return BadRequest(new{error="Проверьте название и период списка."});
        List<PlanningShoppingListItem> items=new();
        if(input.MenuPlanId is int planId&&planId>0)
        {
            var plan=await db.MenuPlans.AsNoTracking().Include(x=>x.Entries).ThenInclude(x=>x.Dish).ThenInclude(x=>x!.Ingredients).FirstOrDefaultAsync(x=>x.Id==planId,ct);
            if(plan is null)return NotFound(new{error="План меню не найден."});
            items=(await BuildFromPlanAsync(plan,input.StartDate,input.EndDate,ct)).Select(x=>x.Item).ToList();
            if(items.Count==0)return Conflict(new{error="Из выбранного плана не удалось рассчитать продукты: в меню нет блюд с ингредиентами за этот период."});
        }
        var list=new PlanningShoppingList{HouseholdId=db.CurrentHouseholdId??throw new InvalidOperationException("Household context is required."),Name=input.Name.Trim(),StartDate=input.StartDate,EndDate=input.EndDate,MenuPlanId=input.MenuPlanId,Items=items,TotalEstimatedCost=items.Count>0&&items.All(x=>x.EstimatedPrice.HasValue)?items.Sum(x=>x.EstimatedPrice!.Value):null};
        db.PlanningShoppingLists.Add(list);await db.SaveChangesAsync(ct);
        // Mirror the GET projection: the client decodes this payload into the same DTO, and
        // `name`/`category` are required there, so the created list must carry them too.
        var savedItems=await db.PlanningShoppingListItems.AsNoTracking().Include(x=>x.Ingredient).ThenInclude(x=>x!.Category).Where(x=>x.ShoppingListId==list.Id).OrderBy(x=>x.Ingredient!.Name).ToListAsync(ct);
        return CreatedAtAction(nameof(Get),new{id=list.Id},new{id=list.Id,name=list.Name,startDate=list.StartDate,endDate=list.EndDate,totalEstimatedCost=list.TotalEstimatedCost,totalActualCost=list.TotalActualCost,status=list.Status,menuPlanId=list.MenuPlanId,items=savedItems.Select(i=>new{id=i.Id,ingredientId=i.IngredientId,name=i.Ingredient!.Name,category=i.Ingredient.Category==null?null:i.Ingredient.Category.Name,requiredQuantity=i.RequiredQuantity,availableQuantity=i.AvailableQuantity,purchaseQuantity=i.PurchaseQuantity,unit=i.Unit,estimatedPrice=i.EstimatedPrice,actualPrice=i.ActualPrice,isAvailable=i.IsAvailable,isPurchased=i.IsPurchased,isManual=i.IsManual,note=i.Note})});
    }

    /// <summary>Shared calculation used by preview and create: menu entries -> ingredients -> pantry offset.</summary>
    private async Task<List<(PlanningShoppingListItem Item,string IngredientName,string? Category)>> BuildFromPlanAsync(MenuPlan plan,DateOnly from,DateOnly to,CancellationToken ct)
    {
        var entries=plan.Entries.Where(e=>e.Date>=from&&e.Date<=to&&e.Dish is not null).Select(e=>(e.Dish!,e.PlannedServings)).ToList();
        if(entries.Count==0)return [];
        var needs=ShoppingCalculationService.Needs(entries);
        var ingredientIds=needs.Select(x=>x.IngredientId).Distinct().ToList();
        var today=DateOnly.FromDateTime(DateTime.UtcNow);
        var pantry=await db.PantryItems.AsNoTracking().Where(x=>ingredientIds.Contains(x.IngredientId)&&(x.ExpirationDate==null||x.ExpirationDate>=today)).ToListAsync(ct);
        var catalog=await db.IngredientCatalog.AsNoTracking().Include(x=>x.Category).Where(x=>ingredientIds.Contains(x.Id)).ToDictionaryAsync(x=>x.Id,ct);
        var items=ShoppingCalculationService.BuildItems(needs,pantry,catalog,today);
        return items.Select(item=>{var ingredient=catalog.GetValueOrDefault(item.IngredientId);return(item,ingredient?.Name??"Продукт "+item.IngredientId,ingredient?.Category?.Name);}).ToList();
    }
    [HttpPost("{id:int}/items")]
    public async Task<IActionResult> AddManualItem(int id,AddManualShoppingItemInput input,CancellationToken ct)
    {
        if(string.IsNullOrWhiteSpace(input.Name)||input.Quantity<=0||string.IsNullOrWhiteSpace(input.Unit))return BadRequest(new{error="Заполните название, количество и единицу."});
        if(input.Name.Trim().Length>150||input.Unit.Trim().Length>30)return BadRequest(new{error="Название до 150 символов, единица до 30."});
        var list=await db.PlanningShoppingLists.Include(x=>x.Items).FirstOrDefaultAsync(x=>x.Id==id,ct);
        if(list is null)return NotFound(new{error="Список покупок не найден."});
        await using var tx=await db.Database.BeginTransactionAsync(ct);
        var name=input.Name.Trim();
        var unit=IngredientClassifier.NormalizeUnit(input.Unit);
        var catalogItem=input.IngredientId is int givenId
            ? await db.IngredientCatalog.FirstOrDefaultAsync(x=>x.Id==givenId,ct)
            : await db.IngredientCatalog.FirstOrDefaultAsync(x=>x.Name.ToLower()==name.ToLower(),ct);
        if(catalogItem is null)
        {
            catalogItem=new CatalogIngredient{HouseholdId=db.CurrentHouseholdId??throw new InvalidOperationException("Household context is required."),Name=name,DefaultUnit=unit,IsActive=true};
            var category=IngredientClassifier.Classify(name);
            if(category is not null)catalogItem.Category=await db.IngredientCategories.FirstOrDefaultAsync(x=>x.Name==category,ct);
            db.IngredientCatalog.Add(catalogItem);
            await db.SaveChangesAsync(ct);
        }
        if(input.UnitPrice<0)return BadRequest(new{error="Цена не может быть отрицательной."});
        var item=new PlanningShoppingListItem{ShoppingListId=id,IngredientId=catalogItem.Id,RequiredQuantity=input.Quantity,AvailableQuantity=0,Unit=unit,EstimatedPrice=input.UnitPrice is decimal unitPrice?decimal.Round(unitPrice*input.Quantity,2,MidpointRounding.AwayFromZero):null,IsAvailable=false,IsPurchased=false,IsManual=true};
        db.PlanningShoppingListItems.Add(item);
        await db.SaveChangesAsync(ct);
        await RefreshTotalsAsync(id,ct);
        await tx.CommitAsync(ct);
        return Ok(new{id=item.Id,ingredientId=item.IngredientId,name=catalogItem.Name,requiredQuantity=item.RequiredQuantity,availableQuantity=item.AvailableQuantity,purchaseQuantity=item.PurchaseQuantity,unit=item.Unit,isAvailable=item.IsAvailable,isPurchased=item.IsPurchased,isManual=item.IsManual,note=item.Note});
    }

    [HttpPut("{listId:int}/items/{itemId:int}")]
    public async Task<IActionResult> UpdateManualItem(int listId,int itemId,UpdateManualShoppingItemInput input,CancellationToken ct)
    {
        if(string.IsNullOrWhiteSpace(input.Name)||input.Name.Trim().Length>150||input.Quantity<=0||string.IsNullOrWhiteSpace(input.Unit)||input.Unit.Trim().Length>30||input.UnitPrice<0)return BadRequest(new{error="Проверьте название, положительное количество, единицу и цену."});
        await using var tx=await db.Database.BeginTransactionAsync(ct);
        var item=await db.PlanningShoppingListItems.FirstOrDefaultAsync(x=>x.Id==itemId&&x.ShoppingListId==listId&&x.IsManual,ct);
        if(item is null)return NotFound(new{error="Ручная позиция не найдена."});
        var name=input.Name.Trim();var unit=IngredientClassifier.NormalizeUnit(input.Unit);
        var ingredient=await db.IngredientCatalog.FirstOrDefaultAsync(x=>x.Name.ToLower()==name.ToLower(),ct);
        if(ingredient is null){ingredient=new CatalogIngredient{HouseholdId=db.CurrentHouseholdId??throw new InvalidOperationException("Household context is required."),Name=name,DefaultUnit=unit};db.IngredientCatalog.Add(ingredient);await db.SaveChangesAsync(ct);}
        item.IngredientId=ingredient.Id;item.RequiredQuantity=input.Quantity;item.Unit=unit;item.EstimatedPrice=input.UnitPrice is decimal price?decimal.Round(price*input.Quantity,2,MidpointRounding.AwayFromZero):null;item.IsPurchased=input.IsPurchased;
        await db.SaveChangesAsync(ct);await RefreshTotalsAsync(listId,ct);await tx.CommitAsync(ct);return NoContent();
    }

    /// <summary>Re-reads the linked plan and rebuilds the basket, keeping manual notes.</summary>
    [HttpPost("{id:int}/recalculate")]
    public async Task<IActionResult> Recalculate(int id,CancellationToken ct)
    {
        var list=await db.PlanningShoppingLists.Include(x=>x.Items).FirstOrDefaultAsync(x=>x.Id==id,ct);
        if(list is null)return NotFound(new{error="Список покупок не найден."});
        if(list.MenuPlanId is int planId)
        {
            var plan=await db.MenuPlans.AsNoTracking().Include(x=>x.Entries).ThenInclude(x=>x.Dish).ThenInclude(x=>x!.Ingredients).FirstOrDefaultAsync(x=>x.Id==planId,ct);
            if(plan is null)return Conflict(new{error="План меню, из которого создан список, больше не существует."});
            var existingNotes=list.Items.ToDictionary(x=>x.IngredientId,x=>x.Note);
            var existingPurchased=list.Items.Where(x=>x.IsPurchased).Select(x=>x.IngredientId).ToHashSet();
            // Manual rows are not derived from the menu plan, so a recalculation must not drop them.
            var manual=list.Items.Where(x=>x.IsManual).ToList();
            var calculated=list.Items.Where(x=>!x.IsManual).ToList();
            var rebuilt=(await BuildFromPlanAsync(plan,list.StartDate,list.EndDate,ct)).Select(x=>x.Item).ToList();
            foreach(var item in rebuilt)
            {
                item.Note=existingNotes.GetValueOrDefault(item.IngredientId);
                item.IsPurchased=existingPurchased.Contains(item.IngredientId);
            }
            // A manual row for the same ingredient would duplicate the calculated one: merge the
            // manual quantity into the calculated row instead of keeping two lines for one product.
            foreach(var manualItem in manual)
            {
                var match=rebuilt.FirstOrDefault(x=>x.IngredientId==manualItem.IngredientId&&x.Unit==manualItem.Unit);
                if(match is not null)
                {
                    match.RequiredQuantity+=manualItem.RequiredQuantity;
                    match.Note=manualItem.Note??match.Note;
                    match.IsPurchased|=manualItem.IsPurchased;
                    db.PlanningShoppingListItems.Remove(manualItem);
                }
                else rebuilt.Add(manualItem);
            }
            db.PlanningShoppingListItems.RemoveRange(calculated);
            list.Items=rebuilt;
        }
        else
        {
            var ids=list.Items.Select(x=>x.IngredientId).Distinct().ToList();
            var today=DateOnly.FromDateTime(DateTime.UtcNow);
            var pantry=await db.PantryItems.AsNoTracking().Where(x=>ids.Contains(x.IngredientId)&&(x.ExpirationDate==null||x.ExpirationDate>=today)).ToListAsync(ct);
            foreach(var item in list.Items)
            {
                var available=decimal.Round(pantry.Where(x=>x.IngredientId==item.IngredientId).Select(x=>UnitConversionService.TryConvert(x.Quantity,x.Unit,item.Unit,out var value)?value:0m).Sum(),3,MidpointRounding.AwayFromZero);
                item.AvailableQuantity=available;
                item.IsAvailable=available>=item.RequiredQuantity;
            }
        }
        await db.SaveChangesAsync(ct);
        await RefreshTotalsAsync(list.Id,ct);
        return NoContent();
    }

    /// <summary>Recomputes the stored list totals from its items.</summary>
    private async Task RefreshTotalsAsync(int listId,CancellationToken ct)
    {
        var list=await db.PlanningShoppingLists.FirstOrDefaultAsync(x=>x.Id==listId,ct);
        if(list is null)return;
        var items=await db.PlanningShoppingListItems.AsNoTracking().Where(x=>x.ShoppingListId==listId).ToListAsync(ct);
        list.TotalEstimatedCost=items.Count>0&&items.All(x=>x.EstimatedPrice.HasValue)?items.Sum(x=>x.EstimatedPrice!.Value):null;
        list.TotalActualCost=items.Where(x=>x.ActualPrice.HasValue).Sum(x=>x.ActualPrice!.Value);
        await db.SaveChangesAsync(ct);
    }

    [HttpPatch("items/{id:int}")]
    public async Task<IActionResult> UpdateItem(int id,PlanningItemUpdate input,CancellationToken ct)
    {
        if(input.AvailableQuantity<0||input.ActualPrice<0)return BadRequest(new{error="Количество и фактическая цена не могут быть отрицательными."});
        if(input.Note?.Length>300)return BadRequest(new{error="Комментарий длиннее 300 символов."});
        var item=await db.PlanningShoppingListItems.Include(x=>x.Ingredient).FirstOrDefaultAsync(x=>x.Id==id,ct);
        if(item is null)return NotFound();
        item.AvailableQuantity=input.AvailableQuantity;
        item.IsAvailable=input.AvailableQuantity>=item.RequiredQuantity;
        item.IsPurchased=input.IsPurchased;
        item.ActualPrice=input.ActualPrice;
        item.Note=string.IsNullOrWhiteSpace(input.Note)?null:input.Note.Trim();
        var ingredient=item.Ingredient;
        item.EstimatedPrice=ingredient is not null&&ingredient.AveragePrice.HasValue&&ingredient.PriceUnit is not null&&UnitConversionService.TryConvert(ShoppingCalculationService.QuantityToBuy(item.RequiredQuantity,item.AvailableQuantity),item.Unit,ingredient.PriceUnit,out var priced)?decimal.Round(priced*ingredient.AveragePrice.Value,2,MidpointRounding.AwayFromZero):item.EstimatedPrice;
        await db.SaveChangesAsync(ct);
        await RefreshTotalsAsync(item.ShoppingListId,ct);
        return NoContent();
    }

    [HttpDelete("items/{id:int}")] public async Task<IActionResult> DeleteItem(int id,CancellationToken ct){var item=await db.PlanningShoppingListItems.FirstOrDefaultAsync(x=>x.Id==id,ct);if(item is null)return NotFound();var listId=item.ShoppingListId;db.PlanningShoppingListItems.Remove(item);await db.SaveChangesAsync(ct);await RefreshTotalsAsync(listId,ct);return NoContent();}
    [HttpGet("{id:int}/copy-text")] public async Task<IActionResult> CopyText(int id,[FromQuery]bool onlyNeeded=true,CancellationToken ct=default){var list=await db.PlanningShoppingLists.AsNoTracking().Include(x=>x.Items).ThenInclude(x=>x.Ingredient).FirstOrDefaultAsync(x=>x.Id==id,ct);if(list is null)return NotFound();var rows=list.Items.Where(x=>!x.IsPurchased&&(!onlyNeeded||x.PurchaseQuantity>0)).OrderBy(x=>x.Ingredient!.Name).ToList();var output=new StringBuilder().AppendLine($"СПИСОК ПОКУПОК: {list.Name}").AppendLine($"{list.StartDate:dd.MM.yyyy}–{list.EndDate:dd.MM.yyyy}").AppendLine();foreach(var row in rows){output.Append("- ").Append(row.Ingredient!.Name).Append(" — ").Append(row.PurchaseQuantity.ToString("0.###")).Append(' ').Append(row.Unit);if(row.EstimatedPrice.HasValue)output.Append(" · ").Append(row.EstimatedPrice.Value.ToString("0.00")).Append(" ₽");output.AppendLine();}if(rows.Count==0)output.AppendLine("Покупки не требуются.");return Content(output.ToString(),"text/plain; charset=utf-8");}
    [HttpDelete("{id:int}")] public async Task<IActionResult> DeleteList(int id,CancellationToken ct){var list=await db.PlanningShoppingLists.FindAsync([id],ct);if(list is null)return NotFound();db.PlanningShoppingLists.Remove(list);await db.SaveChangesAsync(ct);return NoContent();}
}
