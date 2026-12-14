using FamilyRecipes.Api.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace FamilyRecipes.Api.Controllers;

public sealed record NutritionValue(decimal? Calories,decimal? Protein,decimal? Fat,decimal? Carbohydrates,bool CaloriesComplete,bool ProteinComplete,bool FatComplete,bool CarbohydratesComplete);
[ApiController,Route("api/menu-plans/{planId:int}/nutrition")]
[Microsoft.AspNetCore.Mvc.ServiceFilter(typeof(FamilyRecipes.Api.Services.RequireActiveHouseholdFilter))]
public sealed class MenuNutritionController(FamilyRecipesContext db):ControllerBase
{
    [HttpGet]
    public async Task<IActionResult> Get(int planId,[FromQuery]DateOnly? from,[FromQuery]DateOnly? to,CancellationToken ct)
    {
        var plan=await db.MenuPlans.AsNoTracking().Include(x=>x.Entries).ThenInclude(x=>x.Dish).Include(x=>x.Entries).ThenInclude(x=>x.MealType).Include(x=>x.Entries).ThenInclude(x=>x.MemberPortions).FirstOrDefaultAsync(x=>x.Id==planId,ct);
        if(plan is null)return NotFound(new{error="План меню не найден."});
        var start=from??plan.StartDate;var end=to??plan.EndDate;if(end<start)return BadRequest(new{error="Дата окончания раньше начала периода."});
        var selected=plan.Entries.Where(x=>x.Date>=start&&x.Date<=end).ToList();
        static NutritionValue Value(IEnumerable<(decimal Grams,decimal? C,decimal? P,decimal? F,decimal? H)> rows){var a=rows.ToList();decimal? Sum(Func<(decimal Grams,decimal? C,decimal? P,decimal? F,decimal? H),decimal?> pick)=>a.All(x=>pick(x).HasValue)?a.Sum(x=>pick(x)!.Value):(decimal?)null;return new(Sum(x=>x.C),Sum(x=>x.P),Sum(x=>x.F),Sum(x=>x.H),a.All(x=>x.C.HasValue),a.All(x=>x.P.HasValue),a.All(x=>x.F.HasValue),a.All(x=>x.H.HasValue));}
        var meals=selected.Select(e=>{var d=e.Dish!;var totalGrams=e.PlannedServings*(d.DefaultPortionGrams??0m);var perPersonGrams=e.PortionGramsPerPerson;var n=(Calories:d.CaloriesPer100Grams,Protein:d.ProteinPer100Grams,Fat:d.FatPer100Grams,Carbohydrates:d.CarbohydratesPer100Grams);return(new{e.Date,Meal=e.MealType!.Name,Dish=d.Name,PerPerson=Value([(perPersonGrams,perPersonGrams*n.Calories/100m,perPersonGrams*n.Protein/100m,perPersonGrams*n.Fat/100m,perPersonGrams*n.Carbohydrates/100m)]),TotalRows=new[]{(totalGrams,totalGrams*n.Calories/100m,totalGrams*n.Protein/100m,totalGrams*n.Fat/100m,totalGrams*n.Carbohydrates/100m)}});}).ToList();
        var days=meals.GroupBy(x=>x.Date).OrderBy(x=>x.Key).Select(g=>new{date=g.Key,total=Value(g.SelectMany(x=>x.TotalRows)),meals=g.Select(x=>new{meal=x.Meal,dish=x.Dish,perPerson=x.PerPerson})});
        var total=Value(meals.SelectMany(x=>x.TotalRows));
        return Ok(new{from=start,to=end,total,days});
    }
}
