using FamilyRecipes.Api.Data;
using FamilyRecipes.Api.Entities;
using FamilyRecipes.Api.Services;
using Microsoft.EntityFrameworkCore;
using Xunit;

namespace FamilyRecipes.Api.Tests;

/// <summary>SQL Server integration checks. Every fixture runs inside a rolled-back transaction.</summary>
[Collection(TenantPreferencesSqlCollection.Name)]
public sealed class MenuGenerationSqlTests
{
    private static Task<(FamilyRecipesContext Db, Microsoft.EntityFrameworkCore.Storage.IDbContextTransaction Tx)> Begin() => SqlTestDatabase.BeginAsync();

    private static async Task SeedFamily(FamilyRecipesContext db, bool twoMembers = false)
    {
        var types = await db.MealTypes.ToDictionaryAsync(x => x.Key);
        var members = new List<FamilyMember>
        {
            new() { HouseholdId=db.CurrentHouseholdId!.Value, Name = "Test member A", Portions = types.Values.Select(t => new FamilyMemberPortion { HouseholdId=db.CurrentHouseholdId!.Value, MealTypeId=t.Id, PortionGrams=t.Key=="Breakfast"?250:t.Key=="Lunch"?400:350 }).ToList() }
        };
        if (twoMembers) members.Add(new() { HouseholdId=db.CurrentHouseholdId!.Value, Name = "Test member B", Portions = types.Values.Select(t => new FamilyMemberPortion { HouseholdId=db.CurrentHouseholdId!.Value, MealTypeId=t.Id, PortionGrams=t.Key=="Breakfast"?200:t.Key=="Lunch"?300:300 }).ToList() });
        db.FamilyMembers.AddRange(members);
        await db.SaveChangesAsync();
    }

    private static async Task AddReadyDishes(FamilyRecipesContext db, string categoryKey, int count, string prefix)
    {
        var category = await db.DishCategories.SingleAsync(x => x.Key == categoryKey);
        db.Dishes.AddRange(Enumerable.Range(1, count).Select(i => new Dish
        {
            Name = $"{prefix} {Guid.NewGuid():N}-{i}", CategoryId=category.Id,
            DefaultPortionGrams=100, Status="Ready", IsActive=true,
            Ingredients=[new DishIngredient{Ingredient=new CatalogIngredient{Name=$"Test ingredient {Guid.NewGuid():N}",DefaultUnit="г"},Quantity=100,Unit="г"}],
            Steps=[new DishStep{StepNumber=1,Instruction="Тестовый шаг приготовления"}]
        }));
        await db.SaveChangesAsync();
    }

    [Fact]
    public async Task Week_uses_reheating_batches_and_member_specific_portions()
    {
        var (db, tx) = await Begin();
        try
        {
            await SeedFamily(db, twoMembers:true);
            await AddReadyDishes(db,"Breakfasts",3,"Breakfast");
            await AddReadyDishes(db,"Soups",3,"Soup");
            await AddReadyDishes(db,"CombinedDinners",2,"Dinner");
            var dish=await db.Dishes.Where(x=>x.Name.StartsWith("Breakfast ")).OrderBy(x=>x.Id).FirstAsync();
            var member=await db.FamilyMembers.OrderBy(x=>x.Id).FirstAsync();
            db.FamilyMemberDishPortions.Add(new FamilyMemberDishPortion{FamilyMemberId=member.Id,DishId=dish.Id,PortionGrams=325});
            await db.SaveChangesAsync();

            var service=new MenuGenerationService(db,new MenuRuleProvider(db));
            Assert.Equal(3,(await service.Preview(new DateOnly(2035,1,1),new DateOnly(2035,1,1))).Entries.Count);
            var preview=await service.Preview(new DateOnly(2035,1,1),new DateOnly(2035,1,7));
            Assert.Equal(21,preview.Entries.Count);
            var soups=preview.Entries.Where(x=>x.Meal=="Обед").ToList();
            Assert.Equal(3,soups.Select(x=>x.PreparationBatchId).Distinct().Count());
            Assert.Equal(4,preview.Entries.Where(x=>x.Meal=="Ужин").Select(x=>x.PreparationBatchId).Distinct().Count());
            Assert.All(soups.GroupBy(x=>x.PreparationBatchId),g=>{var ordered=g.OrderBy(x=>x.Date).ToList();Assert.False(ordered[0].IsReheated);Assert.All(ordered.Skip(1),entry=>Assert.True(entry.IsReheated));});
            Assert.All(preview.Entries.Where(x=>x.Meal=="Завтрак").Zip(preview.Entries.Where(x=>x.Meal=="Завтрак").Skip(1)),pair=>Assert.NotEqual(pair.First.DishId,pair.Second.DishId));
            var overridden=preview.Entries.First(x=>x.DishId==dish.Id);
            Assert.Equal(325,overridden.MemberPortions.Single(x=>x.FamilyMemberId==member.Id).Grams);
            Assert.Equal(5.25m,overridden.PlannedServings); // 325 + 200 g against a 100 g base recipe.
        }
        finally { await tx.RollbackAsync(); await db.DisposeAsync(); }
    }

    [Fact]
    public async Task Month_respects_three_occurrences_per_dish_and_repeats_within_batch()
    {
        var (db, tx) = await Begin();
        try
        {
            await SeedFamily(db);
            await AddReadyDishes(db,"Breakfasts",11,"Breakfast");
            await AddReadyDishes(db,"Soups",4,"Soup");
            await AddReadyDishes(db,"CombinedDinners",6,"Dinner");
            var preview=await new MenuGenerationService(db,new MenuRuleProvider(db)).Preview(new DateOnly(2036,2,1),new DateOnly(2036,2,28));
            var occurrences=preview.Entries.GroupBy(x=>x.DishId).Select(g=>g.Select(x=>x.PreparationBatchId).Distinct().Count());
            Assert.All(occurrences,count=>Assert.InRange(count,1,3));
            Assert.Equal(28,preview.Entries.Select(x=>x.Date).Distinct().Count());
            Assert.Contains(preview.Entries.GroupBy(x=>x.PreparationBatchId),g=>g.Count()>1);
        }
        finally { await tx.RollbackAsync(); await db.DisposeAsync(); }
    }

    [Fact]
    public async Task Insufficient_breakfast_options_fails_instead_of_silently_repeating()
    {
        var (db, tx) = await Begin();
        try
        {
            await SeedFamily(db);
            await AddReadyDishes(db,"Breakfasts",1,"Only breakfast");
            await AddReadyDishes(db,"Soups",1,"Soup");
            await AddReadyDishes(db,"CombinedDinners",1,"Dinner");
            var error=await Assert.ThrowsAsync<MenuGenerationException>(()=>new MenuGenerationService(db,new MenuRuleProvider(db)).Preview(new DateOnly(2037,3,1),new DateOnly(2037,3,2)));
            Assert.Contains("Недостаточно",error.Message);
        }
        finally { await tx.RollbackAsync(); await db.DisposeAsync(); }
    }

    [Fact]
    public async Task Month_boundary_respects_confirmed_history_in_the_new_month()
    {
        var (db, tx) = await Begin();
        try
        {
            await SeedFamily(db);
            await AddReadyDishes(db,"Breakfasts",3,"Breakfast");
            await AddReadyDishes(db,"Soups",1,"Soup");
            await AddReadyDishes(db,"CombinedDinners",1,"Dinner");
            var breakfastType=await db.MealTypes.SingleAsync(x=>x.Key=="Breakfast");
            var capped=await db.Dishes.Where(x=>x.Category!.Key=="Breakfasts").OrderBy(x=>x.Id).FirstAsync();
            var plan=new MenuPlan{Name="Boundary fixture",StartDate=new DateOnly(2038,1,1),EndDate=new DateOnly(2038,1,3),Status="Confirmed"};
            for(var day=1;day<=3;day++)plan.Entries.Add(new MenuEntry{Date=new DateOnly(2038,1,day),MealTypeId=breakfastType.Id,DishId=capped.Id,PortionGramsPerPerson=250,PlannedServings=2.5m,GroupId=Guid.NewGuid(),PreparationBatchId=Guid.NewGuid()});
            db.MenuPlans.Add(plan);await db.SaveChangesAsync();
            var preview=await new MenuGenerationService(db,new MenuRuleProvider(db)).Preview(new DateOnly(2037,12,31),new DateOnly(2038,1,2));
            Assert.DoesNotContain(preview.Entries.Where(x=>x.Meal==breakfastType.Name&&x.Date.Month==1),x=>x.DishId==capped.Id);
            Assert.Equal(3,preview.Entries.Count(x=>x.Date==new DateOnly(2037,12,31)));
        }
        finally { await tx.RollbackAsync(); await db.DisposeAsync(); }
    }
}
