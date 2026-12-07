using FamilyRecipes.Api.Data;
using FamilyRecipes.Api.Entities;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Text;
using FamilyRecipes.Api.Services;

namespace FamilyRecipes.Api.Controllers;

public sealed record ShoppingListInput(string Name,DateOnly StartDate,DateOnly EndDate,int MenuPlanId);
public sealed record PantryInput(int IngredientId,decimal Quantity,string Unit,DateOnly? ExpirationDate);
public sealed record PlanningItemUpdate(decimal AvailableQuantity,bool IsAvailable,bool IsPurchased,decimal? ActualPrice);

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
    [HttpGet] public async Task<IActionResult> Get(CancellationToken ct)=>Ok(await db.PlanningShoppingLists.AsNoTracking().Include(x=>x.Items).ThenInclude(x=>x.Ingredient).ThenInclude(x=>x!.Category).OrderByDescending(x=>x.CreatedAt).Select(x=>new{id=x.Id,name=x.Name,startDate=x.StartDate,endDate=x.EndDate,createdAt=x.CreatedAt,totalEstimatedCost=x.TotalEstimatedCost,totalActualCost=x.TotalActualCost,status=x.Status,menuPlanId=x.MenuPlanId,items=x.Items.Select(i=>new{id=i.Id,ingredientId=i.IngredientId,name=i.Ingredient!.Name,category=i.Ingredient.Category==null?null:i.Ingredient.Category.Name,requiredQuantity=i.RequiredQuantity,availableQuantity=i.AvailableQuantity,purchaseQuantity=i.PurchaseQuantity,unit=i.Unit,estimatedPrice=i.EstimatedPrice,actualPrice=i.ActualPrice,isAvailable=i.IsAvailable,isPurchased=i.IsPurchased})}).ToListAsync(ct));
    [HttpPost] public async Task<IActionResult> Create(ShoppingListInput input,CancellationToken ct)
    {
        if(input.EndDate<input.StartDate||string.IsNullOrWhiteSpace(input.Name)||input.Name.Length>160)return BadRequest(new{error="Проверьте название и период списка."});
        var plan=await db.MenuPlans.AsNoTracking().Include(x=>x.Entries).ThenInclude(x=>x.Dish).ThenInclude(x=>x!.Ingredients).FirstOrDefaultAsync(x=>x.Id==input.MenuPlanId,ct);
        if(plan is null)return NotFound(new{error="План меню не найден."});
        var needs=plan.Entries.Where(e=>e.Date>=input.StartDate&&e.Date<=input.EndDate).SelectMany(e=>e.Dish!.Ingredients.Select(i=>(i.IngredientId,Quantity:i.Quantity*e.PlannedServings,i.Unit))).ToList();
        var ingredientIds=needs.Select(x=>x.IngredientId).Distinct().ToList();
        var pantry=await db.PantryItems.AsNoTracking().Where(x=>ingredientIds.Contains(x.IngredientId)&&(x.ExpirationDate==null||x.ExpirationDate>=DateOnly.FromDateTime(DateTime.UtcNow))).ToListAsync(ct);
        var catalog=await db.IngredientCatalog.Include(x=>x.Category).Where(x=>ingredientIds.Contains(x.Id)).ToDictionaryAsync(x=>x.Id,ct);
        var items=ShoppingCalculationService.BuildItems(needs,pantry,catalog,DateOnly.FromDateTime(DateTime.UtcNow));
        var list=new PlanningShoppingList{Name=input.Name.Trim(),StartDate=input.StartDate,EndDate=input.EndDate,MenuPlanId=input.MenuPlanId,Items=items,TotalEstimatedCost=items.All(x=>x.EstimatedPrice.HasValue)?items.Sum(x=>x.EstimatedPrice!.Value):null};
        db.PlanningShoppingLists.Add(list);await db.SaveChangesAsync(ct);
        return CreatedAtAction(nameof(Get),new{id=list.Id},new{id=list.Id,name=list.Name,startDate=list.StartDate,endDate=list.EndDate,totalEstimatedCost=list.TotalEstimatedCost,status=list.Status,items=list.Items.Select(i=>new{id=i.Id,ingredientId=i.IngredientId,requiredQuantity=i.RequiredQuantity,availableQuantity=i.AvailableQuantity,purchaseQuantity=i.PurchaseQuantity,unit=i.Unit,estimatedPrice=i.EstimatedPrice,isAvailable=i.IsAvailable,isPurchased=i.IsPurchased})});
    }
    [HttpPost("{id:int}/recalculate")]
    public async Task<IActionResult> Recalculate(int id,CancellationToken ct)
    {
        var list=await db.PlanningShoppingLists.Include(x=>x.Items).ThenInclude(x=>x.Ingredient).FirstOrDefaultAsync(x=>x.Id==id,ct);
        if(list is null)return NotFound(new{error="Список покупок не найден."});
        var ids=list.Items.Select(x=>x.IngredientId).Distinct().ToList();
        var pantry=await db.PantryItems.AsNoTracking().Where(x=>ids.Contains(x.IngredientId)&&(x.ExpirationDate==null||x.ExpirationDate>=DateOnly.FromDateTime(DateTime.UtcNow))).ToListAsync(ct);
        foreach(var item in list.Items){var rows=pantry.Where(x=>x.IngredientId==item.IngredientId).Select(x=>UnitConversionService.TryConvert(x.Quantity,x.Unit,item.Unit,out var value)?value:0m);item.AvailableQuantity=decimal.Round(rows.Sum(),3,MidpointRounding.AwayFromZero);item.IsAvailable=item.AvailableQuantity>=item.RequiredQuantity;var ingredient=item.Ingredient!;item.EstimatedPrice=ingredient.AveragePrice.HasValue&&ingredient.PriceUnit is not null&&UnitConversionService.TryConvert(ShoppingCalculationService.QuantityToBuy(item.RequiredQuantity,item.AvailableQuantity),item.Unit,ingredient.PriceUnit,out var priced)?decimal.Round(priced*ingredient.AveragePrice.Value,2,MidpointRounding.AwayFromZero):null;}
        list.TotalEstimatedCost=list.Items.All(x=>x.EstimatedPrice.HasValue)?list.Items.Sum(x=>x.EstimatedPrice!.Value):null;
        list.TotalActualCost=list.Items.Where(x=>x.ActualPrice.HasValue).Sum(x=>x.ActualPrice!.Value);
        await db.SaveChangesAsync(ct);return NoContent();
    }    [HttpPatch("items/{id:int}")]
    public async Task<IActionResult> UpdateItem(int id,PlanningItemUpdate input,CancellationToken ct)
    {
        if(input.AvailableQuantity<0||input.ActualPrice<0)return BadRequest(new{error="Количество и фактическая цена не могут быть отрицательными."});
        var item=await db.PlanningShoppingListItems.Include(x=>x.ShoppingList).Include(x=>x.Ingredient).FirstOrDefaultAsync(x=>x.Id==id,ct);
        if(item is null)return NotFound();
        item.AvailableQuantity=input.AvailableQuantity;item.IsAvailable=input.AvailableQuantity>=item.RequiredQuantity;item.IsPurchased=input.IsPurchased;item.ActualPrice=input.ActualPrice;
        var ingredient=item.Ingredient!;
        item.EstimatedPrice=ingredient.AveragePrice.HasValue&&ingredient.PriceUnit is not null&&UnitConversionService.TryConvert(ShoppingCalculationService.QuantityToBuy(item.RequiredQuantity,item.AvailableQuantity),item.Unit,ingredient.PriceUnit,out var priced)?decimal.Round(priced*ingredient.AveragePrice.Value,2,MidpointRounding.AwayFromZero):null;
        await db.SaveChangesAsync(ct);
        var list=item.ShoppingList!;
        list.TotalEstimatedCost=await db.PlanningShoppingListItems.Where(x=>x.ShoppingListId==list.Id).AllAsync(x=>x.EstimatedPrice.HasValue,ct)?await db.PlanningShoppingListItems.Where(x=>x.ShoppingListId==list.Id).SumAsync(x=>(decimal?)x.EstimatedPrice,ct):null;
        list.TotalActualCost=await db.PlanningShoppingListItems.Where(x=>x.ShoppingListId==list.Id&&x.ActualPrice!=null).SumAsync(x=>(decimal?)x.ActualPrice,ct);
        await db.SaveChangesAsync(ct);return NoContent();
    }    [HttpDelete("items/{id:int}")] public async Task<IActionResult> DeleteItem(int id,CancellationToken ct){var item=await db.PlanningShoppingListItems.Include(x=>x.ShoppingList).FirstOrDefaultAsync(x=>x.Id==id,ct);if(item is null)return NotFound();var list=item.ShoppingList!;db.PlanningShoppingListItems.Remove(item);await db.SaveChangesAsync(ct);list.TotalEstimatedCost=await db.PlanningShoppingListItems.Where(x=>x.ShoppingListId==list.Id).AllAsync(x=>x.EstimatedPrice.HasValue,ct)?await db.PlanningShoppingListItems.Where(x=>x.ShoppingListId==list.Id).SumAsync(x=>(decimal?)x.EstimatedPrice,ct):null;list.TotalActualCost=await db.PlanningShoppingListItems.Where(x=>x.ShoppingListId==list.Id&&x.ActualPrice!=null).SumAsync(x=>(decimal?)x.ActualPrice,ct);await db.SaveChangesAsync(ct);return NoContent();}
    [HttpGet("{id:int}/copy-text")] public async Task<IActionResult> CopyText(int id,[FromQuery]bool onlyNeeded=true,CancellationToken ct=default){var list=await db.PlanningShoppingLists.AsNoTracking().Include(x=>x.Items).ThenInclude(x=>x.Ingredient).FirstOrDefaultAsync(x=>x.Id==id,ct);if(list is null)return NotFound();var rows=list.Items.Where(x=>!x.IsPurchased&&(!onlyNeeded||x.PurchaseQuantity>0)).OrderBy(x=>x.Ingredient!.Name).ToList();var output=new StringBuilder().AppendLine($"СПИСОК ПОКУПОК: {list.Name}").AppendLine($"{list.StartDate:dd.MM.yyyy}–{list.EndDate:dd.MM.yyyy}").AppendLine();foreach(var row in rows){output.Append("- ").Append(row.Ingredient!.Name).Append(" — ").Append(row.PurchaseQuantity.ToString("0.###")).Append(' ').Append(row.Unit);if(row.EstimatedPrice.HasValue)output.Append(" · ").Append(row.EstimatedPrice.Value.ToString("0.00")).Append(" ₽");output.AppendLine();}if(rows.Count==0)output.AppendLine("Покупки не требуются.");return Content(output.ToString(),"text/plain; charset=utf-8");}
}
