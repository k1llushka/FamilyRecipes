using FamilyRecipes.Api.Data;
using FamilyRecipes.Api.Entities;
using FamilyRecipes.Api.Services;
using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;
using Xunit;

namespace FamilyRecipes.Api.Tests;

public sealed class TenantImportModelTests
{
    [Fact]
    public void IngredientPriceHistory_UsesCanonicalSourceBatchIdAndNoShadowBatchId()
    {
        var options = new DbContextOptionsBuilder<FamilyRecipesContext>()
            .UseSqlServer("Server=localhost;Database=ModelOnly;Trusted_Connection=True;TrustServerCertificate=True")
            .Options;
        using var db = new FamilyRecipesContext(options, new TenantContext(new HttpContextAccessor()));
        var history = db.Model.FindEntityType(typeof(IngredientPriceHistory))!;

        Assert.Null(history.FindProperty("BatchId"));
        Assert.NotNull(history.FindProperty(nameof(IngredientPriceHistory.SourceBatchId)));
        Assert.Contains(history.GetForeignKeys(), fk => fk.Properties.Select(p => p.Name).SequenceEqual(new[] { nameof(IngredientPriceHistory.SourceBatchId), "HouseholdId" })
            && fk.PrincipalEntityType.ClrType == typeof(SourceImportBatch));
        Assert.Contains(history.GetForeignKeys(), fk => fk.Properties.Select(p => p.Name).SequenceEqual(new[] { nameof(IngredientPriceHistory.IngredientId), "HouseholdId" })
            && fk.PrincipalEntityType.ClrType == typeof(CatalogIngredient));
    }

    [Fact]
    public void ImportEntities_AreTenantFilteredAndBatchKeyIsComposite()
    {
        var options = new DbContextOptionsBuilder<FamilyRecipesContext>()
            .UseSqlServer("Server=localhost;Database=ModelOnly;Trusted_Connection=True;TrustServerCertificate=True")
            .Options;
        using var db = new FamilyRecipesContext(options, new TenantContext(new HttpContextAccessor()));
        var batch = db.Model.FindEntityType(typeof(SourceImportBatch))!;
        Assert.Contains(batch.GetKeys(), k => k.Properties.Select(p => p.Name).SequenceEqual(new[] { "Id", "HouseholdId" }) && !k.IsPrimaryKey());
        Assert.NotEmpty(batch.GetDeclaredQueryFilters());
        Assert.NotEmpty(db.Model.FindEntityType(typeof(ImportedMenuSchedule))!.GetDeclaredQueryFilters());
        Assert.NotEmpty(db.Model.FindEntityType(typeof(ImportedShoppingReference))!.GetDeclaredQueryFilters());
        Assert.NotEmpty(db.Model.FindEntityType(typeof(ImportedWeeklyShoppingItem))!.GetDeclaredQueryFilters());
        Assert.NotEmpty(db.Model.FindEntityType(typeof(DishSourceComposition))!.GetDeclaredQueryFilters());
        Assert.NotEmpty(db.Model.FindEntityType(typeof(IngredientPriceHistory))!.GetDeclaredQueryFilters());
    }

    [Fact]
    public void EfCore_RejectsChangingAnExistingBatchHousehold()
    {
        var options = new DbContextOptionsBuilder<FamilyRecipesContext>()
            .UseSqlServer("Server=localhost;Database=ModelOnly;Trusted_Connection=True;TrustServerCertificate=True")
            .Options;
        using var db = new FamilyRecipesContext(options, new TenantContext(new HttpContextAccessor()));
        var batch = new SourceImportBatch { Id = 1, HouseholdId = 20, SourceFile = "fixture.xlsx" };
        db.Attach(batch);
        Assert.Throws<InvalidOperationException>(() => db.Entry(batch).Property(x => x.HouseholdId).CurrentValue = 21);
    }

    [Fact]
    public void TenantChildRelationships_UseCompositeHouseholdForeignKeys()
    {
        var options = new DbContextOptionsBuilder<FamilyRecipesContext>()
            .UseSqlServer("Server=localhost;Database=ModelOnly;Trusted_Connection=True;TrustServerCertificate=True")
            .Options;
        using var db = new FamilyRecipesContext(options, new TenantContext(new HttpContextAccessor()));
        HasComposite<FamilyRecipes.Api.Entities.DishIngredient>(typeof(Dish), "DishId", "HouseholdId");
        HasComposite<FamilyRecipes.Api.Entities.DishIngredient>(typeof(CatalogIngredient), "IngredientId", "HouseholdId");
        HasComposite<FamilyRecipes.Api.Entities.MenuEntry>(typeof(MenuPlan), "MenuPlanId", "HouseholdId");
        HasComposite<FamilyRecipes.Api.Entities.MenuEntry>(typeof(Dish), "DishId", "HouseholdId");
        HasComposite<FamilyRecipes.Api.Entities.ShoppingItem>(typeof(ShoppingList), "ShoppingListId", "HouseholdId");
        HasComposite<FamilyRecipes.Api.Entities.DishStep>(typeof(Dish), "DishId", "HouseholdId");
        HasComposite<FamilyRecipes.Api.Entities.FamilyMemberPortion>(typeof(FamilyMember), "FamilyMemberId", "HouseholdId");
        HasComposite<FamilyRecipes.Api.Entities.FamilyMemberDishPortion>(typeof(FamilyMember), "FamilyMemberId", "HouseholdId");
        HasComposite<FamilyRecipes.Api.Entities.FamilyMemberDishPortion>(typeof(Dish), "DishId", "HouseholdId");
        HasComposite<FamilyRecipes.Api.Entities.MenuEntryMemberPortion>(typeof(MenuEntry), "MenuEntryId", "HouseholdId");
        HasComposite<FamilyRecipes.Api.Entities.MenuEntryMemberPortion>(typeof(FamilyMember), "FamilyMemberId", "HouseholdId");
        HasComposite<FamilyRecipes.Api.Entities.PantryItem>(typeof(CatalogIngredient), "IngredientId", "HouseholdId");
        HasComposite<FamilyRecipes.Api.Entities.PlanningShoppingListItem>(typeof(PlanningShoppingList), "ShoppingListId", "HouseholdId");
        HasComposite<FamilyRecipes.Api.Entities.PlanningShoppingListItem>(typeof(CatalogIngredient), "IngredientId", "HouseholdId");
        HasComposite<RecipeIngredient>(typeof(Recipe), "RecipeId", "HouseholdId");
        HasComposite<RecipeStep>(typeof(Recipe), "RecipeId", "HouseholdId");
        HasComposite<PlanningShoppingList>(typeof(MenuPlan), "MenuPlanId", "HouseholdId");

        void HasComposite<TEntity>(Type parent, params string[] propertyNames) where TEntity : class
        {
            var child = db.Model.FindEntityType(typeof(TEntity))!;
            Assert.Contains(child.GetForeignKeys(), fk => fk.PrincipalEntityType.ClrType == parent
                && fk.Properties.Select(p => p.Name).SequenceEqual(propertyNames));
        }
    }

    [Fact]
    public void HouseholdSettings_UseTenantScopedKeysAndFilters()
    {
        var options = new DbContextOptionsBuilder<FamilyRecipesContext>()
            .UseSqlServer("Server=localhost;Database=ModelOnly;Trusted_Connection=True;TrustServerCertificate=True")
            .Options;
        using var db = new FamilyRecipesContext(options, new TenantContext(new HttpContextAccessor()));
        var setting = db.Model.FindEntityType(typeof(AppSetting))!;
        Assert.Contains(setting.GetKeys(), key => key.IsPrimaryKey()
            && key.Properties.Select(x => x.Name).SequenceEqual(new[] { "HouseholdId", "Key" }));
        Assert.NotEmpty(setting.GetDeclaredQueryFilters());

        var rule = db.Model.FindEntityType(typeof(HouseholdMenuGenerationRule))!;
        Assert.NotEmpty(rule.GetDeclaredQueryFilters());
        Assert.Contains(rule.GetIndexes(), index => index.IsUnique
            && index.Properties.Select(x => x.Name).SequenceEqual(new[] { "HouseholdId", "MealTypeId" }));
        Assert.Contains(rule.GetForeignKeys(), fk => fk.PrincipalEntityType.ClrType == typeof(Household)
            && fk.Properties.Select(x => x.Name).SequenceEqual(new[] { "HouseholdId" }));
    }

    [Fact]
    public void PostgreSQL_ModelBuildsAndConfiguresComputedColumnsAndTenantFiltersCorrectly()
    {
        var options = new DbContextOptionsBuilder<FamilyRecipesContext>()
            .UseNpgsql("Host=localhost;Database=ModelOnly;Username=postgres;Password=postgres")
            .Options;
        using var db = new FamilyRecipesContext(options, new TenantContext(new HttpContextAccessor()));
        var itemEntity = db.Model.FindEntityType(typeof(PlanningShoppingListItem))!;
        var purchaseQty = itemEntity.FindProperty(nameof(PlanningShoppingListItem.PurchaseQuantity))!;

        Assert.NotNull(purchaseQty);
        var computedSql = purchaseQty.GetComputedColumnSql();
        Assert.NotNull(computedSql);
        Assert.Contains("CAST(0 AS decimal(12,3))", computedSql);
        Assert.Contains("\"RequiredQuantity\"", computedSql);

        var dishEntity = db.Model.FindEntityType(typeof(Dish))!;
        Assert.NotNull(dishEntity);
        Assert.NotEmpty(dishEntity.GetDeclaredQueryFilters());
    }

    [Fact]
    public void Recipe_And_HouseholdInvite_Relationships_AreConfiguredCorrectly()
    {
        var options = new DbContextOptionsBuilder<FamilyRecipesContext>()
            .UseSqlServer("Server=localhost;Database=ModelOnly;Trusted_Connection=True;TrustServerCertificate=True")
            .Options;
        using var db = new FamilyRecipesContext(options, new TenantContext(new HttpContextAccessor()));

        var recipeEntity = db.Model.FindEntityType(typeof(Recipe))!;
        var recipeFk = recipeEntity.GetForeignKeys().Single(fk => fk.PrincipalEntityType.ClrType == typeof(Household));
        Assert.Equal(DeleteBehavior.Restrict, recipeFk.DeleteBehavior);
        Assert.Equal("HouseholdId", recipeFk.Properties.Single().Name);

        var inviteEntity = db.Model.FindEntityType(typeof(HouseholdInvite))!;
        var inviteFk = inviteEntity.GetForeignKeys().Single(fk => fk.PrincipalEntityType.ClrType == typeof(AppUser));
        Assert.Equal(DeleteBehavior.Restrict, inviteFk.DeleteBehavior);
        Assert.Equal("CreatedByUserId", inviteFk.Properties.Single().Name);

        var totalFks = db.Model.GetEntityTypes().Sum(e => e.GetForeignKeys().Count());
        Assert.Equal(51, totalFks);
    }
}
