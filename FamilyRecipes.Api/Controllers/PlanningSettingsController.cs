using FamilyRecipes.Api.Data;
using FamilyRecipes.Api.Entities;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace FamilyRecipes.Api.Controllers;

public sealed record BudgetInput(decimal? MonthlyBudget,string Currency,decimal? WeeklyBudget=null);
public sealed record NutritionInput(bool IsCaloriesEnabled,bool IsMacrosEnabled,decimal? DailyCalorieTarget,decimal? ProteinTarget,decimal? FatTarget,decimal? CarbohydratesTarget);

[ApiController,Route("api/planning/settings")]
[Microsoft.AspNetCore.Mvc.ServiceFilter(typeof(FamilyRecipes.Api.Services.RequireActiveHouseholdFilter))]
public sealed class PlanningSettingsController(FamilyRecipesContext db):ControllerBase
{
    [HttpGet("budget")] public async Task<IActionResult> Budget(CancellationToken ct)=>Ok(await db.BudgetSettings.AsNoTracking().OrderBy(x=>x.Id).FirstOrDefaultAsync(ct)??new BudgetSetting());
    [HttpPut("budget")] public async Task<IActionResult> SetBudget(BudgetInput input,CancellationToken ct){if(input.MonthlyBudget<0||input.WeeklyBudget<0||string.IsNullOrWhiteSpace(input.Currency)||input.Currency.Length!=3)return BadRequest(new{error="Укажите неотрицательный недельный/месячный бюджет и код валюты из трёх букв."});var row=await db.BudgetSettings.OrderBy(x=>x.Id).FirstOrDefaultAsync(ct);if(row is null){row=new BudgetSetting();db.BudgetSettings.Add(row);}row.MonthlyBudget=input.MonthlyBudget;row.WeeklyBudget=input.WeeklyBudget;row.Currency=input.Currency.ToUpperInvariant();row.UpdatedAt=DateTime.UtcNow;await db.SaveChangesAsync(ct);return Ok(row);}
    [HttpGet("nutrition")] public async Task<IActionResult> Nutrition(CancellationToken ct)=>Ok(await db.NutritionSettings.AsNoTracking().OrderBy(x=>x.Id).FirstOrDefaultAsync(ct)??new NutritionSetting());
    [HttpPut("nutrition")] public async Task<IActionResult> SetNutrition(NutritionInput input,CancellationToken ct){if(new[]{input.DailyCalorieTarget,input.ProteinTarget,input.FatTarget,input.CarbohydratesTarget}.Any(x=>x<0))return BadRequest(new{error="Цели питания не могут быть отрицательными."});var row=await db.NutritionSettings.OrderBy(x=>x.Id).FirstOrDefaultAsync(ct);if(row is null){row=new NutritionSetting();db.NutritionSettings.Add(row);}row.IsCaloriesEnabled=input.IsCaloriesEnabled;row.IsMacrosEnabled=input.IsMacrosEnabled;row.DailyCalorieTarget=input.DailyCalorieTarget;row.ProteinTarget=input.ProteinTarget;row.FatTarget=input.FatTarget;row.CarbohydratesTarget=input.CarbohydratesTarget;row.UpdatedAt=DateTime.UtcNow;await db.SaveChangesAsync(ct);return Ok(row);}
}
