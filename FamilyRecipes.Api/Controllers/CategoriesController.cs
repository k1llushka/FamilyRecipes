using FamilyRecipes.Api.Data; using Microsoft.AspNetCore.Mvc; using Microsoft.EntityFrameworkCore;
namespace FamilyRecipes.Api.Controllers;
[ApiController,Route("api/[controller]")] public sealed class CategoriesController(FamilyRecipesContext db):ControllerBase
{ [HttpGet] public async Task<IActionResult> Get()=>Ok(await db.Categories.AsNoTracking().OrderBy(x=>x.Id).Select(x=>new{x.Id,x.Name,RecipeCount=x.Recipes.Count}).ToListAsync()); }
