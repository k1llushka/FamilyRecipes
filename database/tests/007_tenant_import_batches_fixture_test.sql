/* Synthetic SQL integration fixture. Run only on FamilyRecipes_TenantTests_FK. */
SET NOCOUNT ON;
SET XACT_ABORT OFF;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
IF DB_NAME()<>N'FamilyRecipes_TenantTests_FK' THROW 57100,'Fixture tests only run on FamilyRecipes_TenantTests_FK.',1;
IF COL_LENGTH(N'dbo.IngredientPriceHistory',N'BatchId') IS NOT NULL THROW 57101,'Shadow BatchId column still exists.',1;
BEGIN TRANSACTION;
BEGIN TRY
    DECLARE @userA int,@userB int,@houseA int,@houseB int,@category int,@dishA int,@dishB int,@ingA int,@ingB int,@batchA int,@batchB int,@movableBatch int,@sourceFile nvarchar(260)=CONCAT(N'synthetic-shared-',NEWID(),N'.xlsx');
    INSERT dbo.AppUsers(Email,PasswordHash,DisplayName,CreatedAt,IsActive) VALUES(CONCAT(N'tenant-a-',NEWID(),N'@test.local'),N'test-hash',N'Test Owner A',SYSUTCDATETIME(),1);
    SET @userA=SCOPE_IDENTITY();
    INSERT dbo.AppUsers(Email,PasswordHash,DisplayName,CreatedAt,IsActive) VALUES(CONCAT(N'tenant-b-',NEWID(),N'@test.local'),N'test-hash',N'Test Owner B',SYSUTCDATETIME(),1);
    SET @userB=SCOPE_IDENTITY();
    INSERT dbo.Households(Name,OwnerUserId,CreatedAt) VALUES(CONCAT(N'Synthetic A ',NEWID()),@userA,SYSUTCDATETIME());
    SET @houseA=SCOPE_IDENTITY();
    INSERT dbo.Households(Name,OwnerUserId,CreatedAt) VALUES(CONCAT(N'Synthetic B ',NEWID()),@userB,SYSUTCDATETIME());
    SET @houseB=SCOPE_IDENTITY();
    INSERT dbo.HouseholdMemberships(HouseholdId,UserId,Role,JoinedAt) VALUES(@houseA,@userA,N'Owner',SYSUTCDATETIME()),(@houseB,@userB,N'Owner',SYSUTCDATETIME());
    IF NOT EXISTS(SELECT 1 FROM dbo.DishCategories WHERE [Key]=N'Breakfasts') INSERT dbo.DishCategories([Key],Name,IsActive) VALUES(N'Breakfasts',N'Breakfasts',1);
    IF NOT EXISTS(SELECT 1 FROM dbo.DishCategories WHERE [Key]=N'Soups') INSERT dbo.DishCategories([Key],Name,IsActive) VALUES(N'Soups',N'Soups',1);
    IF NOT EXISTS(SELECT 1 FROM dbo.DishCategories WHERE [Key]=N'CombinedDinners') INSERT dbo.DishCategories([Key],Name,IsActive) VALUES(N'CombinedDinners',N'Combined dinners',1);
    IF NOT EXISTS(SELECT 1 FROM dbo.MealTypes WHERE [Key]=N'Breakfast') INSERT dbo.MealTypes([Key],Name,SortOrder,IsActive) VALUES(N'Breakfast',N'Breakfast',1,1);
    IF NOT EXISTS(SELECT 1 FROM dbo.MealTypes WHERE [Key]=N'Lunch') INSERT dbo.MealTypes([Key],Name,SortOrder,IsActive) VALUES(N'Lunch',N'Lunch',2,1);
    IF NOT EXISTS(SELECT 1 FROM dbo.MealTypes WHERE [Key]=N'Dinner') INSERT dbo.MealTypes([Key],Name,SortOrder,IsActive) VALUES(N'Dinner',N'Dinner',3,1);
    INSERT dbo.MenuGenerationRules(MealTypeId,PreparationDurationDays,MaxMonthlyOccurrences,IsActive)
    SELECT mt.Id,CASE mt.[Key] WHEN N'Lunch' THEN 3 WHEN N'Dinner' THEN 2 ELSE 1 END,3,1 FROM dbo.MealTypes mt
    WHERE mt.[Key] IN(N'Breakfast',N'Lunch',N'Dinner') AND NOT EXISTS(SELECT 1 FROM dbo.MenuGenerationRules r WHERE r.MealTypeId=mt.Id);
    INSERT dbo.DishCategories([Key],Name,IsActive) VALUES(CONCAT(N'test-',REPLACE(CONVERT(nvarchar(36),NEWID()),N'-',N'')),N'Synthetic tenant test',1);
    SET @category=SCOPE_IDENTITY();
    INSERT dbo.Dishes(Name,CategoryId,Status,IsActive,HouseholdId) VALUES(N'Synthetic dish A',@category,N'Ready',1,@houseA);
    SET @dishA=SCOPE_IDENTITY();
    INSERT dbo.Dishes(Name,CategoryId,Status,IsActive,HouseholdId) VALUES(N'Synthetic dish B',@category,N'Ready',1,@houseB);
    SET @dishB=SCOPE_IDENTITY();
    INSERT dbo.IngredientCatalog(Name,DefaultUnit,IsActive,HouseholdId) VALUES(CONCAT(N'Synthetic ingredient A ',NEWID()),N'g',1,@houseA);
    SET @ingA=SCOPE_IDENTITY();
    INSERT dbo.IngredientCatalog(Name,DefaultUnit,IsActive,HouseholdId) VALUES(CONCAT(N'Synthetic ingredient B ',NEWID()),N'g',1,@houseB);
    SET @ingB=SCOPE_IDENTITY();

    /* Same exact source identity is allowed across households. */
    INSERT dbo.SourceImportBatches(HouseholdId,SourceFile,SourceHash,ImportedAt,Notes) VALUES(@houseA,@sourceFile,REPLICATE(N'a',64),SYSUTCDATETIME(),N'tenant fixture A');
    SET @batchA=SCOPE_IDENTITY();
    INSERT dbo.SourceImportBatches(HouseholdId,SourceFile,SourceHash,ImportedAt,Notes) VALUES(@houseB,@sourceFile,REPLICATE(N'a',64),SYSUTCDATETIME(),N'tenant fixture B');
    SET @batchB=SCOPE_IDENTITY();
    INSERT dbo.ImportedMenuSchedule(BatchId,HouseholdId,Worksheet,SourceRow,SourceColumn,MealTypeKey,RawText) VALUES(@batchA,@houseA,N'fixture',1,N'A',N'Breakfast',N'A menu row');
    INSERT dbo.ImportedShoppingReferences(BatchId,HouseholdId,Worksheet,SourceRow,ProductName) VALUES(@batchA,@houseA,N'fixture',1,N'Product A');
    INSERT dbo.ImportedWeeklyShoppingItems(BatchId,HouseholdId,SourceRow,WeekNumber,WeekLabel,ProductName,QuantityText) VALUES(@batchA,@houseA,1,1,N'Week A',N'Product A',N'1');
    INSERT dbo.DishSourceCompositions(DishId,BatchId,HouseholdId,Worksheet,SourceRow,RawComposition) VALUES(@dishA,@batchA,@houseA,N'fixture',1,N'Only synthetic data');
    INSERT dbo.IngredientPriceHistory(IngredientId,Price,PriceUnit,SourceBatchId,HouseholdId,SourceSheet,SourceRow) VALUES(@ingA,12.5,N'RUB/kg',@batchA,@houseA,N'fixture',1);
    IF NOT EXISTS(SELECT 1 FROM dbo.IngredientPriceHistory WHERE IngredientId=@ingA AND SourceBatchId=@batchA AND HouseholdId=@houseA) THROW 57102,'Canonical SourceBatchId insert failed.',1;

    /* Same-tenant idempotency key must reject duplicate; different-tenant key succeeded above. */
    BEGIN TRY
        INSERT dbo.SourceImportBatches(HouseholdId,SourceFile,SourceHash,ImportedAt) VALUES(@houseA,@sourceFile,REPLICATE(N'a',64),SYSUTCDATETIME());
        THROW 57103,'Duplicate tenant import key was accepted.',1;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() NOT IN (2601,2627) THROW;
    END CATCH;
    BEGIN TRY
        INSERT dbo.SourceImportBatches(HouseholdId,SourceFile,SourceHash,ImportedAt) VALUES(@houseB,@sourceFile,REPLICATE(N'a',64),SYSUTCDATETIME());
        THROW 57112,'Duplicate tenant B import key was accepted.',1;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() NOT IN (2601,2627) THROW;
    END CATCH;

    /* Composite-FK negative checks for all import child relationships. */
    BEGIN TRY INSERT dbo.ImportedMenuSchedule(BatchId,HouseholdId,Worksheet,SourceRow,SourceColumn,MealTypeKey,RawText) VALUES(@batchA,@houseB,N'fixture',2,N'A',N'Breakfast',N'cross'); THROW 57104,'Cross-tenant schedule accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
    BEGIN TRY INSERT dbo.ImportedShoppingReferences(BatchId,HouseholdId,Worksheet,SourceRow,ProductName) VALUES(@batchA,@houseB,N'fixture',2,N'cross'); THROW 57105,'Cross-tenant shopping reference accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
    BEGIN TRY INSERT dbo.ImportedWeeklyShoppingItems(BatchId,HouseholdId,SourceRow,WeekNumber,WeekLabel,ProductName,QuantityText) VALUES(@batchA,@houseB,2,1,N'Week B',N'cross',N'1'); THROW 57106,'Cross-tenant weekly item accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
    BEGIN TRY INSERT dbo.DishSourceCompositions(DishId,BatchId,HouseholdId,Worksheet,SourceRow,RawComposition) VALUES(@dishB,@batchA,@houseA,N'fixture',2,N'cross'); THROW 57107,'Cross-tenant dish composition accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
    BEGIN TRY INSERT dbo.IngredientPriceHistory(IngredientId,Price,PriceUnit,SourceBatchId,HouseholdId,SourceSheet,SourceRow) VALUES(@ingB,3,N'RUB/kg',@batchA,@houseA,N'fixture',2); THROW 57108,'Cross-tenant price history accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;

    SELECT N'Passed' AS Status,N'FamilyRecipes_TenantTests_FK' AS DatabaseName,@houseA AS HouseholdA,@houseB AS HouseholdB,@batchA AS BatchA,@batchB AS BatchB,
           (SELECT COUNT(*) FROM dbo.IngredientPriceHistory WHERE SourceBatchId=@batchA) AS PriceHistoryViaSourceBatchId,
           CASE WHEN COL_LENGTH(N'dbo.IngredientPriceHistory',N'BatchId') IS NULL THEN 1 ELSE 0 END AS ShadowBatchIdAbsent;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

/* Batch ownership immutability runs outside the fixture transaction because SQL Server
   marks trigger-originated errors as transaction-aborting on this instance. */
INSERT dbo.SourceImportBatches(HouseholdId,SourceFile,SourceHash,ImportedAt) VALUES(@houseA,N'spoof-fixture.xlsx',REPLICATE(N'c',64),SYSUTCDATETIME());
SET @movableBatch=SCOPE_IDENTITY();
BEGIN TRY UPDATE dbo.SourceImportBatches SET HouseholdId=@houseB WHERE Id=@movableBatch; THROW 57109,'Batch HouseholdId spoof was accepted.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>50000 THROW; END CATCH;

/* Failure of the second step must roll back the first insert. */
BEGIN TRANSACTION;
BEGIN TRY
    INSERT dbo.SourceImportBatches(HouseholdId,SourceFile,SourceHash,ImportedAt) VALUES(@houseA,N'rollback-fixture.xlsx',REPLICATE(N'b',64),SYSUTCDATETIME());
    DECLARE @rollbackBatch int= SCOPE_IDENTITY();
    INSERT dbo.ImportedMenuSchedule(BatchId,HouseholdId,Worksheet,SourceRow,SourceColumn,MealTypeKey,RawText) VALUES(@rollbackBatch,@houseB,N'fixture',3,N'A',N'Breakfast',N'cross');
    COMMIT TRANSACTION;
    THROW 57110,'Expected synthetic import failure did not occur.',1;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER()<>547 THROW;
END CATCH;
IF EXISTS(SELECT 1 FROM dbo.SourceImportBatches WHERE SourceFile=N'rollback-fixture.xlsx') THROW 57111,'Failed import left a partial batch.',1;
SELECT N'Passed' AS Status,N'Owner immutability' AS TestName,N'FamilyRecipes_TenantTests_FK' AS DatabaseName;
SELECT N'Passed' AS Status,N'Import rollback' AS TestName,N'FamilyRecipes_TenantTests_FK' AS DatabaseName;
