/* Extend planning domain for incomplete imported recipes, historical source data and batch-aware menus. */
USE FamilyRecipesDB;
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
BEGIN TRY
    BEGIN TRANSACTION;

    IF COL_LENGTH(N'dbo.Dishes',N'Status') IS NULL
    BEGIN
        ALTER TABLE dbo.Dishes ADD [Status] nvarchar(24) NOT NULL CONSTRAINT DF_Dishes_Status DEFAULT(N'NeedsCompletion');
        EXEC(N'ALTER TABLE dbo.Dishes ADD CONSTRAINT CK_Dishes_Status CHECK([Status] IN(N''NeedsCompletion'',N''Ready'',N''Inactive''))');
    END;
    IF COL_LENGTH(N'dbo.Dishes',N'CookingLossPercent') IS NULL
        ALTER TABLE dbo.Dishes ADD CookingLossPercent decimal(6,3) NULL CONSTRAINT CK_Dishes_CookingLoss CHECK(CookingLossPercent IS NULL OR (CookingLossPercent>=0 AND CookingLossPercent<100));
    IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'dbo.Dishes') AND name=N'CK_Dishes_Portion')
        ALTER TABLE dbo.Dishes DROP CONSTRAINT CK_Dishes_Portion;
    IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'dbo.Dishes') AND name=N'DefaultPortionGrams' AND is_nullable=0)
        ALTER TABLE dbo.Dishes ALTER COLUMN DefaultPortionGrams decimal(12,3) NULL;
    IF NOT EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'dbo.Dishes') AND name=N'CK_Dishes_Portion')
        ALTER TABLE dbo.Dishes ADD CONSTRAINT CK_Dishes_Portion CHECK(DefaultPortionGrams IS NULL OR DefaultPortionGrams>0);

    IF COL_LENGTH(N'dbo.MenuEntries',N'PreparationBatchId') IS NULL
        ALTER TABLE dbo.MenuEntries ADD PreparationBatchId uniqueidentifier NULL;
    IF COL_LENGTH(N'dbo.MenuEntries',N'IsReheated') IS NULL
        ALTER TABLE dbo.MenuEntries ADD IsReheated bit NOT NULL CONSTRAINT DF_MenuEntries_IsReheated DEFAULT(0);
    IF COL_LENGTH(N'dbo.BudgetSettings',N'WeeklyBudget') IS NULL
        ALTER TABLE dbo.BudgetSettings ADD WeeklyBudget decimal(14,2) NULL CONSTRAINT CK_BudgetSettings_Weekly CHECK(WeeklyBudget IS NULL OR WeeklyBudget>=0);

    IF OBJECT_ID(N'dbo.FamilyMemberDishPortions',N'U') IS NULL CREATE TABLE dbo.FamilyMemberDishPortions(
        FamilyMemberId int NOT NULL,
        DishId int NOT NULL,
        PortionGrams decimal(10,3) NOT NULL CONSTRAINT CK_FamilyMemberDishPortions_Grams CHECK(PortionGrams>0),
        CONSTRAINT PK_FamilyMemberDishPortions PRIMARY KEY(FamilyMemberId,DishId),
        CONSTRAINT FK_FamilyMemberDishPortions_Members FOREIGN KEY(FamilyMemberId) REFERENCES dbo.FamilyMembers(Id) ON DELETE CASCADE,
        CONSTRAINT FK_FamilyMemberDishPortions_Dishes FOREIGN KEY(DishId) REFERENCES dbo.Dishes(Id) ON DELETE CASCADE);

    IF OBJECT_ID(N'dbo.SourceImportBatches',N'U') IS NULL CREATE TABLE dbo.SourceImportBatches(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_SourceImportBatches PRIMARY KEY,
        SourceFile nvarchar(260) NOT NULL,
        SourceHash char(64) NULL,
        ImportedAt datetime2 NOT NULL CONSTRAINT DF_SourceImportBatches_Imported DEFAULT(SYSUTCDATETIME()),
        Notes nvarchar(1000) NULL,
        CONSTRAINT UQ_SourceImportBatches_FileHash UNIQUE(SourceFile,SourceHash));
    IF OBJECT_ID(N'dbo.ImportedMenuSchedule',N'U') IS NULL CREATE TABLE dbo.ImportedMenuSchedule(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_ImportedMenuSchedule PRIMARY KEY,
        BatchId int NOT NULL,
        Worksheet nvarchar(100) NOT NULL,
        SourceRow int NOT NULL,
        SourceColumn nvarchar(8) NOT NULL,
        PlannedDate date NULL,
        MealTypeKey nvarchar(40) NOT NULL,
        RawText nvarchar(500) NOT NULL,
        DishName nvarchar(160) NULL,
        PreparationNote nvarchar(300) NULL,
        CONSTRAINT FK_ImportedMenuSchedule_Batch FOREIGN KEY(BatchId) REFERENCES dbo.SourceImportBatches(Id),
        CONSTRAINT UQ_ImportedMenuSchedule_Source UNIQUE(BatchId,Worksheet,SourceRow,SourceColumn));
    IF OBJECT_ID(N'dbo.ImportedShoppingReferences',N'U') IS NULL CREATE TABLE dbo.ImportedShoppingReferences(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_ImportedShoppingReferences PRIMARY KEY,
        BatchId int NOT NULL,
        Worksheet nvarchar(100) NOT NULL,
        SourceRow int NOT NULL,
        Category nvarchar(120) NULL,
        ProductName nvarchar(180) NOT NULL,
        RawQuantity nvarchar(80) NULL,
        Quantity decimal(12,3) NULL,
        Unit nvarchar(30) NULL,
        UnitPrice decimal(12,4) NULL,
        Formula nvarchar(100) NULL,
        CalculatedLineTotal decimal(14,2) NULL,
        CONSTRAINT FK_ImportedShoppingReferences_Batch FOREIGN KEY(BatchId) REFERENCES dbo.SourceImportBatches(Id),
        CONSTRAINT UQ_ImportedShoppingReferences_Source UNIQUE(BatchId,Worksheet,SourceRow));
    IF OBJECT_ID(N'dbo.ImportedWeeklyShoppingItems',N'U') IS NULL CREATE TABLE dbo.ImportedWeeklyShoppingItems(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_ImportedWeeklyShoppingItems PRIMARY KEY,
        BatchId int NOT NULL,
        SourceRow int NOT NULL,
        WeekNumber int NOT NULL,
        WeekLabel nvarchar(100) NOT NULL,
        ProductName nvarchar(180) NOT NULL,
        QuantityText nvarchar(100) NOT NULL,
        Purpose nvarchar(300) NULL,
        CONSTRAINT FK_ImportedWeeklyShoppingItems_Batch FOREIGN KEY(BatchId) REFERENCES dbo.SourceImportBatches(Id),
        CONSTRAINT UQ_ImportedWeeklyShoppingItems_Source UNIQUE(BatchId,SourceRow));
    IF OBJECT_ID(N'dbo.DishSourceCompositions',N'U') IS NULL CREATE TABLE dbo.DishSourceCompositions(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_DishSourceCompositions PRIMARY KEY,
        DishId int NOT NULL,
        BatchId int NOT NULL,
        Worksheet nvarchar(100) NOT NULL,
        SourceRow int NOT NULL,
        RawComposition nvarchar(1000) NOT NULL,
        PreparationTimeText nvarchar(100) NULL,
        CONSTRAINT FK_DishSourceCompositions_Dishes FOREIGN KEY(DishId) REFERENCES dbo.Dishes(Id) ON DELETE CASCADE,
        CONSTRAINT FK_DishSourceCompositions_Batch FOREIGN KEY(BatchId) REFERENCES dbo.SourceImportBatches(Id),
        CONSTRAINT UQ_DishSourceCompositions_Source UNIQUE(BatchId,Worksheet,SourceRow));
    IF OBJECT_ID(N'dbo.IngredientPriceHistory',N'U') IS NULL CREATE TABLE dbo.IngredientPriceHistory(
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_IngredientPriceHistory PRIMARY KEY,
        IngredientId int NOT NULL,
        Price decimal(12,4) NOT NULL CONSTRAINT CK_IngredientPriceHistory_Price CHECK(Price>=0),
        PriceUnit nvarchar(30) NOT NULL,
        PricePeriod nvarchar(50) NULL,
        SourceBatchId int NOT NULL,
        SourceSheet nvarchar(100) NOT NULL,
        SourceRow int NOT NULL,
        CONSTRAINT FK_IngredientPriceHistory_Ingredients FOREIGN KEY(IngredientId) REFERENCES dbo.IngredientCatalog(Id),
        CONSTRAINT FK_IngredientPriceHistory_Batch FOREIGN KEY(SourceBatchId) REFERENCES dbo.SourceImportBatches(Id),
        CONSTRAINT UQ_IngredientPriceHistory_Source UNIQUE(SourceBatchId,SourceSheet,SourceRow));

    IF NOT EXISTS(SELECT 1 FROM dbo.DishCategories WHERE [Key]=N'Salads')
        INSERT dbo.DishCategories([Key],Name) VALUES(N'Salads',N'Салаты');

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT t.name FROM sys.tables t WHERE t.name IN(N'FamilyMemberDishPortions',N'SourceImportBatches',N'ImportedMenuSchedule',N'ImportedShoppingReferences',N'ImportedWeeklyShoppingItems',N'DishSourceCompositions',N'IngredientPriceHistory') ORDER BY t.name;
