/* Synthetic A/B negative SQL tests for migration 008. Test database only. */
SET NOCOUNT ON; SET XACT_ABORT OFF;
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON; SET CONCAT_NULL_YIELDS_NULL ON; SET ARITHABORT ON; SET NUMERIC_ROUNDABORT OFF;
IF DB_NAME()<>N'FamilyRecipes_TenantTests_FK' THROW 58100,'008 tests only run on FamilyRecipes_TenantTests_FK.',1;
BEGIN TRANSACTION;
BEGIN TRY
    DECLARE @hhA int=(SELECT MIN(HouseholdId) FROM dbo.Dishes),@hhB int=(SELECT MIN(HouseholdId) FROM dbo.Dishes WHERE HouseholdId>(SELECT MIN(HouseholdId) FROM dbo.Dishes));
    IF @hhA IS NULL OR @hhB IS NULL THROW 58101,'Two synthetic test households with dishes are required.',1;
    DECLARE @dishA int=(SELECT TOP(1) Id FROM dbo.Dishes WHERE HouseholdId=@hhA ORDER BY Id),@dishB int=(SELECT TOP(1) Id FROM dbo.Dishes WHERE HouseholdId=@hhB ORDER BY Id);
    DECLARE @ingA int=(SELECT TOP(1) Id FROM dbo.IngredientCatalog WHERE HouseholdId=@hhA ORDER BY Id),@ingB int=(SELECT TOP(1) Id FROM dbo.IngredientCatalog WHERE HouseholdId=@hhB ORDER BY Id);
    DECLARE @meal int=(SELECT TOP(1) Id FROM dbo.MealTypes ORDER BY Id),@dishStep int=ABS(CHECKSUM(NEWID()))%100000+10000,@globalIng int,@globalIngB int,@memberA int,@memberB int,@planA int,@planB int,@entryA int,@listA int,@legacyListA int,@recipeA int,@recipeB int;
    INSERT dbo.DishIngredients(DishId,IngredientId,Quantity,Unit,HouseholdId) VALUES(@dishA,@ingA,10,N'g',@hhA);
    INSERT dbo.DishSteps(DishId,StepNumber,Instruction,HouseholdId) VALUES(@dishA,@dishStep,N'Synthetic tenant test',@hhA);
    INSERT dbo.FamilyMembers(Name,IsActive,CreatedAt,HouseholdId) VALUES(CONCAT(N'008 A ',NEWID()),1,SYSUTCDATETIME(),@hhA); SET @memberA=SCOPE_IDENTITY();
    INSERT dbo.FamilyMembers(Name,IsActive,CreatedAt,HouseholdId) VALUES(CONCAT(N'008 B ',NEWID()),1,SYSUTCDATETIME(),@hhB); SET @memberB=SCOPE_IDENTITY();
    INSERT dbo.FamilyMemberPortions(FamilyMemberId,MealTypeId,PortionGrams,HouseholdId) VALUES(@memberA,@meal,250,@hhA);
    INSERT dbo.FamilyMemberDishPortions(FamilyMemberId,DishId,PortionGrams,HouseholdId) VALUES(@memberA,@dishA,250,@hhA);
    INSERT dbo.MenuPlans(Name,StartDate,EndDate,CreatedAt,Status,HouseholdId) VALUES(CONCAT(N'008 plan A ',NEWID()),'2040-01-01','2040-01-01',SYSUTCDATETIME(),N'Draft',@hhA); SET @planA=SCOPE_IDENTITY();
    INSERT dbo.MenuPlans(Name,StartDate,EndDate,CreatedAt,Status,HouseholdId) VALUES(CONCAT(N'008 plan B ',NEWID()),'2040-01-01','2040-01-01',SYSUTCDATETIME(),N'Draft',@hhB); SET @planB=SCOPE_IDENTITY();
    INSERT dbo.MenuEntries(MenuPlanId,Date,MealTypeId,DishId,PortionGramsPerPerson,PlannedServings,GroupId,IsReheated,IsLocked,HouseholdId) VALUES(@planA,'2040-01-01',@meal,@dishA,250,1,NEWID(),0,0,@hhA); SET @entryA=SCOPE_IDENTITY();
    INSERT dbo.MenuEntryMemberPortions(MenuEntryId,FamilyMemberId,PortionGrams,HouseholdId) VALUES(@entryA,@memberA,250,@hhA);
    INSERT dbo.PlanningShoppingLists(Name,StartDate,EndDate,CreatedAt,Status,MenuPlanId,HouseholdId) VALUES(CONCAT(N'008 planning list ',NEWID()),'2040-01-01','2040-01-01',SYSUTCDATETIME(),N'Planned',@planA,@hhA); SET @listA=SCOPE_IDENTITY();
    INSERT dbo.PlanningShoppingListItems(ShoppingListId,IngredientId,RequiredQuantity,AvailableQuantity,Unit,IsAvailable,IsPurchased,HouseholdId) VALUES(@listA,@ingA,100,0,N'g',0,0,@hhA);
    INSERT dbo.ShoppingLists(Title,CreatedAt,HouseholdId) VALUES(CONCAT(N'008 legacy list ',NEWID()),SYSUTCDATETIME(),@hhA); SET @legacyListA=SCOPE_IDENTITY();
    INSERT dbo.ShoppingItems(ListID,Name,Quantity,Unit,IsChecked,HouseholdId) VALUES(@legacyListA,N'Synthetic product',1,N'шт.',0,@hhA);
    INSERT dbo.PantryItems(IngredientId,Quantity,Unit,UpdatedAt,HouseholdId) VALUES(@ingA,100,N'g',SYSUTCDATETIME(),@hhA);
    INSERT dbo.Recipes(Name,CreatedAt,CookMinutes,Servings,HouseholdId) VALUES(CONCAT(N'008 recipe A ',NEWID()),SYSUTCDATETIME(),10,2,@hhA); SET @recipeA=SCOPE_IDENTITY();
    INSERT dbo.Recipes(Name,CreatedAt,CookMinutes,Servings,HouseholdId) VALUES(CONCAT(N'008 recipe B ',NEWID()),SYSUTCDATETIME(),10,2,@hhB); SET @recipeB=SCOPE_IDENTITY();
    INSERT dbo.Ingredients(Name) VALUES(CONCAT(N'008 global ingredient ',NEWID())); SET @globalIng=SCOPE_IDENTITY();
    INSERT dbo.Ingredients(Name) VALUES(CONCAT(N'008 global ingredient B ',NEWID())); SET @globalIngB=SCOPE_IDENTITY();
    INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,HouseholdId) VALUES(@recipeA,@globalIng,20,N'g',@hhA);
    INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText,HouseholdId) VALUES(@recipeA,990,N'Synthetic owned recipe step',@hhA);

    /* SQL Server must reject every cross-household edge. */
    BEGIN TRY INSERT dbo.DishIngredients(DishId,IngredientId,Quantity,Unit,HouseholdId) VALUES(@dishA,@ingB,1,N'g',@hhA); THROW 58110,'DishIngredients cross-tenant accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
    BEGIN TRY INSERT dbo.DishSteps(DishId,StepNumber,Instruction,HouseholdId) VALUES(@dishB,901,N'cross',@hhA); THROW 58111,'DishSteps cross-tenant accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
    BEGIN TRY INSERT dbo.FamilyMemberPortions(FamilyMemberId,MealTypeId,PortionGrams,HouseholdId) VALUES(@memberB,@meal,100,@hhA); THROW 58112,'FamilyMemberPortions cross-tenant accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
    BEGIN TRY INSERT dbo.FamilyMemberDishPortions(FamilyMemberId,DishId,PortionGrams,HouseholdId) VALUES(@memberA,@dishB,100,@hhA); THROW 58113,'FamilyMemberDishPortions cross-tenant accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
    BEGIN TRY INSERT dbo.MenuEntries(MenuPlanId,Date,MealTypeId,DishId,PortionGramsPerPerson,PlannedServings,GroupId,IsReheated,IsLocked,HouseholdId) VALUES(@planA,'2040-01-02',@meal,@dishB,100,1,NEWID(),0,0,@hhA); THROW 58114,'MenuEntries cross-tenant accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
    BEGIN TRY INSERT dbo.MenuEntryMemberPortions(MenuEntryId,FamilyMemberId,PortionGrams,HouseholdId) VALUES(@entryA,@memberB,100,@hhA); THROW 58115,'MenuEntryMemberPortions cross-tenant accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
    BEGIN TRY INSERT dbo.PantryItems(IngredientId,Quantity,Unit,UpdatedAt,HouseholdId) VALUES(@ingB,10,N'g',SYSUTCDATETIME(),@hhA); THROW 58116,'PantryItems cross-tenant accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
    BEGIN TRY INSERT dbo.PlanningShoppingListItems(ShoppingListId,IngredientId,RequiredQuantity,AvailableQuantity,Unit,IsAvailable,IsPurchased,HouseholdId) VALUES(@listA,@ingB,10,0,N'g',0,0,@hhA); THROW 58117,'PlanningShoppingListItems cross-tenant accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
    BEGIN TRY INSERT dbo.ShoppingItems(ListID,Name,Quantity,Unit,IsChecked,HouseholdId) VALUES(@legacyListA,N'cross',1,N'шт.',0,@hhB); THROW 58118,'ShoppingItems cross-tenant accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
    BEGIN TRY INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,HouseholdId) VALUES(@recipeA,@globalIngB,1,N'g',@hhB); THROW 58119,'RecipeIngredients cross-tenant accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
    BEGIN TRY INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText,HouseholdId) VALUES(@recipeB,991,N'cross',@hhA); THROW 58120,'RecipeSteps cross-tenant accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
    BEGIN TRY INSERT dbo.PlanningShoppingLists(Name,StartDate,EndDate,CreatedAt,Status,MenuPlanId,HouseholdId) VALUES(N'cross','2040-01-01','2040-01-01',SYSUTCDATETIME(),N'Planned',@planB,@hhA); THROW 58121,'PlanningShoppingLists MenuPlan cross-tenant accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;

    SELECT N'Passed' Status,N'FamilyRecipes_TenantTests_FK' DatabaseName,@hhA HouseholdA,@hhB HouseholdB,
       CASE WHEN COL_LENGTH(N'dbo.IngredientPriceHistory',N'BatchId') IS NULL THEN 1 ELSE 0 END ShadowBatchIdAbsent,
       (SELECT COUNT(*) FROM dbo.Recipes WHERE HouseholdId=0) LegacyRecipeCount;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK TRANSACTION; THROW; END CATCH;

/* Root ownership update guard is checked outside the data fixture transaction. */
DECLARE @rootHousehold int=(SELECT MIN(HouseholdId) FROM dbo.Dishes);
DECLARE @rootDish int,@otherHousehold int=(SELECT MIN(HouseholdId) FROM dbo.Dishes WHERE HouseholdId>(SELECT MIN(HouseholdId) FROM dbo.Dishes)),@category int=(SELECT TOP(1) Id FROM dbo.DishCategories ORDER BY Id);
INSERT dbo.Dishes(Name,CategoryId,Status,IsActive,HouseholdId) VALUES(CONCAT(N'008 owner immutability ',NEWID()),@category,N'NeedsCompletion',1,@rootHousehold);
SET @rootDish=SCOPE_IDENTITY();
BEGIN TRY UPDATE dbo.Dishes SET HouseholdId=@otherHousehold WHERE Id=@rootDish; THROW 58122,'Root ownership move accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>50000 THROW; END CATCH;
SELECT N'Passed' Status,N'Household root owner immutability' TestName,N'FamilyRecipes_TenantTests_FK' DatabaseName;
