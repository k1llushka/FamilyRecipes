/* Additive migration for FamilyRecipesDB. Safe to run repeatedly. No legacy rows are changed. */
USE FamilyRecipesDB;
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'dbo.MealTypes',N'U') IS NULL CREATE TABLE dbo.MealTypes(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_MealTypes PRIMARY KEY,
        [Key] nvarchar(40) NOT NULL CONSTRAINT UQ_MealTypes_Key UNIQUE,
        Name nvarchar(80) NOT NULL,
        SortOrder int NOT NULL CONSTRAINT DF_MealTypes_Sort DEFAULT(0),
        IsActive bit NOT NULL CONSTRAINT DF_MealTypes_Active DEFAULT(1));
    IF OBJECT_ID(N'dbo.FamilyMembers',N'U') IS NULL CREATE TABLE dbo.FamilyMembers(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_FamilyMembers PRIMARY KEY,
        Name nvarchar(120) NOT NULL,
        IsActive bit NOT NULL CONSTRAINT DF_FamilyMembers_Active DEFAULT(1),
        CreatedAt datetime2 NOT NULL CONSTRAINT DF_FamilyMembers_Created DEFAULT(SYSUTCDATETIME()));
    IF OBJECT_ID(N'dbo.DishCategories',N'U') IS NULL CREATE TABLE dbo.DishCategories(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_DishCategories PRIMARY KEY,
        [Key] nvarchar(60) NOT NULL CONSTRAINT UQ_DishCategories_Key UNIQUE,
        Name nvarchar(100) NOT NULL,
        IsActive bit NOT NULL CONSTRAINT DF_DishCategories_Active DEFAULT(1));
    IF OBJECT_ID(N'dbo.Dishes',N'U') IS NULL CREATE TABLE dbo.Dishes(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Dishes PRIMARY KEY,
        Name nvarchar(160) NOT NULL,
        CategoryId int NOT NULL,
        Description nvarchar(2000) NULL,
        CookingTime int NULL CONSTRAINT CK_Dishes_CookingTime CHECK(CookingTime IS NULL OR CookingTime>=0),
        DefaultPortionGrams decimal(12,3) NOT NULL CONSTRAINT CK_Dishes_Portion CHECK(DefaultPortionGrams>0),
        CaloriesPer100Grams decimal(9,3) NULL,
        ProteinPer100Grams decimal(9,3) NULL,
        FatPer100Grams decimal(9,3) NULL,
        CarbohydratesPer100Grams decimal(9,3) NULL,
        IsActive bit NOT NULL CONSTRAINT DF_Dishes_Active DEFAULT(1),
        Source nvarchar(300) NULL,
        CreatedAt datetime2 NOT NULL CONSTRAINT DF_Dishes_Created DEFAULT(SYSUTCDATETIME()),
        CONSTRAINT FK_Dishes_DishCategories FOREIGN KEY(CategoryId) REFERENCES dbo.DishCategories(Id));
    IF OBJECT_ID(N'dbo.IngredientCatalog',N'U') IS NULL CREATE TABLE dbo.IngredientCatalog(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_IngredientCatalog PRIMARY KEY,
        Name nvarchar(150) NOT NULL CONSTRAINT UQ_IngredientCatalog_Name UNIQUE,
        DefaultUnit nvarchar(30) NOT NULL,
        AveragePrice decimal(12,4) NULL,
        PriceUnit nvarchar(30) NULL,
        IsActive bit NOT NULL CONSTRAINT DF_IngredientCatalog_Active DEFAULT(1),
        CONSTRAINT CK_IngredientCatalog_Price CHECK(AveragePrice IS NULL OR AveragePrice>=0));
    IF OBJECT_ID(N'dbo.DishIngredients',N'U') IS NULL CREATE TABLE dbo.DishIngredients(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_DishIngredients PRIMARY KEY,
        DishId int NOT NULL,
        IngredientId int NOT NULL,
        Quantity decimal(12,3) NOT NULL CONSTRAINT CK_DishIngredients_Quantity CHECK(Quantity>0),
        Unit nvarchar(30) NOT NULL,
        CONSTRAINT FK_DishIngredients_Dishes FOREIGN KEY(DishId) REFERENCES dbo.Dishes(Id) ON DELETE CASCADE,
        CONSTRAINT FK_DishIngredients_Ingredients FOREIGN KEY(IngredientId) REFERENCES dbo.IngredientCatalog(Id),
        CONSTRAINT UQ_DishIngredients_DishIngredientUnit UNIQUE(DishId,IngredientId,Unit));
    IF OBJECT_ID(N'dbo.DishSteps',N'U') IS NULL CREATE TABLE dbo.DishSteps(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_DishSteps PRIMARY KEY,
        DishId int NOT NULL,
        StepNumber int NOT NULL,
        Instruction nvarchar(1500) NOT NULL,
        CONSTRAINT FK_DishSteps_Dishes FOREIGN KEY(DishId) REFERENCES dbo.Dishes(Id) ON DELETE CASCADE,
        CONSTRAINT UQ_DishSteps_Number UNIQUE(DishId,StepNumber));

    IF OBJECT_ID(N'dbo.FamilyMemberPortions',N'U') IS NULL CREATE TABLE dbo.FamilyMemberPortions(
        FamilyMemberId int NOT NULL,
        MealTypeId int NOT NULL,
        PortionGrams decimal(10,3) NOT NULL CONSTRAINT CK_FamilyMemberPortions_Grams CHECK(PortionGrams>0),
        CONSTRAINT PK_FamilyMemberPortions PRIMARY KEY(FamilyMemberId,MealTypeId),
        CONSTRAINT FK_FamilyMemberPortions_Members FOREIGN KEY(FamilyMemberId) REFERENCES dbo.FamilyMembers(Id) ON DELETE CASCADE,
        CONSTRAINT FK_FamilyMemberPortions_MealTypes FOREIGN KEY(MealTypeId) REFERENCES dbo.MealTypes(Id));
    IF OBJECT_ID(N'dbo.MenuPlans',N'U') IS NULL CREATE TABLE dbo.MenuPlans(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_MenuPlans PRIMARY KEY,
        Name nvarchar(160) NOT NULL,
        StartDate date NOT NULL,
        EndDate date NOT NULL,
        CreatedAt datetime2 NOT NULL CONSTRAINT DF_MenuPlans_Created DEFAULT(SYSUTCDATETIME()),
        [Status] nvarchar(24) NOT NULL CONSTRAINT DF_MenuPlans_Status DEFAULT(N'Draft'),
        CONSTRAINT CK_MenuPlans_Dates CHECK(StartDate<=EndDate),
        CONSTRAINT CK_MenuPlans_Status CHECK([Status] IN(N'Draft',N'Confirmed',N'Archived')));
    IF OBJECT_ID(N'dbo.MenuEntries',N'U') IS NULL CREATE TABLE dbo.MenuEntries(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_MenuEntries PRIMARY KEY,
        MenuPlanId int NOT NULL,
        [Date] date NOT NULL,
        MealTypeId int NOT NULL,
        DishId int NOT NULL,
        PortionGramsPerPerson decimal(10,3) NOT NULL CONSTRAINT CK_MenuEntries_Portion CHECK(PortionGramsPerPerson>0),
        PlannedServings decimal(10,3) NOT NULL CONSTRAINT CK_MenuEntries_Servings CHECK(PlannedServings>0),
        GroupId uniqueidentifier NOT NULL,
        IsLocked bit NOT NULL CONSTRAINT DF_MenuEntries_Locked DEFAULT(0),
        CONSTRAINT FK_MenuEntries_Plans FOREIGN KEY(MenuPlanId) REFERENCES dbo.MenuPlans(Id) ON DELETE CASCADE,
        CONSTRAINT FK_MenuEntries_MealTypes FOREIGN KEY(MealTypeId) REFERENCES dbo.MealTypes(Id),
        CONSTRAINT FK_MenuEntries_Dishes FOREIGN KEY(DishId) REFERENCES dbo.Dishes(Id));
    IF OBJECT_ID(N'dbo.MenuEntryMemberPortions',N'U') IS NULL CREATE TABLE dbo.MenuEntryMemberPortions(
        MenuEntryId int NOT NULL,
        FamilyMemberId int NOT NULL,
        PortionGrams decimal(10,3) NOT NULL CONSTRAINT CK_MenuEntryMemberPortions_Grams CHECK(PortionGrams>0),
        CONSTRAINT PK_MenuEntryMemberPortions PRIMARY KEY(MenuEntryId,FamilyMemberId),
        CONSTRAINT FK_MenuEntryMemberPortions_Entries FOREIGN KEY(MenuEntryId) REFERENCES dbo.MenuEntries(Id) ON DELETE CASCADE,
        CONSTRAINT FK_MenuEntryMemberPortions_Members FOREIGN KEY(FamilyMemberId) REFERENCES dbo.FamilyMembers(Id));
    IF OBJECT_ID(N'dbo.MenuGenerationRules',N'U') IS NULL CREATE TABLE dbo.MenuGenerationRules(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_MenuGenerationRules PRIMARY KEY,
        MealTypeId int NOT NULL,
        PreparationDurationDays int NOT NULL CONSTRAINT CK_MenuRules_Duration CHECK(PreparationDurationDays>0),
        MaxMonthlyOccurrences int NOT NULL CONSTRAINT CK_MenuRules_Max CHECK(MaxMonthlyOccurrences>0),
        IsActive bit NOT NULL CONSTRAINT DF_MenuRules_Active DEFAULT(1),
        CONSTRAINT FK_MenuRules_MealTypes FOREIGN KEY(MealTypeId) REFERENCES dbo.MealTypes(Id),
        CONSTRAINT UQ_MenuRules_MealType UNIQUE(MealTypeId));

    IF OBJECT_ID(N'dbo.PantryItems',N'U') IS NULL CREATE TABLE dbo.PantryItems(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_PantryItems PRIMARY KEY,
        IngredientId int NOT NULL,
        Quantity decimal(12,3) NOT NULL CONSTRAINT CK_PantryItems_Quantity CHECK(Quantity>=0),
        Unit nvarchar(30) NOT NULL,
        UpdatedAt datetime2 NOT NULL CONSTRAINT DF_PantryItems_Updated DEFAULT(SYSUTCDATETIME()),
        ExpirationDate date NULL,
        CONSTRAINT FK_PantryItems_Ingredients FOREIGN KEY(IngredientId) REFERENCES dbo.IngredientCatalog(Id));
    IF OBJECT_ID(N'dbo.PlanningShoppingLists',N'U') IS NULL CREATE TABLE dbo.PlanningShoppingLists(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_PlanningShoppingLists PRIMARY KEY,
        Name nvarchar(160) NOT NULL,
        StartDate date NOT NULL,
        EndDate date NOT NULL,
        CreatedAt datetime2 NOT NULL CONSTRAINT DF_PlanningShoppingLists_Created DEFAULT(SYSUTCDATETIME()),
        TotalEstimatedCost decimal(14,2) NULL,
        TotalActualCost decimal(14,2) NULL,
        [Status] nvarchar(24) NOT NULL CONSTRAINT DF_PlanningShoppingLists_Status DEFAULT(N'Planned'),
        MenuPlanId int NULL,
        CONSTRAINT CK_PlanningShoppingLists_Dates CHECK(StartDate<=EndDate),
        CONSTRAINT FK_PlanningShoppingLists_MenuPlans FOREIGN KEY(MenuPlanId) REFERENCES dbo.MenuPlans(Id));
    IF OBJECT_ID(N'dbo.PlanningShoppingListItems',N'U') IS NULL CREATE TABLE dbo.PlanningShoppingListItems(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_PlanningShoppingListItems PRIMARY KEY,
        ShoppingListId int NOT NULL,
        IngredientId int NOT NULL,
        RequiredQuantity decimal(12,3) NOT NULL CONSTRAINT CK_PlanningItems_Required CHECK(RequiredQuantity>=0),
        AvailableQuantity decimal(12,3) NOT NULL CONSTRAINT DF_PlanningItems_Available DEFAULT(0),
        PurchaseQuantity AS (CASE WHEN RequiredQuantity>AvailableQuantity THEN RequiredQuantity-AvailableQuantity ELSE CONVERT(decimal(12,3),0) END) PERSISTED,
        Unit nvarchar(30) NOT NULL,
        EstimatedPrice decimal(12,4) NULL,
        ActualPrice decimal(12,4) NULL,
        IsAvailable bit NOT NULL CONSTRAINT DF_PlanningItems_AvailableFlag DEFAULT(0),
        IsPurchased bit NOT NULL CONSTRAINT DF_PlanningItems_Purchased DEFAULT(0),
        CONSTRAINT FK_PlanningItems_Lists FOREIGN KEY(ShoppingListId) REFERENCES dbo.PlanningShoppingLists(Id) ON DELETE CASCADE,
        CONSTRAINT FK_PlanningItems_Ingredients FOREIGN KEY(IngredientId) REFERENCES dbo.IngredientCatalog(Id),
        CONSTRAINT CK_PlanningItems_Prices CHECK((EstimatedPrice IS NULL OR EstimatedPrice>=0) AND (ActualPrice IS NULL OR ActualPrice>=0)),
        CONSTRAINT UQ_PlanningItems_ListIngredientUnit UNIQUE(ShoppingListId,IngredientId,Unit));
    IF OBJECT_ID(N'dbo.BudgetSettings',N'U') IS NULL CREATE TABLE dbo.BudgetSettings(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_BudgetSettings PRIMARY KEY,
        MonthlyBudget decimal(14,2) NULL,
        Currency char(3) NOT NULL CONSTRAINT DF_BudgetSettings_Currency DEFAULT('RUB'),
        UpdatedAt datetime2 NOT NULL CONSTRAINT DF_BudgetSettings_Updated DEFAULT(SYSUTCDATETIME()),
        CONSTRAINT CK_BudgetSettings_Amount CHECK(MonthlyBudget IS NULL OR MonthlyBudget>=0));
    IF OBJECT_ID(N'dbo.NutritionSettings',N'U') IS NULL CREATE TABLE dbo.NutritionSettings(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_NutritionSettings PRIMARY KEY,
        IsCaloriesEnabled bit NOT NULL CONSTRAINT DF_Nutrition_Calories DEFAULT(0),
        IsMacrosEnabled bit NOT NULL CONSTRAINT DF_Nutrition_Macros DEFAULT(0),
        DailyCalorieTarget decimal(10,2) NULL,
        ProteinTarget decimal(10,2) NULL,
        FatTarget decimal(10,2) NULL,
        CarbohydratesTarget decimal(10,2) NULL,
        UpdatedAt datetime2 NOT NULL CONSTRAINT DF_Nutrition_Updated DEFAULT(SYSUTCDATETIME()));

    UPDATE t SET Name=s.Name,SortOrder=s.SortOrder FROM dbo.MealTypes t JOIN (VALUES
        (N'Breakfast',N'Завтрак',1),(N'Lunch',N'Обед',2),(N'Dinner',N'Ужин',3)) s([Key],Name,SortOrder) ON t.[Key]=s.[Key];
    INSERT dbo.MealTypes([Key],Name,SortOrder) SELECT s.[Key],s.Name,s.SortOrder FROM (VALUES
        (N'Breakfast',N'Завтрак',1),(N'Lunch',N'Обед',2),(N'Dinner',N'Ужин',3)) s([Key],Name,SortOrder)
        WHERE NOT EXISTS(SELECT 1 FROM dbo.MealTypes t WHERE t.[Key]=s.[Key]);
    UPDATE c SET Name=s.Name FROM dbo.DishCategories c JOIN (VALUES
        (N'Soups',N'Супы'),(N'Sides',N'Гарниры'),(N'Breakfasts',N'Завтраки'),(N'Mains',N'Вторые блюда'),(N'CombinedDinners',N'Общие блюда на ужин')) s([Key],Name) ON c.[Key]=s.[Key];
    INSERT dbo.DishCategories([Key],Name) SELECT s.[Key],s.Name FROM (VALUES
        (N'Soups',N'Супы'),(N'Sides',N'Гарниры'),(N'Breakfasts',N'Завтраки'),(N'Mains',N'Вторые блюда'),(N'CombinedDinners',N'Общие блюда на ужин')) s([Key],Name)
        WHERE NOT EXISTS(SELECT 1 FROM dbo.DishCategories c WHERE c.[Key]=s.[Key]);
    INSERT dbo.MenuGenerationRules(MealTypeId,PreparationDurationDays,MaxMonthlyOccurrences,IsActive)
        SELECT t.Id,v.DurationDays,3,1 FROM dbo.MealTypes t JOIN (VALUES(N'Breakfast',1),(N'Lunch',3),(N'Dinner',2)) v([Key],DurationDays) ON t.[Key]=v.[Key]
        WHERE NOT EXISTS(SELECT 1 FROM dbo.MenuGenerationRules r WHERE r.MealTypeId=t.Id);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT t.name AS TableName FROM sys.tables t WHERE t.name IN(N'FamilyMembers',N'FamilyMemberPortions',N'MealTypes',N'DishCategories',N'Dishes',N'IngredientCatalog',N'DishIngredients',N'DishSteps',N'MenuPlans',N'MenuEntries',N'MenuEntryMemberPortions',N'MenuGenerationRules',N'PantryItems',N'PlanningShoppingLists',N'PlanningShoppingListItems',N'BudgetSettings',N'NutritionSettings') ORDER BY t.name;
