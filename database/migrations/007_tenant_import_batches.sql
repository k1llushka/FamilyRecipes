/*
  007: tenant isolation for Excel import batches and their dependent records.
  This script is intentionally restricted to FamilyRecipes_TenantTests_FK.
  Historic batch ownership is never inferred. Run manually after reviewing the
  diagnostic result sets. All DDL/data changes are atomic.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
IF DB_NAME() <> N'FamilyRecipes_TenantTests_FK'
    THROW 57001, '007 is allowed only on FamilyRecipes_TenantTests_FK.', 1;
IF OBJECT_ID(N'dbo.SourceImportBatches',N'U') IS NULL OR OBJECT_ID(N'dbo.Households',N'U') IS NULL
    THROW 57002, 'Required SourceImportBatches or Households table is missing.', 1;
IF OBJECT_ID(N'dbo.ImportedMenuSchedule',N'U') IS NULL OR OBJECT_ID(N'dbo.ImportedShoppingReferences',N'U') IS NULL OR OBJECT_ID(N'dbo.ImportedWeeklyShoppingItems',N'U') IS NULL OR OBJECT_ID(N'dbo.DishSourceCompositions',N'U') IS NULL OR OBJECT_ID(N'dbo.IngredientPriceHistory',N'U') IS NULL
    THROW 57003, 'One or more import dependent tables are missing.', 1;

/* Existing batches cannot acquire an owner by inference. */
IF COL_LENGTH(N'dbo.SourceImportBatches',N'HouseholdId') IS NULL AND EXISTS(SELECT 1 FROM dbo.SourceImportBatches)
BEGIN
    SELECT Id, SourceFile, SourceHash, ImportedAt, Notes, N'Household owner has not been independently confirmed' AS BlockingReason
    FROM dbo.SourceImportBatches ORDER BY Id;
    THROW 57004, 'Unknown historical batch owners block 007; no rows were modified.', 1;
END;
IF COL_LENGTH(N'dbo.SourceImportBatches',N'HouseholdId') IS NOT NULL
    EXEC sys.sp_executesql N'IF EXISTS(SELECT 1 FROM dbo.SourceImportBatches WHERE HouseholdId IS NULL OR HouseholdId <= 0)
    BEGIN
        SELECT Id, SourceFile, SourceHash, HouseholdId, ImportedAt, Notes, N''NULL/zero HouseholdId is unresolved'' AS BlockingReason
        FROM dbo.SourceImportBatches WHERE HouseholdId IS NULL OR HouseholdId <= 0 ORDER BY Id;
        THROW 57005, ''Unresolved historical batch owners block 007; no rows were modified.'', 1;
    END;';
/* BatchId is the obsolete EF shadow FK. Never discard or move values. */
IF COL_LENGTH(N'dbo.IngredientPriceHistory',N'BatchId') IS NOT NULL
    EXEC sys.sp_executesql N'IF EXISTS(SELECT 1 FROM dbo.IngredientPriceHistory WHERE BatchId IS NOT NULL)
    BEGIN
        SELECT Id, IngredientId, SourceBatchId, BatchId, SourceSheet, SourceRow, N''Non-NULL shadow BatchId requires manual reconciliation'' AS BlockingReason
        FROM dbo.IngredientPriceHistory WHERE BatchId IS NOT NULL ORDER BY Id;
        THROW 57006, ''IngredientPriceHistory.BatchId contains values; preserved and migration stopped.'', 1;
    END;';
/* All batch links must resolve through their canonical source fields. */
IF EXISTS(SELECT 1 FROM dbo.ImportedMenuSchedule c LEFT JOIN dbo.SourceImportBatches b ON b.Id=c.BatchId WHERE b.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.ImportedShoppingReferences c LEFT JOIN dbo.SourceImportBatches b ON b.Id=c.BatchId WHERE b.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.ImportedWeeklyShoppingItems c LEFT JOIN dbo.SourceImportBatches b ON b.Id=c.BatchId WHERE b.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.DishSourceCompositions c LEFT JOIN dbo.SourceImportBatches b ON b.Id=c.BatchId WHERE b.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.IngredientPriceHistory c LEFT JOIN dbo.SourceImportBatches b ON b.Id=c.SourceBatchId WHERE b.Id IS NULL)
BEGIN
    SELECT N'ImportedMenuSchedule' AS TableName, c.Id, c.BatchId AS BatchReference FROM dbo.ImportedMenuSchedule c LEFT JOIN dbo.SourceImportBatches b ON b.Id=c.BatchId WHERE b.Id IS NULL
    UNION ALL SELECT N'ImportedShoppingReferences',c.Id,c.BatchId FROM dbo.ImportedShoppingReferences c LEFT JOIN dbo.SourceImportBatches b ON b.Id=c.BatchId WHERE b.Id IS NULL
    UNION ALL SELECT N'ImportedWeeklyShoppingItems',c.Id,c.BatchId FROM dbo.ImportedWeeklyShoppingItems c LEFT JOIN dbo.SourceImportBatches b ON b.Id=c.BatchId WHERE b.Id IS NULL
    UNION ALL SELECT N'DishSourceCompositions',c.Id,c.BatchId FROM dbo.DishSourceCompositions c LEFT JOIN dbo.SourceImportBatches b ON b.Id=c.BatchId WHERE b.Id IS NULL
    UNION ALL SELECT N'IngredientPriceHistory.SourceBatchId',c.Id,c.SourceBatchId FROM dbo.IngredientPriceHistory c LEFT JOIN dbo.SourceImportBatches b ON b.Id=c.SourceBatchId WHERE b.Id IS NULL;
    THROW 57007, 'Orphan import references block 007; no rows were modified.', 1;
END;
IF COL_LENGTH(N'dbo.IngredientPriceHistory',N'SourceBatchId') IS NULL
    THROW 57008, 'Canonical IngredientPriceHistory.SourceBatchId is missing.', 1;

BEGIN TRANSACTION;
    /* Add tenant columns nullable first. Backfill only children from an already
       explicitly owned parent batch. */
    IF COL_LENGTH(N'dbo.SourceImportBatches',N'HouseholdId') IS NULL ALTER TABLE dbo.SourceImportBatches ADD HouseholdId int NULL;
    IF COL_LENGTH(N'dbo.ImportedMenuSchedule',N'HouseholdId') IS NULL ALTER TABLE dbo.ImportedMenuSchedule ADD HouseholdId int NULL;
    IF COL_LENGTH(N'dbo.ImportedShoppingReferences',N'HouseholdId') IS NULL ALTER TABLE dbo.ImportedShoppingReferences ADD HouseholdId int NULL;
    IF COL_LENGTH(N'dbo.ImportedWeeklyShoppingItems',N'HouseholdId') IS NULL ALTER TABLE dbo.ImportedWeeklyShoppingItems ADD HouseholdId int NULL;
    IF COL_LENGTH(N'dbo.DishSourceCompositions',N'HouseholdId') IS NULL ALTER TABLE dbo.DishSourceCompositions ADD HouseholdId int NULL;
    IF COL_LENGTH(N'dbo.IngredientPriceHistory',N'HouseholdId') IS NULL ALTER TABLE dbo.IngredientPriceHistory ADD HouseholdId int NULL;
GO
BEGIN TRY

    UPDATE c SET HouseholdId=b.HouseholdId FROM dbo.ImportedMenuSchedule c JOIN dbo.SourceImportBatches b ON b.Id=c.BatchId WHERE c.HouseholdId IS NULL;
    UPDATE c SET HouseholdId=b.HouseholdId FROM dbo.ImportedShoppingReferences c JOIN dbo.SourceImportBatches b ON b.Id=c.BatchId WHERE c.HouseholdId IS NULL;
    UPDATE c SET HouseholdId=b.HouseholdId FROM dbo.ImportedWeeklyShoppingItems c JOIN dbo.SourceImportBatches b ON b.Id=c.BatchId WHERE c.HouseholdId IS NULL;
    UPDATE c SET HouseholdId=b.HouseholdId FROM dbo.DishSourceCompositions c JOIN dbo.SourceImportBatches b ON b.Id=c.BatchId WHERE c.HouseholdId IS NULL;
    UPDATE c SET HouseholdId=b.HouseholdId FROM dbo.IngredientPriceHistory c JOIN dbo.SourceImportBatches b ON b.Id=c.SourceBatchId WHERE c.HouseholdId IS NULL;

    IF EXISTS(SELECT 1 FROM dbo.SourceImportBatches b LEFT JOIN dbo.Households h ON h.Id=b.HouseholdId WHERE h.Id IS NULL)
        THROW 57009, 'SourceImportBatches has an unknown HouseholdId; transaction rolled back.', 1;
    IF EXISTS(SELECT 1 FROM dbo.DishSourceCompositions c JOIN dbo.Dishes d ON d.Id=c.DishId WHERE c.HouseholdId<>d.HouseholdId)
        THROW 57010, 'DishSourceCompositions links different households; transaction rolled back.', 1;
    IF EXISTS(SELECT 1 FROM dbo.IngredientPriceHistory c JOIN dbo.IngredientCatalog i ON i.Id=c.IngredientId WHERE c.HouseholdId<>i.HouseholdId)
        THROW 57011, 'IngredientPriceHistory links different households; transaction rolled back.', 1;
    IF EXISTS(SELECT 1 FROM dbo.ImportedMenuSchedule WHERE HouseholdId IS NULL) OR EXISTS(SELECT 1 FROM dbo.ImportedShoppingReferences WHERE HouseholdId IS NULL) OR EXISTS(SELECT 1 FROM dbo.ImportedWeeklyShoppingItems WHERE HouseholdId IS NULL) OR EXISTS(SELECT 1 FROM dbo.DishSourceCompositions WHERE HouseholdId IS NULL) OR EXISTS(SELECT 1 FROM dbo.IngredientPriceHistory WHERE HouseholdId IS NULL)
        THROW 57012, 'An import child row has no verified household; transaction rolled back.', 1;

    ALTER TABLE dbo.SourceImportBatches ALTER COLUMN HouseholdId int NOT NULL;
    ALTER TABLE dbo.ImportedMenuSchedule ALTER COLUMN HouseholdId int NOT NULL;
    ALTER TABLE dbo.ImportedShoppingReferences ALTER COLUMN HouseholdId int NOT NULL;
    ALTER TABLE dbo.ImportedWeeklyShoppingItems ALTER COLUMN HouseholdId int NOT NULL;
    ALTER TABLE dbo.DishSourceCompositions ALTER COLUMN HouseholdId int NOT NULL;
    ALTER TABLE dbo.IngredientPriceHistory ALTER COLUMN HouseholdId int NOT NULL;

    /* Remove only obsolete single-column batch FKs. */
    DECLARE @drop nvarchar(max)=N'';
    SELECT @drop += N'ALTER TABLE '+QUOTENAME(OBJECT_SCHEMA_NAME(fk.parent_object_id))+N'.'+QUOTENAME(OBJECT_NAME(fk.parent_object_id))+N' DROP CONSTRAINT '+QUOTENAME(fk.name)+N';'
    FROM sys.foreign_keys fk
    WHERE ((fk.referenced_object_id=OBJECT_ID(N'dbo.SourceImportBatches')
      AND OBJECT_NAME(fk.parent_object_id) IN (N'ImportedMenuSchedule',N'ImportedShoppingReferences',N'ImportedWeeklyShoppingItems',N'DishSourceCompositions',N'IngredientPriceHistory'))
      OR (fk.referenced_object_id=OBJECT_ID(N'dbo.Dishes') AND OBJECT_NAME(fk.parent_object_id)=N'DishSourceCompositions')
      OR (fk.referenced_object_id=OBJECT_ID(N'dbo.IngredientCatalog') AND OBJECT_NAME(fk.parent_object_id)=N'IngredientPriceHistory'))
      AND NOT EXISTS (SELECT 1 FROM sys.foreign_key_columns fkc WHERE fkc.constraint_object_id=fk.object_id AND COL_NAME(fkc.parent_object_id,fkc.parent_column_id)=N'HouseholdId');
    IF @drop<>N'' EXEC sys.sp_executesql @drop;

    /* Drop the empty obsolete shadow column only after checking dependent metadata. */
    IF COL_LENGTH(N'dbo.IngredientPriceHistory',N'BatchId') IS NOT NULL
    BEGIN
        DECLARE @deps nvarchar(max)=N'';
        SELECT @deps += N'ALTER TABLE dbo.IngredientPriceHistory DROP CONSTRAINT '+QUOTENAME(fk.name)+N';'
        FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id=fk.object_id
        WHERE fkc.parent_object_id=OBJECT_ID(N'dbo.IngredientPriceHistory') AND COL_NAME(fkc.parent_object_id,fkc.parent_column_id)=N'BatchId';
        SELECT @deps += CASE WHEN i.is_unique=1 AND i.is_primary_key=0 AND i.is_unique_constraint=1
            THEN N'ALTER TABLE dbo.IngredientPriceHistory DROP CONSTRAINT '+QUOTENAME(i.name)+N';'
            ELSE N'DROP INDEX '+QUOTENAME(i.name)+N' ON dbo.IngredientPriceHistory;' END
        FROM sys.indexes i JOIN sys.index_columns ic ON ic.object_id=i.object_id AND ic.index_id=i.index_id
        JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id
        WHERE i.object_id=OBJECT_ID(N'dbo.IngredientPriceHistory') AND c.name=N'BatchId' AND i.is_primary_key=0 AND i.is_unique_constraint IN (0,1);
        SELECT @deps += N'ALTER TABLE dbo.IngredientPriceHistory DROP CONSTRAINT '+QUOTENAME(dc.name)+N';'
        FROM sys.default_constraints dc JOIN sys.columns c ON c.object_id=dc.parent_object_id AND c.column_id=dc.parent_column_id
        WHERE dc.parent_object_id=OBJECT_ID(N'dbo.IngredientPriceHistory') AND c.name=N'BatchId';
        IF @deps<>N'' EXEC sys.sp_executesql @deps;
        ALTER TABLE dbo.IngredientPriceHistory DROP COLUMN BatchId;
    END;

    /* Replace legacy global file/hash uniqueness with tenant-scoped uniqueness. */
    DECLARE @oldUnique nvarchar(max)=N'';
    SELECT @oldUnique += CASE WHEN i.is_unique_constraint=1
        THEN N'ALTER TABLE dbo.SourceImportBatches DROP CONSTRAINT '+QUOTENAME(i.name)+N';'
        ELSE N'DROP INDEX '+QUOTENAME(i.name)+N' ON dbo.SourceImportBatches;' END
    FROM sys.indexes i
    WHERE i.object_id=OBJECT_ID(N'dbo.SourceImportBatches') AND i.is_unique=1 AND i.is_primary_key=0
      AND (SELECT COUNT(*) FROM sys.index_columns ic WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal>0)=2
      AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal=1 AND c.name=N'SourceFile')
      AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal=2 AND c.name=N'SourceHash');
    IF @oldUnique<>N'' EXEC sys.sp_executesql @oldUnique;

    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.SourceImportBatches') AND name=N'UQ_SourceImportBatches_Id_Household') ALTER TABLE dbo.SourceImportBatches ADD CONSTRAINT UQ_SourceImportBatches_Id_Household UNIQUE(Id,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.Dishes') AND name=N'UQ_Dishes_Id_Household') ALTER TABLE dbo.Dishes ADD CONSTRAINT UQ_Dishes_Id_Household UNIQUE(Id,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.IngredientCatalog') AND name=N'UQ_IngredientCatalog_Id_Household') ALTER TABLE dbo.IngredientCatalog ADD CONSTRAINT UQ_IngredientCatalog_Id_Household UNIQUE(Id,HouseholdId);
    IF EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.SourceImportBatches') AND name=N'UQ_SourceImportBatches_Household_File_Hash' AND has_filter=1) DROP INDEX UQ_SourceImportBatches_Household_File_Hash ON dbo.SourceImportBatches;
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.SourceImportBatches') AND name=N'UQ_SourceImportBatches_Household_File_Hash') CREATE UNIQUE INDEX UQ_SourceImportBatches_Household_File_Hash ON dbo.SourceImportBatches(HouseholdId,SourceFile,SourceHash);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.SourceImportBatches') AND name=N'IX_SourceImportBatches_HouseholdId') CREATE INDEX IX_SourceImportBatches_HouseholdId ON dbo.SourceImportBatches(HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.ImportedMenuSchedule') AND name=N'IX_ImportedMenuSchedule_BatchId_HouseholdId') CREATE INDEX IX_ImportedMenuSchedule_BatchId_HouseholdId ON dbo.ImportedMenuSchedule(BatchId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.ImportedShoppingReferences') AND name=N'IX_ImportedShoppingReferences_BatchId_HouseholdId') CREATE INDEX IX_ImportedShoppingReferences_BatchId_HouseholdId ON dbo.ImportedShoppingReferences(BatchId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.ImportedWeeklyShoppingItems') AND name=N'IX_ImportedWeeklyShoppingItems_BatchId_HouseholdId') CREATE INDEX IX_ImportedWeeklyShoppingItems_BatchId_HouseholdId ON dbo.ImportedWeeklyShoppingItems(BatchId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.DishSourceCompositions') AND name=N'IX_DishSourceCompositions_BatchId_HouseholdId') CREATE INDEX IX_DishSourceCompositions_BatchId_HouseholdId ON dbo.DishSourceCompositions(BatchId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.DishSourceCompositions') AND name=N'IX_DishSourceCompositions_DishId_HouseholdId') CREATE INDEX IX_DishSourceCompositions_DishId_HouseholdId ON dbo.DishSourceCompositions(DishId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.IngredientPriceHistory') AND name=N'IX_IngredientPriceHistory_SourceBatchId_HouseholdId') CREATE INDEX IX_IngredientPriceHistory_SourceBatchId_HouseholdId ON dbo.IngredientPriceHistory(SourceBatchId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.IngredientPriceHistory') AND name=N'IX_IngredientPriceHistory_IngredientId_HouseholdId') CREATE INDEX IX_IngredientPriceHistory_IngredientId_HouseholdId ON dbo.IngredientPriceHistory(IngredientId,HouseholdId);

    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_SourceImportBatches_Households') ALTER TABLE dbo.SourceImportBatches WITH CHECK ADD CONSTRAINT FK_SourceImportBatches_Households FOREIGN KEY(HouseholdId) REFERENCES dbo.Households(Id) ON DELETE NO ACTION;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_ImportedMenuSchedule_Batch_Tenant') ALTER TABLE dbo.ImportedMenuSchedule WITH CHECK ADD CONSTRAINT FK_ImportedMenuSchedule_Batch_Tenant FOREIGN KEY(BatchId,HouseholdId) REFERENCES dbo.SourceImportBatches(Id,HouseholdId) ON DELETE CASCADE;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_ImportedShoppingReferences_Batch_Tenant') ALTER TABLE dbo.ImportedShoppingReferences WITH CHECK ADD CONSTRAINT FK_ImportedShoppingReferences_Batch_Tenant FOREIGN KEY(BatchId,HouseholdId) REFERENCES dbo.SourceImportBatches(Id,HouseholdId) ON DELETE CASCADE;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_ImportedWeeklyShoppingItems_Batch_Tenant') ALTER TABLE dbo.ImportedWeeklyShoppingItems WITH CHECK ADD CONSTRAINT FK_ImportedWeeklyShoppingItems_Batch_Tenant FOREIGN KEY(BatchId,HouseholdId) REFERENCES dbo.SourceImportBatches(Id,HouseholdId) ON DELETE CASCADE;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_DishSourceCompositions_Batch_Tenant') ALTER TABLE dbo.DishSourceCompositions WITH CHECK ADD CONSTRAINT FK_DishSourceCompositions_Batch_Tenant FOREIGN KEY(BatchId,HouseholdId) REFERENCES dbo.SourceImportBatches(Id,HouseholdId) ON DELETE NO ACTION;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_DishSourceCompositions_Dish_Tenant') ALTER TABLE dbo.DishSourceCompositions WITH CHECK ADD CONSTRAINT FK_DishSourceCompositions_Dish_Tenant FOREIGN KEY(DishId,HouseholdId) REFERENCES dbo.Dishes(Id,HouseholdId) ON DELETE CASCADE;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_IngredientPriceHistory_Batch_Tenant') ALTER TABLE dbo.IngredientPriceHistory WITH CHECK ADD CONSTRAINT FK_IngredientPriceHistory_Batch_Tenant FOREIGN KEY(SourceBatchId,HouseholdId) REFERENCES dbo.SourceImportBatches(Id,HouseholdId) ON DELETE NO ACTION;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_IngredientPriceHistory_Ingredient_Tenant') ALTER TABLE dbo.IngredientPriceHistory WITH CHECK ADD CONSTRAINT FK_IngredientPriceHistory_Ingredient_Tenant FOREIGN KEY(IngredientId,HouseholdId) REFERENCES dbo.IngredientCatalog(Id,HouseholdId) ON DELETE CASCADE;
    EXEC sys.sp_executesql N'CREATE OR ALTER TRIGGER dbo.TR_SourceImportBatches_HouseholdImmutable ON dbo.SourceImportBatches AFTER UPDATE AS
    BEGIN
        SET NOCOUNT ON;
        IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.Id=i.Id WHERE i.HouseholdId<>d.HouseholdId)
        BEGIN
            RAISERROR(N''A SourceImportBatch cannot change its owning household.'',16,1);
            RETURN;
        END;
    END;';
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

/* Postconditions; if these fail, the transaction itself has already succeeded,
   so treat the result as a deployment verification failure. */
SELECT DB_NAME() AS DatabaseName, OBJECT_NAME(fkc.parent_object_id) AS ChildTable,
       fk.name AS ForeignKeyName, COL_NAME(fkc.parent_object_id,fkc.parent_column_id) AS ChildColumn,
       OBJECT_NAME(fkc.referenced_object_id) AS ParentTable, COL_NAME(fkc.referenced_object_id,fkc.referenced_column_id) AS ParentColumn,
       fk.is_disabled AS IsDisabled, fk.is_not_trusted AS IsUntrusted
FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id=fk.object_id
WHERE fk.name IN (N'FK_SourceImportBatches_Households',N'FK_ImportedMenuSchedule_Batch_Tenant',N'FK_ImportedShoppingReferences_Batch_Tenant',N'FK_ImportedWeeklyShoppingItems_Batch_Tenant',N'FK_DishSourceCompositions_Batch_Tenant',N'FK_DishSourceCompositions_Dish_Tenant',N'FK_IngredientPriceHistory_Batch_Tenant',N'FK_IngredientPriceHistory_Ingredient_Tenant')
ORDER BY fk.name,fkc.constraint_column_id;
IF COL_LENGTH(N'dbo.IngredientPriceHistory',N'BatchId') IS NOT NULL THROW 57013, 'Postcondition failed: shadow BatchId still exists.', 1;
