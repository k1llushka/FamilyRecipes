using FamilyRecipes.Api.Data;
using FamilyRecipes.Api.Entities;
using FamilyRecipes.Api.Services;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace FamilyRecipes.Api.Controllers;

public sealed record PortionInput(string MealType,decimal Grams);
public sealed record FamilyMemberInput(string Name,List<PortionInput> Portions);
public sealed record DishPortionInput(decimal Grams);
public sealed record GenerateMenuInput(DateOnly StartDate,DateOnly EndDate);
public sealed record CreateMenuInput(string Name,DateOnly StartDate,DateOnly EndDate);
public sealed record ReplaceDishInput(int DishId);

[ApiController,Route("api/family-members")]
[Microsoft.AspNetCore.Mvc.ServiceFilter(typeof(FamilyRecipes.Api.Services.RequireActiveHouseholdFilter))]
public sealed class FamilyMembersController(FamilyRecipesContext db):ControllerBase
{
    [HttpGet] public async Task<IActionResult> Get(CancellationToken ct){var members=await db.FamilyMembers.AsNoTracking().Include(x=>x.Portions).ThenInclude(x=>x.MealType).OrderBy(x=>x.Id).Select(x=>new{Id=x.Id,Name=x.Name,IsActive=x.IsActive,CreatedAt=x.CreatedAt,Portions=x.Portions.Select(p=>new{mealTypeId=p.MealTypeId,mealType=p.MealType!.Key,portionGrams=p.PortionGrams})}).ToListAsync(ct);var overrides=await db.FamilyMemberDishPortions.AsNoTracking().Include(x=>x.Dish).Select(x=>new{memberId=x.FamilyMemberId,dishId=x.DishId,dish=x.Dish!.Name,portionGrams=x.PortionGrams}).ToListAsync(ct);return Ok(members.Select(m=>new{id=m.Id,name=m.Name,isActive=m.IsActive,createdAt=m.CreatedAt,portions=m.Portions,dishPortions=overrides.Where(x=>x.memberId==m.Id).Select(x=>new{dishId=x.dishId,dish=x.dish,portionGrams=x.portionGrams})}));}
    [HttpPost] public async Task<IActionResult> Create(FamilyMemberInput input,CancellationToken ct){if(string.IsNullOrWhiteSpace(input.Name)||input.Name.Length>120)return BadRequest(new{error="Укажите имя длиной до 120 символов."});if(input.Portions.Any(x=>x.Grams<=0||x.Grams>10000))return BadRequest(new{error="Граммовка порции должна быть положительной и не превышать 10 000 г."});var types=await db.MealTypes.Where(x=>x.IsActive).ToListAsync(ct);var map=types.ToDictionary(x=>x.Key,StringComparer.OrdinalIgnoreCase);if(input.Portions.Any(p=>!map.ContainsKey(p.MealType))||input.Portions.Select(x=>x.MealType).Distinct(StringComparer.OrdinalIgnoreCase).Count()!=input.Portions.Count)return BadRequest(new{error="Тип приёма пищи неизвестен или передан повторно."});var householdId=db.CurrentHouseholdId??throw new InvalidOperationException("Household context is required.");var m=new FamilyMember{HouseholdId=householdId,Name=input.Name.Trim(),Portions=input.Portions.Select(p=>new FamilyMemberPortion{HouseholdId=householdId,MealType=map[p.MealType],PortionGrams=p.Grams}).ToList()};db.FamilyMembers.Add(m);await db.SaveChangesAsync(ct);return CreatedAtAction(nameof(Get),new{id=m.Id},new{id=m.Id,name=m.Name,isActive=m.IsActive});}
    [HttpPatch("{id:int}/active")] public async Task<IActionResult> SetActive(int id,[FromBody]bool isActive,CancellationToken ct){var m=await db.FamilyMembers.FindAsync([id],ct);if(m is null)return NotFound();m.IsActive=isActive;await db.SaveChangesAsync(ct);return NoContent();}
    [HttpPut("{id:int}")] public async Task<IActionResult> Update(int id,FamilyMemberInput input,CancellationToken ct){if(string.IsNullOrWhiteSpace(input.Name)||input.Name.Length>120||input.Portions.Any(x=>x.Grams<=0||x.Grams>10000))return BadRequest(new{error="Проверьте имя и граммовки порций (до 10 000 г)."});var member=await db.FamilyMembers.Include(x=>x.Portions).FirstOrDefaultAsync(x=>x.Id==id,ct);if(member is null)return NotFound();var types=await db.MealTypes.Where(x=>x.IsActive).ToDictionaryAsync(x=>x.Key,StringComparer.OrdinalIgnoreCase,ct);if(input.Portions.Any(p=>!types.ContainsKey(p.MealType))||input.Portions.Select(p=>p.MealType).Distinct(StringComparer.OrdinalIgnoreCase).Count()!=input.Portions.Count)return BadRequest(new{error="Тип приёма пищи неизвестен или передан повторно."});member.Name=input.Name.Trim();var desired=input.Portions.ToDictionary(p=>types[p.MealType].Id);foreach(var current in member.Portions.ToList()){if(!desired.TryGetValue(current.MealTypeId,out var incoming))db.FamilyMemberPortions.Remove(current);else current.PortionGrams=incoming.Grams;}foreach(var item in desired.Where(p=>member.Portions.All(x=>x.MealTypeId!=p.Key)))member.Portions.Add(new FamilyMemberPortion{FamilyMemberId=id,MealTypeId=item.Key,PortionGrams=item.Value.Grams});await db.SaveChangesAsync(ct);return NoContent();}
    [HttpDelete("{id:int}")] public async Task<IActionResult> Delete(int id,CancellationToken ct){var member=await db.FamilyMembers.Include(x=>x.Portions).FirstOrDefaultAsync(x=>x.Id==id,ct);if(member is null)return NotFound();if(await db.MenuEntryMemberPortions.AnyAsync(x=>x.FamilyMemberId==id,ct))return Conflict(new{error="Участник используется в сохранённых меню. Деактивируйте его, чтобы сохранить историю."});db.FamilyMembers.Remove(member);await db.SaveChangesAsync(ct);return NoContent();}
    [HttpPut("{id:int}/dish-portions/{dishId:int}")] public async Task<IActionResult> SetDishPortion(int id,int dishId,DishPortionInput input,CancellationToken ct){if(input.Grams<=0||input.Grams>10000)return BadRequest(new{error="Порция должна быть от 0 до 10 000 г."});if(!await db.FamilyMembers.AnyAsync(x=>x.Id==id,ct)||!await db.Dishes.AnyAsync(x=>x.Id==dishId,ct))return NotFound();var row=await db.FamilyMemberDishPortions.FindAsync([id,dishId],ct);if(row is null){row=new FamilyMemberDishPortion{FamilyMemberId=id,DishId=dishId,PortionGrams=input.Grams};db.FamilyMemberDishPortions.Add(row);}else row.PortionGrams=input.Grams;await db.SaveChangesAsync(ct);return NoContent();}
    [HttpDelete("{id:int}/dish-portions/{dishId:int}")] public async Task<IActionResult> RemoveDishPortion(int id,int dishId,CancellationToken ct){var row=await db.FamilyMemberDishPortions.FindAsync([id,dishId],ct);if(row is null)return NotFound();db.FamilyMemberDishPortions.Remove(row);await db.SaveChangesAsync(ct);return NoContent();}
}

[ApiController,Route("api/dishes")]
[Microsoft.AspNetCore.Mvc.ServiceFilter(typeof(FamilyRecipes.Api.Services.RequireActiveHouseholdFilter))]
public sealed class DishesController(FamilyRecipesContext db):ControllerBase
{
    [HttpGet] public async Task<IActionResult> Get([FromQuery]int? categoryId,CancellationToken ct){var q=db.Dishes.AsNoTracking().Include(x=>x.Category).Include(x=>x.Ingredients).ThenInclude(x=>x.Ingredient).Include(x=>x.Steps).Where(x=>x.IsActive);if(categoryId.HasValue)q=q.Where(x=>x.CategoryId==categoryId);return Ok(await q.OrderBy(x=>x.CategoryId).ThenBy(x=>x.Name).Select(x=>new{id=x.Id,name=x.Name,categoryId=x.CategoryId,category=x.Category!.Name,description=x.Description,cookingTime=x.CookingTime,defaultPortionGrams=x.DefaultPortionGrams,cookingLossPercent=x.CookingLossPercent,status=x.Status,caloriesPer100Grams=x.CaloriesPer100Grams,proteinPer100Grams=x.ProteinPer100Grams,fatPer100Grams=x.FatPer100Grams,carbohydratesPer100Grams=x.CarbohydratesPer100Grams,isActive=x.IsActive,source=x.Source,ingredients=x.Ingredients.Select(i=>new{id=i.Id,ingredientId=i.IngredientId,name=i.Ingredient!.Name,quantity=i.Quantity,unit=i.Unit}),steps=x.Steps.OrderBy(st=>st.StepNumber).Select(st=>new{stepNumber=st.StepNumber,instruction=st.Instruction})}).ToListAsync(ct));}
    [HttpGet("categories")] public async Task<IActionResult> Categories(CancellationToken ct)=>Ok(await db.DishCategories.AsNoTracking().Where(x=>x.IsActive).OrderBy(x=>x.Id).ToListAsync(ct));
    [HttpPost] public async Task<IActionResult> Create(DishInput input,CancellationToken ct){var error=Validate(input);if(error is not null)return BadRequest(new{error});if(!await db.DishCategories.AnyAsync(x=>x.Id==input.CategoryId,ct))return BadRequest(new{error="Неизвестная категория блюда."});await using var tx=await db.Database.BeginTransactionAsync(ct);var ingredients=input.Ingredients??[];var names=ingredients.Select(x=>x.Name.Trim()).Distinct(StringComparer.OrdinalIgnoreCase).ToList();var known=await db.IngredientCatalog.Where(x=>names.Contains(x.Name)).ToListAsync(ct);var byName=known.ToDictionary(x=>x.Name,StringComparer.OrdinalIgnoreCase);var categoriesByName=(await db.IngredientCategories.AsNoTracking().ToListAsync(ct)).GroupBy(x=>x.Name).ToDictionary(g=>g.Key,g=>g.First());foreach(var item in ingredients){var key=item.Name.Trim();if(!byName.ContainsKey(key)){var ingredient=new CatalogIngredient{HouseholdId=db.CurrentHouseholdId??throw new InvalidOperationException("Household context is required."),Name=key,DefaultUnit=item.Unit.Trim()};var categoryName=IngredientClassifier.Classify(key);if(categoryName is not null&&categoriesByName.TryGetValue(categoryName,out var category))ingredient.CategoryId=category.Id;db.IngredientCatalog.Add(ingredient);byName[key]=ingredient;}}await db.SaveChangesAsync(ct);var dish=new Dish{HouseholdId=db.CurrentHouseholdId??throw new InvalidOperationException("Household context is required."),Name=input.Name.Trim(),CategoryId=input.CategoryId,Description=input.Description?.Trim(),CookingTime=input.CookingTime,DefaultPortionGrams=input.DefaultPortionGrams,CookingLossPercent=input.CookingLossPercent,Status=input.Status,IsActive=input.Status!="Inactive",CaloriesPer100Grams=input.CaloriesPer100Grams,ProteinPer100Grams=input.ProteinPer100Grams,FatPer100Grams=input.FatPer100Grams,CarbohydratesPer100Grams=input.CarbohydratesPer100Grams,Source=input.Source?.Trim(),Ingredients=ingredients.Select(x=>new DishIngredient{Ingredient=byName[x.Name.Trim()],IngredientId=byName[x.Name.Trim()].Id,Quantity=x.Quantity,Unit=x.Unit.Trim()}).ToList(),Steps=(input.Steps??[]).Select((x,i)=>new DishStep{StepNumber=i+1,Instruction=x.Trim()}).ToList()};db.Dishes.Add(dish);await db.SaveChangesAsync(ct);await tx.CommitAsync(ct);return CreatedAtAction(nameof(Get),new{id=dish.Id},new{id=dish.Id,name=dish.Name,status=dish.Status});}
    [HttpPut("{id:int}/recipe")] public async Task<IActionResult> UpdateRecipe(int id,DishInput input,CancellationToken ct){var error=Validate(input);if(error is not null)return BadRequest(new{error});if(!await db.DishCategories.AnyAsync(x=>x.Id==input.CategoryId,ct))return BadRequest(new{error="Неизвестная категория блюда."});var dish=await db.Dishes.Include(x=>x.Ingredients).Include(x=>x.Steps).FirstOrDefaultAsync(x=>x.Id==id,ct);if(dish is null)return NotFound();await using var tx=await db.Database.BeginTransactionAsync(ct);var ingredients=input.Ingredients??[];var names=ingredients.Select(x=>x.Name.Trim()).Distinct(StringComparer.OrdinalIgnoreCase).ToList();var known=await db.IngredientCatalog.Where(x=>names.Contains(x.Name)).ToListAsync(ct);var byName=known.ToDictionary(x=>x.Name,StringComparer.OrdinalIgnoreCase);var categoriesByName=(await db.IngredientCategories.AsNoTracking().ToListAsync(ct)).GroupBy(x=>x.Name).ToDictionary(g=>g.Key,g=>g.First());foreach(var item in ingredients){var key=item.Name.Trim();if(!byName.ContainsKey(key)){var ingredient=new CatalogIngredient{HouseholdId=db.CurrentHouseholdId??throw new InvalidOperationException("Household context is required."),Name=key,DefaultUnit=item.Unit.Trim()};var categoryName=IngredientClassifier.Classify(key);if(categoryName is not null&&categoriesByName.TryGetValue(categoryName,out var category))ingredient.CategoryId=category.Id;db.IngredientCatalog.Add(ingredient);byName[key]=ingredient;}}await db.SaveChangesAsync(ct);db.DishIngredients.RemoveRange(dish.Ingredients);db.DishSteps.RemoveRange(dish.Steps);await db.SaveChangesAsync(ct);dish.Name=input.Name.Trim();dish.CategoryId=input.CategoryId;dish.Description=input.Description?.Trim();dish.CookingTime=input.CookingTime;dish.DefaultPortionGrams=input.DefaultPortionGrams;dish.CookingLossPercent=input.CookingLossPercent;dish.Status=input.Status;dish.IsActive=input.Status!="Inactive";dish.Source=input.Source?.Trim();dish.CaloriesPer100Grams=input.CaloriesPer100Grams;dish.ProteinPer100Grams=input.ProteinPer100Grams;dish.FatPer100Grams=input.FatPer100Grams;dish.CarbohydratesPer100Grams=input.CarbohydratesPer100Grams;dish.Ingredients=ingredients.Select(x=>new DishIngredient{DishId=dish.Id,Ingredient=byName[x.Name.Trim()],IngredientId=byName[x.Name.Trim()].Id,Quantity=x.Quantity,Unit=x.Unit.Trim()}).ToList();dish.Steps=(input.Steps??[]).Select((x,i)=>new DishStep{DishId=dish.Id,StepNumber=i+1,Instruction=x.Trim()}).ToList();await db.SaveChangesAsync(ct);await tx.CommitAsync(ct);return NoContent();}
    [HttpPut("{id:int}/status")] public async Task<IActionResult> SetStatus(int id,[FromBody]string status,CancellationToken ct){if(status is not ("Ready" or "NeedsCompletion" or "Inactive"))return BadRequest(new{error="Статус должен быть Ready, NeedsCompletion или Inactive."});var dish=await db.Dishes.Include(x=>x.Ingredients).Include(x=>x.Steps).FirstOrDefaultAsync(x=>x.Id==id,ct);if(dish is null)return NotFound();if(status=="Ready"&&(dish.DefaultPortionGrams is null or <=0||dish.Ingredients.Count==0||dish.Steps.Count==0))return Conflict(new{error="Для готового блюда нужны масса выхода, ингредиенты и технология приготовления."});dish.Status=status;dish.IsActive=status!="Inactive";await db.SaveChangesAsync(ct);return NoContent();}
    private async Task<bool> IsReferencedAsync(int dishId, CancellationToken ct) =>
        await db.MenuEntries.AnyAsync(x => x.DishId == dishId, ct) ||
        await db.FamilyMemberDishPortions.AnyAsync(x => x.DishId == dishId, ct) ||
        await db.DishSourceCompositions.AnyAsync(x => x.DishId == dishId, ct);

    [HttpDelete("{id:int}")]
    public async Task<IActionResult> Delete(int id, CancellationToken ct)
    {
        try
        {
            var dish = await db.Dishes.Include(x => x.Ingredients).Include(x => x.Steps).FirstOrDefaultAsync(x => x.Id == id, ct);
            if (dish is null) return NotFound();
            if (await IsReferencedAsync(id, ct))
            {
                dish.Status = "Inactive";
                dish.IsActive = false;
                await db.SaveChangesAsync(ct);
                return Ok(new { message = "Блюдо используется в меню или истории и перенесено в архив." });
            }
            db.DishIngredients.RemoveRange(dish.Ingredients);
            db.DishSteps.RemoveRange(dish.Steps);
            db.Dishes.Remove(dish);
            await db.SaveChangesAsync(ct);
            return NoContent();
        }
        catch (Exception ex)
        {
            return BadRequest(new { error = "Не удалось удалить блюдо: " + ex.Message });
        }
    }

    [HttpPost("bulk-delete"), HttpDelete("bulk-delete")]
    public async Task<IActionResult> BulkDelete([FromBody] BulkDeleteDishesInput input, CancellationToken ct)
    {
        var ids = input.DishIds ?? [];
        if (ids.Count == 0) return BadRequest(new { error = "Укажите блюда для удаления." });
        await using var tx = await db.Database.BeginTransactionAsync(ct);
        try
        {
            var householdDishes = await db.Dishes.Include(x => x.Ingredients).Include(x => x.Steps).Where(x => ids.Contains(x.Id)).ToListAsync(ct);
            var deletedCount = 0;
            var archivedCount = 0;
            foreach (var dish in householdDishes)
            {
                if (await IsReferencedAsync(dish.Id, ct))
                {
                    dish.Status = "Inactive";
                    dish.IsActive = false;
                    archivedCount++;
                }
                else
                {
                    db.DishIngredients.RemoveRange(dish.Ingredients);
                    db.DishSteps.RemoveRange(dish.Steps);
                    db.Dishes.Remove(dish);
                    deletedCount++;
                }
            }
            await db.SaveChangesAsync(ct);
            await tx.CommitAsync(ct);
            return Ok(new { deletedCount, archivedCount, total = ids.Count });
        }
        catch (Exception ex)
        {
            await tx.RollbackAsync(ct);
            return BadRequest(new { error = "Не удалось удалить выбранные блюда: " + ex.Message });
        }
    }

    [HttpPost("clear-all"), HttpDelete("clear-all")]
    public async Task<IActionResult> ClearAll(CancellationToken ct)
    {
        await using var tx = await db.Database.BeginTransactionAsync(ct);
        try
        {
            var allDishes = await db.Dishes.Include(x => x.Ingredients).Include(x => x.Steps).ToListAsync(ct);
            var deletedCount = 0;
            var archivedCount = 0;
            foreach (var dish in allDishes)
            {
                if (await IsReferencedAsync(dish.Id, ct))
                {
                    dish.Status = "Inactive";
                    dish.IsActive = false;
                    archivedCount++;
                }
                else
                {
                    db.DishIngredients.RemoveRange(dish.Ingredients);
                    db.DishSteps.RemoveRange(dish.Steps);
                    db.Dishes.Remove(dish);
                    deletedCount++;
                }
            }
            await db.SaveChangesAsync(ct);
            await tx.CommitAsync(ct);
            return Ok(new { deletedCount, archivedCount, total = allDishes.Count });
        }
        catch (Exception ex)
        {
            await tx.RollbackAsync(ct);
            return BadRequest(new { error = "Не удалось очистить каталог блюд: " + ex.Message });
        }
    }
    private static string? Validate(DishInput i){var ingredients=i.Ingredients??[];var steps=i.Steps??[];var badRecipe= i.DefaultPortionGrams is null or <=0||ingredients.Count==0||ingredients.Any(x=>string.IsNullOrWhiteSpace(x.Name)||x.Name.Length>150||x.Quantity<=0||string.IsNullOrWhiteSpace(x.Unit)||x.Unit.Length>30)||steps.Count==0||steps.Any(string.IsNullOrWhiteSpace)||steps.Any(x=>x.Length>1500);return string.IsNullOrWhiteSpace(i.Name)||i.Name.Length>160?"Название блюда обязательно и не длиннее 160 символов.":i.CookingTime<0?"Время приготовления не может быть отрицательным.":i.CookingLossPercent is <0 or >=100?"Потери при приготовлении задаются от 0 до 100%.":i.Status is not ("Ready" or "NeedsCompletion" or "Inactive")?"Неизвестный статус блюда.":i.Status=="Ready"&&badRecipe?"Для готового блюда нужны масса выхода, ингредиенты с количеством и единицами и технология приготовления.":ingredients.GroupBy(x=>x.Name.Trim().ToUpperInvariant()+"|"+x.Unit.Trim().ToUpperInvariant()).Any(g=>g.Count()>1)?"Одинаковые ингредиенты с одинаковыми единицами передайте одной строкой.":new[]{i.CaloriesPer100Grams,i.ProteinPer100Grams,i.FatPer100Grams,i.CarbohydratesPer100Grams}.Any(x=>x<0)?"Нутриентные значения не могут быть отрицательными.":null;}
}
public sealed record BulkDeleteDishesInput(List<int> DishIds);
public sealed record DishIngredientInput(string Name,decimal Quantity,string Unit);
public sealed record DishInput(string Name,int CategoryId,string? Description,int? CookingTime,decimal? DefaultPortionGrams,decimal? CaloriesPer100Grams,decimal? ProteinPer100Grams,decimal? FatPer100Grams,decimal? CarbohydratesPer100Grams,string? Source,List<DishIngredientInput>? Ingredients=null,List<string>? Steps=null,decimal? CookingLossPercent=null,string Status="NeedsCompletion");

[ApiController,Route("api/planning/ingredients")]
[Microsoft.AspNetCore.Mvc.ServiceFilter(typeof(FamilyRecipes.Api.Services.RequireActiveHouseholdFilter))]
public sealed class IngredientCatalogController(FamilyRecipesContext db):ControllerBase
{
    [HttpGet] public async Task<IActionResult> Get(CancellationToken ct)=>Ok(await db.IngredientCatalog.AsNoTracking().Include(x=>x.Category).OrderBy(x=>x.Name).Select(x=>new{id=x.Id,name=x.Name,defaultUnit=x.DefaultUnit,averagePrice=x.AveragePrice,priceUnit=x.PriceUnit,isActive=x.IsActive,categoryId=x.CategoryId,category=x.Category==null?null:x.Category.Name}).ToListAsync(ct));
    [HttpGet("categories")] public async Task<IActionResult> Categories(CancellationToken ct)=>Ok(await db.IngredientCategories.AsNoTracking().OrderBy(x=>x.SortOrder).ThenBy(x=>x.Name).Select(x=>new{id=x.Id,name=x.Name,sortOrder=x.SortOrder}).ToListAsync(ct));
    [HttpPut("{id:int}/category")] public async Task<IActionResult> SetCategory(int id,[FromBody]int? categoryId,CancellationToken ct){var row=await db.IngredientCatalog.FindAsync([id],ct);if(row is null)return NotFound();if(categoryId.HasValue&&!await db.IngredientCategories.AnyAsync(x=>x.Id==categoryId,ct))return BadRequest(new{error="Категория продукта не найдена."});row.CategoryId=categoryId;await db.SaveChangesAsync(ct);return NoContent();}
    [HttpPut("{id:int}/price")] public async Task<IActionResult> SetPrice(int id,IngredientPriceInput input,CancellationToken ct){if(input.AveragePrice<0||string.IsNullOrWhiteSpace(input.PriceUnit)||input.PriceUnit.Length>30)return BadRequest(new{error="Укажите цену не меньше нуля и единицу цены."});var row=await db.IngredientCatalog.FindAsync([id],ct);if(row is null)return NotFound();row.AveragePrice=input.AveragePrice;row.PriceUnit=input.PriceUnit.Trim();await db.SaveChangesAsync(ct);return NoContent();}
}
public sealed record IngredientPriceInput(decimal? AveragePrice,string? PriceUnit);

[ApiController,Route("api/menu")]
[Microsoft.AspNetCore.Mvc.ServiceFilter(typeof(FamilyRecipes.Api.Services.RequireActiveHouseholdFilter))]
public sealed class MenuController(FamilyRecipesContext db,MenuGenerationService generator,MenuRuleProvider ruleProvider):ControllerBase
{
    [HttpGet("rules")] public async Task<IActionResult> Rules(CancellationToken ct)=>Ok((await ruleProvider.LoadAsync(ct)).Values.OrderBy(x=>x.SortOrder).Select(x=>new{mealTypeId=x.MealTypeId,key=x.Key,name=x.Name,preparationDurationDays=x.PreparationDurationDays,maxMonthlyOccurrences=x.MaxMonthlyOccurrences,isActive=x.IsActive,isHouseholdOverride=x.IsHouseholdOverride}));
    [HttpPut("rules/{mealTypeId:int}")] public async Task<IActionResult> UpdateRule(int mealTypeId,MenuGenerationRuleInput input,CancellationToken ct){if(input.PreparationDurationDays is <1 or >31||input.MaxMonthlyOccurrences is <1 or >31)return BadRequest(new{error="Длительность и месячный лимит должны быть от 1 до 31."});if(!await db.MealTypes.AnyAsync(x=>x.Id==mealTypeId,ct))return NotFound();var householdId=db.CurrentHouseholdId??throw new InvalidOperationException("Household context is required.");var row=await db.HouseholdMenuGenerationRules.FirstOrDefaultAsync(x=>x.HouseholdId==householdId&&x.MealTypeId==mealTypeId,ct);if(row is null){row=new HouseholdMenuGenerationRule{HouseholdId=householdId,MealTypeId=mealTypeId};db.HouseholdMenuGenerationRules.Add(row);}row.PreparationDurationDays=input.PreparationDurationDays;row.MaxMonthlyOccurrences=input.MaxMonthlyOccurrences;row.IsActive=input.IsActive;row.UpdatedAt=DateTime.UtcNow;await db.SaveChangesAsync(ct);return NoContent();}
    [HttpPost("generate")] public async Task<IActionResult> Preview(GenerateMenuInput input,CancellationToken ct){try{return Ok(await generator.Preview(input.StartDate,input.EndDate,ct));}catch(MenuGenerationException e){return Conflict(new{error=e.Message});}}
}
public sealed record MenuGenerationRuleInput(int PreparationDurationDays,int MaxMonthlyOccurrences,bool IsActive=true);

[ApiController,Route("api/menu-plans")]
[Microsoft.AspNetCore.Mvc.ServiceFilter(typeof(FamilyRecipes.Api.Services.RequireActiveHouseholdFilter))]
public sealed class MenuPlansController(FamilyRecipesContext db,MenuGenerationService generator,MenuRuleProvider ruleProvider):ControllerBase
{
    [HttpGet]
    public async Task<IActionResult> Get([FromQuery]DateOnly? from,[FromQuery]DateOnly? to,CancellationToken ct)
    {
        var q=db.MenuPlans.AsNoTracking().AsQueryable();
        if(from.HasValue)q=q.Where(x=>x.EndDate>=from);
        if(to.HasValue)q=q.Where(x=>x.StartDate<=to);
        var plans=await q.OrderByDescending(x=>x.StartDate).ThenByDescending(x=>x.Id).Select(x=>new
        {
            id=x.Id,name=x.Name,startDate=x.StartDate,endDate=x.EndDate,status=x.Status,createdAt=x.CreatedAt,
            entryCount=x.Entries.Count,
            // Kept for backwards compatibility with the existing clients, but the detail endpoint is the
            // authoritative source: a list of 30 days x 3 meals is too heavy to load for every screen.
            entries=x.Entries.OrderBy(e=>e.Date).Select(e=>new{id=e.Id,date=e.Date,mealTypeId=e.MealTypeId,meal=e.MealType!.Name,dishId=e.DishId,dish=e.Dish!.Name,portionGramsPerPerson=e.PortionGramsPerPerson,plannedServings=e.PlannedServings,groupId=e.GroupId,preparationBatchId=e.PreparationBatchId,isReheated=e.IsReheated,isLocked=e.IsLocked,memberPortions=e.MemberPortions.Select(p=>new{familyMemberId=p.FamilyMemberId,name=p.FamilyMember!.Name,grams=p.PortionGrams})})
        }).ToListAsync(ct);
        return Ok(plans);
    }

    /// <summary>Full plan with every meal, portion and ingredient of each dish.</summary>
    [HttpGet("{id:int}")]
    public async Task<IActionResult> GetById(int id,CancellationToken ct)
    {
        var plan=await db.MenuPlans.AsNoTracking()
            .Include(x=>x.Entries).ThenInclude(x=>x.MealType)
            .Include(x=>x.Entries).ThenInclude(x=>x.Dish).ThenInclude(x=>x!.Category)
            .Include(x=>x.Entries).ThenInclude(x=>x.Dish).ThenInclude(x=>x!.Ingredients).ThenInclude(x=>x.Ingredient)
            .Include(x=>x.Entries).ThenInclude(x=>x.MemberPortions).ThenInclude(x=>x.FamilyMember)
            .FirstOrDefaultAsync(x=>x.Id==id,ct);
        if(plan is null)return NotFound(new{error="План меню не найден."});
        return Ok(new
        {
            id=plan.Id,name=plan.Name,startDate=plan.StartDate,endDate=plan.EndDate,status=plan.Status,createdAt=plan.CreatedAt,
            entryCount=plan.Entries.Count,
            entries=plan.Entries.OrderBy(e=>e.Date).ThenBy(e=>e.MealType!.SortOrder).Select(e=>new
            {
                id=e.Id,date=e.Date,mealTypeId=e.MealTypeId,meal=e.MealType!.Name,
                dishId=e.DishId,dish=e.Dish!.Name,category=e.Dish.Category?.Name,
                portionGramsPerPerson=e.PortionGramsPerPerson,plannedServings=e.PlannedServings,
                caloriesPer100Grams=e.Dish.CaloriesPer100Grams,proteinPer100Grams=e.Dish.ProteinPer100Grams,
                fatPer100Grams=e.Dish.FatPer100Grams,carbohydratesPer100Grams=e.Dish.CarbohydratesPer100Grams,
                cookingTime=e.Dish.CookingTime,groupId=e.GroupId,preparationBatchId=e.PreparationBatchId,
                isReheated=e.IsReheated,isLocked=e.IsLocked,
                ingredients=e.Dish.Ingredients.Select(i=>new{name=i.Ingredient!.Name,quantity=i.Quantity,unit=i.Unit,category=i.Ingredient.Category==null?null:i.Ingredient.Category.Name}),
                steps=e.Dish.Steps.OrderBy(s=>s.StepNumber).Select(s=>new{stepNumber=s.StepNumber,instruction=s.Instruction}),
                memberPortions=e.MemberPortions.Select(p=>new{familyMemberId=p.FamilyMemberId,name=p.FamilyMember!.Name,grams=p.PortionGrams})
            })
        });
    }

    /// <summary>
    /// Two plans created for the same period used to be indistinguishable in the pickers.
    /// A duplicate name is disambiguated with the period instead of being rejected.
    /// </summary>
    private async Task<string> UniqueNameAsync(string requested,DateOnly start,DateOnly end,CancellationToken ct)
    {
        var name=requested.Trim();
        var exists=await db.MenuPlans.AnyAsync(x=>x.Name==name,ct);
        if(!exists)return name;
        var suffix=$" · {start:dd.MM}–{end:dd.MM}";
        if(!name.EndsWith(suffix,StringComparison.Ordinal))
        {
            var candidate=(name.Length+suffix.Length<=160?name:suffix.Trim())+suffix;
            if(!await db.MenuPlans.AnyAsync(x=>x.Name==candidate,ct))return candidate;
            name=candidate;            
        }
        for(var index=2;index<100;index++)
        {
            var candidate=$"{name} ({index})";
            if(candidate.Length>160)candidate=candidate[..160];
            if(!await db.MenuPlans.AnyAsync(x=>x.Name==candidate,ct))return candidate;
        }
        return name;
    }
    /// <summary>Calling this endpoint is the user's explicit confirmation to persist a generated plan.</summary>
    [HttpPost] public async Task<IActionResult> Create(CreateMenuInput input,CancellationToken ct){if(string.IsNullOrWhiteSpace(input.Name)||input.Name.Length>160)return BadRequest(new{error="Укажите название плана до 160 символов."});MenuPreview preview;try{preview=await generator.Preview(input.StartDate,input.EndDate,ct);}catch(MenuGenerationException e){return Conflict(new{error=e.Message});}await using var tx=await db.Database.BeginTransactionAsync(ct);var plan=new MenuPlan{HouseholdId=db.CurrentHouseholdId??throw new InvalidOperationException("Household context is required."),Name=await UniqueNameAsync(input.Name,input.StartDate,input.EndDate,ct),StartDate=input.StartDate,EndDate=input.EndDate,Status="Confirmed",Entries=preview.Entries.Select(e=>new MenuEntry{Date=e.Date,MealTypeId=db.MealTypes.Where(t=>t.Name==e.Meal).Select(t=>t.Id).First(),DishId=e.DishId,PortionGramsPerPerson=e.PortionGramsPerPerson,PlannedServings=e.PlannedServings,GroupId=e.GroupId,PreparationBatchId=e.PreparationBatchId,IsReheated=e.IsReheated,IsLocked=e.IsLocked,MemberPortions=e.MemberPortions.Select(p=>new MenuEntryMemberPortion{FamilyMemberId=p.FamilyMemberId,PortionGrams=p.Grams}).ToList()}).ToList()};db.MenuPlans.Add(plan);await db.SaveChangesAsync(ct);await tx.CommitAsync(ct);return CreatedAtAction(nameof(Get),new{id=plan.Id},new{id=plan.Id,name=plan.Name,startDate=plan.StartDate,endDate=plan.EndDate,status=plan.Status,entries=preview.Entries});}
    /// <summary>
    /// Builds a proposal for an existing plan without touching it. The user reviews the result and
    /// only then calls regenerate, so an old plan is never destroyed before the new one is accepted.
    /// </summary>
    [HttpPost("{planId:int}/regenerate-preview")]
    public async Task<IActionResult> RegeneratePreview(int planId,CancellationToken ct)
    {
        var plan=await db.MenuPlans.AsNoTracking().Include(x=>x.Entries).ThenInclude(x=>x.MealType)
            .Include(x=>x.Entries).ThenInclude(x=>x.MemberPortions).ThenInclude(x=>x.FamilyMember)
            .FirstOrDefaultAsync(x=>x.Id==planId,ct);
        if(plan is null)return NotFound(new{error="План меню не найден."});
        var fixedEntries=plan.Entries.Where(x=>x.IsLocked).Select(x=>new PlannedDish(x.Date,x.MealType!.Name,x.Dish?.Name??"",x.DishId,x.PortionGramsPerPerson,x.PlannedServings,x.GroupId,x.MemberPortions.Select(p=>new PlannedMemberPortion(p.FamilyMemberId,p.FamilyMember?.Name??"",p.PortionGrams)).ToList(),x.PreparationBatchId??Guid.Empty,x.IsReheated,true)).ToList();
        try
        {
            var preview=await generator.Preview(plan.StartDate,plan.EndDate,ct,plan.Id,fixedEntries);
            return Ok(preview);
        }
        catch(MenuGenerationException e){return Conflict(new{error=e.Message});}
    }

    /// <summary>Rebuilds unlocked preparation batches and keeps all locked batches unchanged.</summary>
    [HttpPost("{planId:int}/regenerate")]
    public async Task<IActionResult> Regenerate(int planId,CancellationToken ct)
    {
        var ownsTransaction=db.Database.CurrentTransaction is null;
        await using var tx=ownsTransaction?await db.Database.BeginTransactionAsync(System.Data.IsolationLevel.Serializable,ct):null;
        var plan=await db.MenuPlans.Include(x=>x.Entries).ThenInclude(x=>x.MealType).Include(x=>x.Entries).ThenInclude(x=>x.MemberPortions).ThenInclude(x=>x.FamilyMember).FirstOrDefaultAsync(x=>x.Id==planId,ct);
        if(plan is null)return NotFound(new{error="План меню не найден."});
        var fixedEntries=plan.Entries.Where(x=>x.IsLocked).Select(x=>new PlannedDish(x.Date,x.MealType!.Name,x.Dish?.Name??"",x.DishId,x.PortionGramsPerPerson,x.PlannedServings,x.GroupId,x.MemberPortions.Select(p=>new PlannedMemberPortion(p.FamilyMemberId,p.FamilyMember?.Name??"",p.PortionGrams)).ToList(),x.PreparationBatchId??Guid.Empty,x.IsReheated,true)).ToList();
        MenuPreview preview;
        try{preview=await generator.Preview(plan.StartDate,plan.EndDate,ct,plan.Id,fixedEntries);}
        catch(MenuGenerationException e){return Conflict(new{error=e.Message});}
        var unlocked=plan.Entries.Where(x=>!x.IsLocked).ToList();db.MenuEntries.RemoveRange(unlocked);
        var mealIds=await db.MealTypes.ToDictionaryAsync(x=>x.Name,x=>x.Id,ct);
        db.MenuEntries.AddRange(preview.Entries.Where(x=>!x.IsLocked).Select(e=>new MenuEntry{MenuPlanId=plan.Id,Date=e.Date,MealTypeId=mealIds[e.Meal],DishId=e.DishId,PortionGramsPerPerson=e.PortionGramsPerPerson,PlannedServings=e.PlannedServings,GroupId=e.GroupId,PreparationBatchId=e.PreparationBatchId,IsReheated=e.IsReheated,IsLocked=e.IsLocked,MemberPortions=e.MemberPortions.Select(p=>new MenuEntryMemberPortion{FamilyMemberId=p.FamilyMemberId,PortionGrams=p.Grams}).ToList()}));
        await db.SaveChangesAsync(ct);if(tx is not null)await tx.CommitAsync(ct);return Ok(new{planId=plan.Id,entries=preview.Entries.Count,lockedBatches=fixedEntries.Select(x=>x.PreparationBatchId).Distinct().Count()});
    }    [HttpPost("{planId:int}/entries/{entryId:int}/replace")] public async Task<IActionResult> ReplaceBatch(int planId,int entryId,ReplaceDishInput input,CancellationToken ct){var plan=await db.MenuPlans.FirstOrDefaultAsync(x=>x.Id==planId,ct);if(plan is null)return NotFound(new{error="План не найден."});var target=await db.MenuEntries.Include(x=>x.Dish).ThenInclude(x=>x!.Category).Include(x=>x.MemberPortions).FirstOrDefaultAsync(x=>x.Id==entryId&&x.MenuPlanId==planId,ct);if(target is null)return NotFound(new{error="Позиция меню не найдена."});if(target.DishId==input.DishId)return NoContent();var replacement=await db.Dishes.Include(x=>x.Category).Include(x=>x.Ingredients).Include(x=>x.Steps).FirstOrDefaultAsync(x=>x.Id==input.DishId&&x.IsActive&&x.Status=="Ready"&&x.DefaultPortionGrams>0&&x.Ingredients.Any()&&x.Steps.Any(),ct);if(replacement is null)return Conflict(new{error="Новое блюдо должно быть активным и иметь полную рецептуру."});if(replacement.CategoryId!=target.Dish!.CategoryId)return BadRequest(new{error="Заменяйте блюдо вариантом из той же категории."});var batchEntries=await db.MenuEntries.Include(x=>x.MemberPortions).Where(x=>x.MenuPlanId==planId&&(target.PreparationBatchId!=null?x.PreparationBatchId==target.PreparationBatchId:x.GroupId==target.GroupId&&x.DishId==target.DishId)).ToListAsync(ct);var rule=(await ruleProvider.LoadAsync(ct)).Values.FirstOrDefault(x=>x.MealTypeId==target.MealTypeId&&x.IsActive);if(rule is null)return Conflict(new{error="Для приёма пищи не настроено активное месячное ограничение."});var fromMonth=batchEntries.Min(x=>new DateOnly(x.Date.Year,x.Date.Month,1));var toMonth=batchEntries.Max(x=>new DateOnly(x.Date.Year,x.Date.Month,DateTime.DaysInMonth(x.Date.Year,x.Date.Month)));var usedRows=await db.MenuEntries.AsNoTracking().Include(x=>x.MenuPlan).Where(x=>x.DishId==replacement.Id&&x.MenuPlan!.Status=="Confirmed"&&x.Date>=fromMonth&&x.Date<=toMonth&&!(x.MenuPlanId==planId&&(target.PreparationBatchId!=null?x.PreparationBatchId==target.PreparationBatchId:x.GroupId==target.GroupId&&x.DishId==target.DishId))).Select(x=>new{x.Date,x.PreparationBatchId,x.GroupId,x.MenuPlanId}).ToListAsync(ct);foreach(var month in batchEntries.Select(x=>(x.Date.Year,x.Date.Month)).Distinct()){var used=usedRows.Where(x=>x.Date.Year==month.Year&&x.Date.Month==month.Month).Select(x=>x.PreparationBatchId is Guid b?$"b:{b}":$"g:{x.MenuPlanId}:{x.GroupId}").Distinct().Count();if(used+1>rule.MaxMonthlyOccurrences)return Conflict(new{error=$"Замена превысит лимит блюда {replacement.Name} за {month.Month:D2}.{month.Year}."});}var activeMemberCount=await db.FamilyMembers.CountAsync(x=>x.IsActive,ct);foreach(var entry in batchEntries){var grams=entry.MemberPortions.Count>0?entry.MemberPortions.Sum(x=>x.PortionGrams):entry.PortionGramsPerPerson*activeMemberCount;entry.DishId=replacement.Id;entry.PlannedServings=grams/replacement.DefaultPortionGrams!.Value;entry.PortionGramsPerPerson=entry.MemberPortions.Count==0?entry.PortionGramsPerPerson:grams/entry.MemberPortions.Count;entry.IsLocked=true;}await db.SaveChangesAsync(ct);return NoContent();}
    [HttpPatch("{planId:int}/entries/{entryId:int}/lock")] public async Task<IActionResult> SetLocked(int planId,int entryId,[FromBody]bool isLocked,CancellationToken ct){var entry=await db.MenuEntries.FirstOrDefaultAsync(x=>x.Id==entryId&&x.MenuPlanId==planId,ct);if(entry is null)return NotFound();var dinnerId=await db.MealTypes.Where(x=>x.Key=="Dinner").Select(x=>x.Id).FirstOrDefaultAsync(ct);var batch=db.MenuEntries.Where(x=>x.MenuPlanId==planId&&(entry.MealTypeId==dinnerId||entry.PreparationBatchId==null?x.GroupId==entry.GroupId:x.PreparationBatchId==entry.PreparationBatchId));await batch.ExecuteUpdateAsync(setters=>setters.SetProperty(x=>x.IsLocked,isLocked),ct);return NoContent();}
    [HttpDelete("{id:int}")] public async Task<IActionResult> DeletePlan(int id,CancellationToken ct){var plan=await db.MenuPlans.FindAsync([id],ct);if(plan is null)return NotFound();db.MenuPlans.Remove(plan);await db.SaveChangesAsync(ct);return NoContent();}
}
