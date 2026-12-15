using FamilyRecipes.Api.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using FamilyRecipes.Api.Services;

namespace FamilyRecipes.Api.Data;

public sealed class FamilyRecipesModelCacheKeyFactory : IModelCacheKeyFactory
{
    public object Create(DbContext context, bool designTime)
    {
        if (context is FamilyRecipesContext familyRecipesContext)
        {
            return (context.GetType(), familyRecipesContext.Database.ProviderName, designTime);
        }
        return (context.GetType(), designTime);
    }
}

public sealed class FamilyRecipesContext(DbContextOptions<FamilyRecipesContext> options, TenantContext? tenant = null) : DbContext(options)
{
    public int? CurrentHouseholdId => tenant?.HouseholdId;
    public bool HasTenantRequest => tenant?.IsRequest ?? false;
    protected override void OnConfiguring(DbContextOptionsBuilder optionsBuilder)
    {
        optionsBuilder.ReplaceService<IModelCacheKeyFactory, FamilyRecipesModelCacheKeyFactory>();
        base.OnConfiguring(optionsBuilder);
    }
    public DbSet<AppUser> Users => Set<AppUser>(); public DbSet<Household> Households => Set<Household>(); public DbSet<HouseholdMembership> HouseholdMemberships => Set<HouseholdMembership>(); public DbSet<RefreshSession> RefreshSessions => Set<RefreshSession>(); public DbSet<HouseholdInvite> HouseholdInvites => Set<HouseholdInvite>();
    public DbSet<Category> Categories => Set<Category>(); public DbSet<Recipe> Recipes => Set<Recipe>(); public DbSet<Ingredient> Ingredients => Set<Ingredient>(); public DbSet<RecipeIngredient> RecipeIngredients => Set<RecipeIngredient>(); public DbSet<RecipeStep> RecipeSteps => Set<RecipeStep>(); public DbSet<ShoppingList> ShoppingLists => Set<ShoppingList>(); public DbSet<ShoppingItem> ShoppingItems => Set<ShoppingItem>(); public DbSet<AppSetting> AppSettings => Set<AppSetting>();
    public DbSet<FamilyMember> FamilyMembers => Set<FamilyMember>(); public DbSet<MealType> MealTypes => Set<MealType>(); public DbSet<DishCategory> DishCategories => Set<DishCategory>(); public DbSet<Dish> Dishes => Set<Dish>(); public DbSet<DishStep> DishSteps => Set<DishStep>(); public DbSet<CatalogIngredient> IngredientCatalog => Set<CatalogIngredient>(); public DbSet<IngredientCategory> IngredientCategories => Set<IngredientCategory>(); public DbSet<DishIngredient> DishIngredients => Set<DishIngredient>(); public DbSet<FamilyMemberPortion> FamilyMemberPortions => Set<FamilyMemberPortion>(); public DbSet<FamilyMemberDishPortion> FamilyMemberDishPortions => Set<FamilyMemberDishPortion>(); public DbSet<MenuPlan> MenuPlans => Set<MenuPlan>(); public DbSet<MenuEntry> MenuEntries => Set<MenuEntry>(); public DbSet<MenuEntryMemberPortion> MenuEntryMemberPortions => Set<MenuEntryMemberPortion>(); public DbSet<MenuGenerationRule> MenuGenerationRules => Set<MenuGenerationRule>(); public DbSet<HouseholdMenuGenerationRule> HouseholdMenuGenerationRules => Set<HouseholdMenuGenerationRule>(); public DbSet<PantryItem> PantryItems => Set<PantryItem>(); public DbSet<PlanningShoppingList> PlanningShoppingLists => Set<PlanningShoppingList>(); public DbSet<PlanningShoppingListItem> PlanningShoppingListItems => Set<PlanningShoppingListItem>(); public DbSet<BudgetSetting> BudgetSettings => Set<BudgetSetting>(); public DbSet<NutritionSetting> NutritionSettings => Set<NutritionSetting>(); public DbSet<SourceImportBatch> SourceImportBatches => Set<SourceImportBatch>(); public DbSet<ImportedMenuSchedule> ImportedMenuSchedule => Set<ImportedMenuSchedule>(); public DbSet<ImportedShoppingReference> ImportedShoppingReferences => Set<ImportedShoppingReference>(); public DbSet<ImportedWeeklyShoppingItem> ImportedWeeklyShoppingItems => Set<ImportedWeeklyShoppingItem>(); public DbSet<DishSourceComposition> DishSourceCompositions => Set<DishSourceComposition>(); public DbSet<IngredientPriceHistory> IngredientPriceHistory => Set<IngredientPriceHistory>();
    public override int SaveChanges()
    {
        StampTenantRows();
        return base.SaveChanges();
    }
    public override Task<int> SaveChangesAsync(CancellationToken cancellationToken = default)
    {
        StampTenantRows();
        return base.SaveChangesAsync(cancellationToken);
    }
    private void StampTenantRows()
    {
        if (tenant?.HouseholdId is int householdId)
        {
            foreach (var entry in ChangeTracker.Entries().Where(x => x.State == EntityState.Added && x.Metadata.FindProperty("HouseholdId") is not null)
                         .OrderBy(x => x.Metadata.ClrType == typeof(FamilyMember) || x.Metadata.ClrType == typeof(Dish) || x.Metadata.ClrType == typeof(CatalogIngredient) || x.Metadata.ClrType == typeof(MenuPlan) || x.Metadata.ClrType == typeof(PlanningShoppingList) || x.Metadata.ClrType == typeof(Recipe) || x.Metadata.ClrType == typeof(ShoppingList) || x.Metadata.ClrType == typeof(SourceImportBatch) ? 0 : 1))
            {
                var prop = entry.Property("HouseholdId");
                if (prop.CurrentValue is null || (int)prop.CurrentValue == 0)
                {
                    prop.CurrentValue = householdId;
                }
            }
        }
        ChangeTracker.DetectChanges();
        foreach (var entry in ChangeTracker.Entries().Where(x => x.State == EntityState.Modified && x.Metadata.FindProperty("HouseholdId") is not null))
        {
            var household = entry.Property("HouseholdId");
            if (!Equals(household.OriginalValue, household.CurrentValue))
                throw new InvalidOperationException("Tenant ownership cannot be changed after a row is created.");
        }
    }
    protected override void OnModelCreating(ModelBuilder b)
    {
        var tenantEntities = new[] { typeof(FamilyMember), typeof(Dish), typeof(CatalogIngredient), typeof(MenuPlan), typeof(PantryItem), typeof(PlanningShoppingList), typeof(BudgetSetting), typeof(NutritionSetting), typeof(Recipe), typeof(ShoppingList), typeof(AppSetting), typeof(HouseholdMenuGenerationRule), typeof(SourceImportBatch), typeof(ImportedMenuSchedule), typeof(ImportedShoppingReference), typeof(ImportedWeeklyShoppingItem), typeof(DishSourceComposition), typeof(IngredientPriceHistory), typeof(DishIngredient), typeof(DishStep), typeof(FamilyMemberPortion), typeof(FamilyMemberDishPortion), typeof(MenuEntry), typeof(MenuEntryMemberPortion), typeof(PlanningShoppingListItem), typeof(ShoppingItem), typeof(RecipeIngredient), typeof(RecipeStep) };
        foreach (var type in tenantEntities)
        {
            if (b.Entity(type).Metadata.FindProperty("HouseholdId") is null) b.Entity(type).Property<int>("HouseholdId");
            b.Entity(type).HasIndex("HouseholdId");
            b.Entity(type).HasQueryFilter(BuildTenantFilter(type));
        }
        b.Entity<AppUser>().ToTable("AppUsers"); b.Entity<AppUser>().HasIndex(x=>x.Email).IsUnique();
        b.Entity<Household>().ToTable("Households"); b.Entity<Household>().HasOne(x=>x.Owner).WithMany().HasForeignKey(x=>x.OwnerUserId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<HouseholdMembership>().ToTable("HouseholdMemberships"); b.Entity<HouseholdMembership>().HasKey(x=>new{x.HouseholdId,x.UserId}); b.Entity<HouseholdMembership>().HasOne(x=>x.Household).WithMany(x=>x.Members).HasForeignKey(x=>x.HouseholdId).OnDelete(DeleteBehavior.Cascade); b.Entity<HouseholdMembership>().HasOne(x=>x.User).WithMany(x=>x.Memberships).HasForeignKey(x=>x.UserId).OnDelete(DeleteBehavior.Cascade);
        b.Entity<RefreshSession>().ToTable("RefreshSessions"); b.Entity<RefreshSession>().HasIndex(x=>x.TokenHash).IsUnique(); b.Entity<RefreshSession>().HasOne(x=>x.User).WithMany().HasForeignKey(x=>x.UserId).OnDelete(DeleteBehavior.Cascade);
        b.Entity<HouseholdInvite>().ToTable("HouseholdInvites"); b.Entity<HouseholdInvite>().HasIndex(x=>x.TokenHash).IsUnique(); b.Entity<HouseholdInvite>().HasOne(x=>x.Household).WithMany().HasForeignKey(x=>x.HouseholdId).OnDelete(DeleteBehavior.Cascade); b.Entity<HouseholdInvite>().HasOne<AppUser>().WithMany().HasForeignKey(x => x.CreatedByUserId).OnDelete(DeleteBehavior.Restrict);
        // This SQL Server database predates the current API. Keep its column names and rows intact.
        b.Entity<Category>().Property(x => x.Id).HasColumnName("CategoryID");
        b.Entity<Ingredient>().Property(x => x.Id).HasColumnName("IngredientID");
        b.Entity<RecipeStep>().Property(x => x.Id).HasColumnName("StepID");
        b.Entity<RecipeStep>().Property(x => x.Order).HasColumnName("StepNumber");
        b.Entity<RecipeStep>().Property(x => x.Instruction).HasColumnName("StepText");
        b.Entity<ShoppingList>().Property(x => x.Id).HasColumnName("ListID");
        b.Entity<ShoppingList>().Property(x => x.Name).HasColumnName("Title");
        b.Entity<ShoppingItem>().Property(x => x.Id).HasColumnName("ItemID");
        b.Entity<ShoppingItem>().Property(x => x.ShoppingListId).HasColumnName("ListID");
        b.Entity<ShoppingItem>().Property(x => x.ProductName).HasColumnName("Name");
        b.Entity<ShoppingItem>().Property(x => x.IsBought).HasColumnName("IsChecked");
        b.Entity<Category>().HasIndex(x => x.Name).IsUnique(); b.Entity<Ingredient>().HasIndex(x => x.Name).IsUnique();
        b.Entity<RecipeIngredient>().HasKey(x => new { x.RecipeId, x.IngredientId });
        b.Entity<RecipeIngredient>().Property(x => x.Quantity).HasPrecision(10, 3);
        b.Entity<ShoppingItem>().Property(x => x.Quantity).HasPrecision(10, 3);
        b.Entity<RecipeIngredient>().HasOne(x => x.Recipe).WithMany(x => x.Ingredients).HasForeignKey(x => new { x.RecipeId, x.HouseholdId }).HasPrincipalKey("Id", "HouseholdId").OnDelete(DeleteBehavior.Cascade);
        b.Entity<RecipeIngredient>().HasOne(x => x.Ingredient).WithMany(x => x.RecipeIngredients).HasForeignKey(x => x.IngredientId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<RecipeStep>().HasIndex(x => new { x.RecipeId, x.Order }).IsUnique();
        b.Entity<RecipeStep>().HasOne(x => x.Recipe).WithMany(x => x.Steps).HasForeignKey(x => new { x.RecipeId, x.HouseholdId }).HasPrincipalKey("Id", "HouseholdId").OnDelete(DeleteBehavior.Cascade);
        b.Entity<Recipe>().HasAlternateKey("Id", "HouseholdId");
        b.Entity<Recipe>().HasOne<Household>().WithMany().HasForeignKey("HouseholdId").OnDelete(DeleteBehavior.Restrict);
        b.Entity<Recipe>().HasOne(x => x.Category).WithMany(x => x.Recipes).HasForeignKey(x => x.CategoryId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<ShoppingList>().HasAlternateKey("Id", "HouseholdId"); b.Entity<ShoppingList>().HasOne<Household>().WithMany().HasForeignKey("HouseholdId").OnDelete(DeleteBehavior.Restrict);
        b.Entity<ShoppingItem>().HasOne(x => x.ShoppingList).WithMany(x => x.Items).HasForeignKey(x => new { x.ShoppingListId, x.HouseholdId }).HasPrincipalKey("Id", "HouseholdId").OnDelete(DeleteBehavior.Cascade);
        b.Entity<Recipe>().HasIndex(x => x.Name); b.Entity<Recipe>().HasIndex(x => x.CreatedAt);
        b.Entity<AppSetting>().ToTable("AppSettings"); b.Entity<AppSetting>().HasKey(x=>new{x.HouseholdId,x.Key}); b.Entity<AppSetting>().Property(x=>x.Key).HasMaxLength(80); b.Entity<AppSetting>().Property(x=>x.Value).HasMaxLength(1000); b.Entity<AppSetting>().HasOne<Household>().WithMany().HasForeignKey(x=>x.HouseholdId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<MealType>().ToTable("MealTypes"); b.Entity<MealType>().HasIndex(x=>x.Key).IsUnique();
        b.Entity<FamilyMember>().ToTable("FamilyMembers"); b.Entity<FamilyMember>().HasAlternateKey("Id", "HouseholdId"); b.Entity<FamilyMember>().HasOne<Household>().WithMany().HasForeignKey("HouseholdId").OnDelete(DeleteBehavior.Restrict);
        b.Entity<DishCategory>().ToTable("DishCategories"); b.Entity<DishCategory>().HasIndex(x=>x.Key).IsUnique();
        var isSqlServer = Database.IsSqlServer();
        if (isSqlServer)
        {
            b.Entity<Dish>().ToTable("Dishes", table => table.UseSqlOutputClause(false));
            b.Entity<DishStep>().ToTable("DishSteps", table => table.UseSqlOutputClause(false));
            b.Entity<DishIngredient>().ToTable("DishIngredients", table => table.UseSqlOutputClause(false));
            b.Entity<PlanningShoppingList>().ToTable("PlanningShoppingLists", table => table.UseSqlOutputClause(false));
        }
        else
        {
            b.Entity<Dish>().ToTable("Dishes");
            b.Entity<DishStep>().ToTable("DishSteps");
            b.Entity<DishIngredient>().ToTable("DishIngredients");
            b.Entity<PlanningShoppingList>().ToTable("PlanningShoppingLists");
        }
        b.Entity<Dish>().HasAlternateKey("Id","HouseholdId"); b.Entity<Dish>().HasOne<Household>().WithMany().HasForeignKey("HouseholdId").OnDelete(DeleteBehavior.Restrict); b.Entity<Dish>().Property(x=>x.DefaultPortionGrams).HasPrecision(12,3); b.Entity<Dish>().Property(x=>x.CookingLossPercent).HasPrecision(6,3); b.Entity<Dish>().Property(x=>x.CaloriesPer100Grams).HasPrecision(9,3); b.Entity<Dish>().Property(x=>x.ProteinPer100Grams).HasPrecision(9,3); b.Entity<Dish>().Property(x=>x.FatPer100Grams).HasPrecision(9,3); b.Entity<Dish>().Property(x=>x.CarbohydratesPer100Grams).HasPrecision(9,3); b.Entity<Dish>().HasOne(x=>x.Category).WithMany().HasForeignKey(x=>x.CategoryId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<DishStep>().HasIndex(x=>new{x.DishId,x.StepNumber}).IsUnique(); b.Entity<DishStep>().HasOne(x=>x.Dish).WithMany(x=>x.Steps).HasForeignKey(x=>new{x.DishId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Cascade);
        b.Entity<IngredientCategory>().ToTable("IngredientCategories");         b.Entity<CatalogIngredient>().ToTable("IngredientCatalog");
        b.Entity<CatalogIngredient>().HasIndex("Name","HouseholdId").IsUnique().HasDatabaseName("UQ_IngredientCatalog_Name_Household"); b.Entity<CatalogIngredient>().HasAlternateKey("Id","HouseholdId"); b.Entity<CatalogIngredient>().HasOne<Household>().WithMany().HasForeignKey("HouseholdId").OnDelete(DeleteBehavior.Restrict); b.Entity<CatalogIngredient>().Property(x=>x.AveragePrice).HasPrecision(12,4); b.Entity<CatalogIngredient>().HasOne(x=>x.Category).WithMany(x=>x.Ingredients).HasForeignKey(x=>x.CategoryId).OnDelete(DeleteBehavior.SetNull);
        b.Entity<DishIngredient>().Property(x=>x.Quantity).HasPrecision(12,3); b.Entity<DishIngredient>().HasOne(x=>x.Dish).WithMany(x=>x.Ingredients).HasForeignKey(x=>new{x.DishId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Cascade); b.Entity<DishIngredient>().HasOne(x=>x.Ingredient).WithMany().HasForeignKey(x=>new{x.IngredientId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Restrict);
        b.Entity<FamilyMemberPortion>().ToTable("FamilyMemberPortions"); b.Entity<FamilyMemberPortion>().HasKey(x=>new{x.FamilyMemberId,x.MealTypeId}); b.Entity<FamilyMemberPortion>().Property(x=>x.PortionGrams).HasPrecision(10,3); b.Entity<FamilyMemberPortion>().HasOne(x=>x.FamilyMember).WithMany(x=>x.Portions).HasForeignKey(x=>new{x.FamilyMemberId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Cascade); b.Entity<FamilyMemberPortion>().HasOne(x=>x.MealType).WithMany().HasForeignKey(x=>x.MealTypeId).OnDelete(DeleteBehavior.Cascade);
        b.Entity<FamilyMemberDishPortion>().ToTable("FamilyMemberDishPortions"); b.Entity<FamilyMemberDishPortion>().HasKey(x=>new{x.FamilyMemberId,x.DishId}); b.Entity<FamilyMemberDishPortion>().Property(x=>x.PortionGrams).HasPrecision(10,3); b.Entity<FamilyMemberDishPortion>().HasOne(x=>x.FamilyMember).WithMany().HasForeignKey(x=>new{x.FamilyMemberId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Restrict); b.Entity<FamilyMemberDishPortion>().HasOne(x=>x.Dish).WithMany().HasForeignKey(x=>new{x.DishId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Restrict);
        b.Entity<MenuPlan>().ToTable("MenuPlans"); b.Entity<MenuPlan>().HasAlternateKey("Id","HouseholdId"); b.Entity<MenuPlan>().HasOne<Household>().WithMany().HasForeignKey("HouseholdId").OnDelete(DeleteBehavior.Restrict);
        b.Entity<MenuEntry>().ToTable("MenuEntries"); b.Entity<MenuEntry>().HasAlternateKey("Id","HouseholdId"); b.Entity<MenuEntry>().Property(x=>x.PortionGramsPerPerson).HasPrecision(10,3); b.Entity<MenuEntry>().Property(x=>x.PlannedServings).HasPrecision(10,3); b.Entity<MenuEntry>().HasOne(x=>x.MenuPlan).WithMany(x=>x.Entries).HasForeignKey(x=>new{x.MenuPlanId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Cascade); b.Entity<MenuEntry>().HasOne(x=>x.Dish).WithMany().HasForeignKey(x=>new{x.DishId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Restrict); b.Entity<MenuEntry>().HasOne(x=>x.MealType).WithMany().HasForeignKey(x=>x.MealTypeId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<MenuEntryMemberPortion>().ToTable("MenuEntryMemberPortions"); b.Entity<MenuEntryMemberPortion>().HasKey(x=>new{x.MenuEntryId,x.FamilyMemberId}); b.Entity<MenuEntryMemberPortion>().Property(x=>x.PortionGrams).HasPrecision(10,3); b.Entity<MenuEntryMemberPortion>().HasOne(x=>x.MenuEntry).WithMany(x=>x.MemberPortions).HasForeignKey(x=>new{x.MenuEntryId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Cascade); b.Entity<MenuEntryMemberPortion>().HasOne(x=>x.FamilyMember).WithMany().HasForeignKey(x=>new{x.FamilyMemberId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Restrict);
        b.Entity<MenuGenerationRule>().ToTable("MenuGenerationRules"); b.Entity<MenuGenerationRule>().HasOne(x=>x.MealType).WithMany().HasForeignKey(x=>x.MealTypeId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<HouseholdMenuGenerationRule>().ToTable("HouseholdMenuGenerationRules"); b.Entity<HouseholdMenuGenerationRule>().HasIndex(x=>new{x.HouseholdId,x.MealTypeId}).IsUnique(); b.Entity<HouseholdMenuGenerationRule>().HasOne<Household>().WithMany().HasForeignKey(x=>x.HouseholdId).OnDelete(DeleteBehavior.Restrict); b.Entity<HouseholdMenuGenerationRule>().HasOne(x=>x.MealType).WithMany().HasForeignKey(x=>x.MealTypeId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<PantryItem>().ToTable("PantryItems"); b.Entity<PantryItem>().Property(x=>x.Quantity).HasPrecision(12,3); b.Entity<PantryItem>().HasOne<Household>().WithMany().HasForeignKey("HouseholdId").OnDelete(DeleteBehavior.Restrict); b.Entity<PantryItem>().HasOne(x=>x.Ingredient).WithMany().HasForeignKey("IngredientId","HouseholdId").HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Restrict);
        b.Entity<PlanningShoppingList>().HasAlternateKey("Id","HouseholdId"); b.Entity<PlanningShoppingList>().HasOne<Household>().WithMany().HasForeignKey("HouseholdId").OnDelete(DeleteBehavior.Restrict); b.Entity<PlanningShoppingList>().HasOne<MenuPlan>().WithMany().HasForeignKey("MenuPlanId","HouseholdId").HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Restrict); b.Entity<PlanningShoppingList>().Property(x=>x.TotalEstimatedCost).HasPrecision(14,2); b.Entity<PlanningShoppingList>().Property(x=>x.TotalActualCost).HasPrecision(14,2);
        b.Entity<PlanningShoppingListItem>().ToTable("PlanningShoppingListItems"); b.Entity<PlanningShoppingListItem>().Property(x=>x.RequiredQuantity).HasPrecision(12,3); b.Entity<PlanningShoppingListItem>().Property(x=>x.AvailableQuantity).HasPrecision(12,3);
        if (isSqlServer)
        {
            b.Entity<PlanningShoppingListItem>().Property(x=>x.PurchaseQuantity).HasPrecision(12,3).HasComputedColumnSql("CASE WHEN [RequiredQuantity]>[AvailableQuantity] THEN [RequiredQuantity]-[AvailableQuantity] ELSE CONVERT(decimal(12,3),0) END",stored:true);
        }
        else
        {
            b.Entity<PlanningShoppingListItem>().Property(x=>x.PurchaseQuantity).HasPrecision(12,3).HasComputedColumnSql("CASE WHEN \"RequiredQuantity\" > \"AvailableQuantity\" THEN \"RequiredQuantity\" - \"AvailableQuantity\" ELSE CAST(0 AS decimal(12,3)) END",stored:true);
        }
        b.Entity<PlanningShoppingListItem>().Property(x=>x.EstimatedPrice).HasPrecision(12,4); b.Entity<PlanningShoppingListItem>().Property(x=>x.ActualPrice).HasPrecision(12,4); b.Entity<PlanningShoppingListItem>().HasOne(x=>x.Ingredient).WithMany().HasForeignKey(x=>new{x.IngredientId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Restrict); b.Entity<PlanningShoppingListItem>().HasOne(x=>x.ShoppingList).WithMany(x=>x.Items).HasForeignKey(x=>new{x.ShoppingListId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Cascade);
        b.Entity<BudgetSetting>().ToTable("BudgetSettings"); b.Entity<BudgetSetting>().HasIndex("HouseholdId").IsUnique(); b.Entity<BudgetSetting>().HasOne<Household>().WithMany().HasForeignKey("HouseholdId").OnDelete(DeleteBehavior.Restrict); b.Entity<BudgetSetting>().Property(x=>x.MonthlyBudget).HasPrecision(14,2); b.Entity<BudgetSetting>().Property(x=>x.WeeklyBudget).HasPrecision(14,2);
        b.Entity<SourceImportBatch>().ToTable("SourceImportBatches"); b.Entity<SourceImportBatch>().HasAlternateKey("Id","HouseholdId"); b.Entity<SourceImportBatch>().HasIndex(x=>new{x.HouseholdId,x.SourceFile,x.SourceHash}).IsUnique(); b.Entity<SourceImportBatch>().HasOne<Household>().WithMany().HasForeignKey(x=>x.HouseholdId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<ImportedMenuSchedule>().ToTable("ImportedMenuSchedule"); b.Entity<ImportedMenuSchedule>().HasOne(x=>x.Batch).WithMany().HasForeignKey(x=>new{x.BatchId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Cascade);
        b.Entity<ImportedShoppingReference>().ToTable("ImportedShoppingReferences"); b.Entity<ImportedShoppingReference>().Property(x=>x.Quantity).HasPrecision(12,3); b.Entity<ImportedShoppingReference>().Property(x=>x.UnitPrice).HasPrecision(12,4); b.Entity<ImportedShoppingReference>().Property(x=>x.CalculatedLineTotal).HasPrecision(14,2); b.Entity<ImportedShoppingReference>().HasOne(x=>x.Batch).WithMany().HasForeignKey(x=>new{x.BatchId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Cascade);
        b.Entity<ImportedWeeklyShoppingItem>().ToTable("ImportedWeeklyShoppingItems"); b.Entity<ImportedWeeklyShoppingItem>().HasOne(x=>x.Batch).WithMany().HasForeignKey(x=>new{x.BatchId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Cascade);
        b.Entity<DishSourceComposition>().ToTable("DishSourceCompositions"); b.Entity<DishSourceComposition>().HasOne(x=>x.Batch).WithMany().HasForeignKey(x=>new{x.BatchId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Restrict); b.Entity<DishSourceComposition>().HasOne(x=>x.Dish).WithMany().HasForeignKey(x=>new{x.DishId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Restrict);
        b.Entity<IngredientPriceHistory>().ToTable("IngredientPriceHistory"); b.Entity<IngredientPriceHistory>().HasOne(x=>x.Batch).WithMany().HasForeignKey(x=>new{x.SourceBatchId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Restrict); b.Entity<IngredientPriceHistory>().HasOne(x=>x.Ingredient).WithMany().HasForeignKey(x=>new{x.IngredientId,x.HouseholdId}).HasPrincipalKey("Id","HouseholdId").OnDelete(DeleteBehavior.Cascade); b.Entity<IngredientPriceHistory>().Property(x=>x.Price).HasPrecision(12,4);
        b.Entity<NutritionSetting>().ToTable("NutritionSettings"); b.Entity<NutritionSetting>().HasIndex("HouseholdId").IsUnique(); b.Entity<NutritionSetting>().HasOne<Household>().WithMany().HasForeignKey("HouseholdId").OnDelete(DeleteBehavior.Restrict); b.Entity<NutritionSetting>().Property(x=>x.DailyCalorieTarget).HasPrecision(10,2); b.Entity<NutritionSetting>().Property(x=>x.ProteinTarget).HasPrecision(10,2); b.Entity<NutritionSetting>().Property(x=>x.FatTarget).HasPrecision(10,2); b.Entity<NutritionSetting>().Property(x=>x.CarbohydratesTarget).HasPrecision(10,2);
        b.Entity<Category>().HasData(new Category { Id=1, Name="Завтраки" }, new Category { Id=2, Name="Первые блюда" }, new Category { Id=3, Name="Вторые блюда" }, new Category { Id=4, Name="Салаты" }, new Category { Id=5, Name="Десерты" }, new Category { Id=6, Name="Выпечка" }, new Category { Id=7, Name="Напитки" }, new Category { Id=8, Name="Закуски" });
    }

    private System.Linq.Expressions.LambdaExpression BuildTenantFilter(Type type)
    {
        var p = System.Linq.Expressions.Expression.Parameter(type, "e");
        var nullable = type.GetProperty("HouseholdId")?.PropertyType == typeof(int?);
        var household = System.Linq.Expressions.Expression.Call(typeof(EF), nameof(EF.Property), new[] { nullable ? typeof(int?) : typeof(int) }, p, System.Linq.Expressions.Expression.Constant("HouseholdId"));
        var contextExpression = System.Linq.Expressions.Expression.Constant(this, typeof(FamilyRecipesContext));
        var current = System.Linq.Expressions.Expression.Property(contextExpression, nameof(CurrentHouseholdId));
        var request = System.Linq.Expressions.Expression.Property(contextExpression, nameof(HasTenantRequest));
        var scopedValue = nullable ? (System.Linq.Expressions.Expression)current : System.Linq.Expressions.Expression.Call(current, typeof(int?).GetMethod(nameof(Nullable<int>.GetValueOrDefault), Type.EmptyTypes)!);
        return System.Linq.Expressions.Expression.Lambda(System.Linq.Expressions.Expression.OrElse(System.Linq.Expressions.Expression.Not(request), System.Linq.Expressions.Expression.AndAlso(System.Linq.Expressions.Expression.Property(current, "HasValue"), System.Linq.Expressions.Expression.Equal(household, scopedValue))), p);
    }
}
