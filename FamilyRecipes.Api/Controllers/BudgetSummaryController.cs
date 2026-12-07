using FamilyRecipes.Api.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace FamilyRecipes.Api.Controllers;

[ApiController,Route("api/planning/budget")]
[Microsoft.AspNetCore.Mvc.ServiceFilter(typeof(FamilyRecipes.Api.Services.RequireActiveHouseholdFilter))]
public sealed class BudgetSummaryController(FamilyRecipesContext db):ControllerBase
{
    [HttpGet("summary")]
    public async Task<IActionResult> Summary([FromQuery]DateOnly from,[FromQuery]DateOnly to,CancellationToken ct)
    {
        if(to<from)return BadRequest(new{error="Дата окончания раньше начала периода."});
        var rows=await db.PlanningShoppingListItems.AsNoTracking().Include(x=>x.ShoppingList).Include(x=>x.Ingredient).ThenInclude(x=>x!.Category)
            .Where(x=>x.ShoppingList!.StartDate<=to&&x.ShoppingList.EndDate>=from).ToListAsync(ct);
        var setting=await db.BudgetSettings.AsNoTracking().OrderBy(x=>x.Id).FirstOrDefaultAsync(ct);
        var hasUnknown=rows.Any(x=>x.EstimatedPrice is null);
        var known=rows.Where(x=>x.EstimatedPrice.HasValue).Sum(x=>x.EstimatedPrice!.Value);
        var actual=rows.Where(x=>x.ActualPrice.HasValue).Sum(x=>x.ActualPrice!.Value);
        var categories=rows.GroupBy(x=>x.Ingredient?.Category?.Name??"Без категории").OrderBy(g=>g.Key=="Без категории"?1:0).ThenBy(g=>g.Key)
            .Select(g=>new{category=g.Key,estimatedCost=g.Where(x=>x.EstimatedPrice.HasValue).Sum(x=>x.EstimatedPrice!.Value),actualCost=g.Where(x=>x.ActualPrice.HasValue).Sum(x=>x.ActualPrice!.Value),unknownPriceItems=g.Count(x=>x.EstimatedPrice is null)});
        var forecast=actual+known;
        return Ok(new{from,to,currency=setting?.Currency??"RUB",monthlyBudget=setting?.MonthlyBudget,estimatedCost=hasUnknown?(decimal?)null:known,knownEstimatedSubtotal=known,actualCost=actual,remainingBudget=setting?.MonthlyBudget is decimal b?(decimal?)(b-actual):null,forecastCost=hasUnknown?(decimal?)null:forecast,unknownPriceItems=rows.Count(x=>x.EstimatedPrice is null),isOverBudget=setting?.MonthlyBudget is decimal cap&&forecast>cap,categories});
    }
}
