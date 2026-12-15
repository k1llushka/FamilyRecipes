/*
    Tenant-scoped user preferences.
    Apply only to an explicitly selected database after reviewing the preflight
    output. This release-candidate test script intentionally refuses all but
    the isolated test database.
*/
IF DB_NAME() <> N'FamilyRecipes_TenantTests_FK'
    THROW 58900, '009 is restricted to FamilyRecipes_TenantTests_FK. No changes made.', 1;
SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'dbo.AppSettings',N'U') IS NULL
        THROW 58901, 'dbo.AppSettings is missing; 009 stopped without changes.', 1;
    IF COL_LENGTH(N'dbo.AppSettings',N'HouseholdId') IS NULL
        THROW 58902, 'AppSettings.HouseholdId is missing; apply the reviewed tenant schema first.', 1;

    IF EXISTS(SELECT 1 FROM dbo.AppSettings WHERE HouseholdId IS NULL OR HouseholdId<=0)
    BEGIN
        SELECT [Key], HouseholdId, N'HouseholdId is NULL or non-positive; ownership is unresolved.' AS BlockingReason
        FROM dbo.AppSettings WHERE HouseholdId IS NULL OR HouseholdId<=0;
        THROW 58903, 'AppSettings contains unresolved tenant ownership. No rows were assigned or changed.', 1;
    END;

    IF EXISTS(SELECT 1 FROM dbo.AppSettings s LEFT JOIN dbo.Households h ON h.Id=s.HouseholdId WHERE h.Id IS NULL)
        THROW 58904, 'AppSettings contains an unknown HouseholdId; no changes made.', 1;

    IF EXISTS(SELECT 1 FROM dbo.AppSettings GROUP BY HouseholdId,[Key] HAVING COUNT_BIG(*)>1)
        THROW 58905, 'Duplicate household setting keys block the composite primary key.', 1;

    IF EXISTS(SELECT 1 FROM dbo.BudgetSettings GROUP BY HouseholdId HAVING COUNT_BIG(*)>1)
        THROW 58906, 'Multiple budget rows exist for a household; resolve before applying 009.', 1;
    IF EXISTS(SELECT 1 FROM dbo.NutritionSettings GROUP BY HouseholdId HAVING COUNT_BIG(*)>1)
        THROW 58907, 'Multiple nutrition rows exist for a household; resolve before applying 009.', 1;

    IF OBJECT_ID(N'dbo.HouseholdMenuGenerationRules',N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.HouseholdMenuGenerationRules
        (
            Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_HouseholdMenuGenerationRules PRIMARY KEY,
            HouseholdId int NOT NULL,
            MealTypeId int NOT NULL,
            PreparationDurationDays int NOT NULL,
            MaxMonthlyOccurrences int NOT NULL,
            IsActive bit NOT NULL CONSTRAINT DF_HouseholdMenuGenerationRules_IsActive DEFAULT(1),
            UpdatedAt datetime2 NOT NULL CONSTRAINT DF_HouseholdMenuGenerationRules_UpdatedAt DEFAULT(SYSUTCDATETIME()),
            CONSTRAINT UQ_HouseholdMenuGenerationRules_Household_MealType UNIQUE(HouseholdId,MealTypeId),
            CONSTRAINT CK_HouseholdMenuGenerationRules_Duration CHECK(PreparationDurationDays BETWEEN 1 AND 31),
            CONSTRAINT CK_HouseholdMenuGenerationRules_MonthlyLimit CHECK(MaxMonthlyOccurrences BETWEEN 1 AND 31),
            CONSTRAINT FK_HouseholdMenuGenerationRules_Households FOREIGN KEY(HouseholdId) REFERENCES dbo.Households(Id),
            CONSTRAINT FK_HouseholdMenuGenerationRules_MealTypes FOREIGN KEY(MealTypeId) REFERENCES dbo.MealTypes(Id)
        );
        CREATE INDEX IX_HouseholdMenuGenerationRules_MealType ON dbo.HouseholdMenuGenerationRules(MealTypeId);
    END;

    IF EXISTS
    (
        SELECT 1 FROM sys.key_constraints pk
        WHERE pk.parent_object_id=OBJECT_ID(N'dbo.AppSettings') AND pk.type=N'PK'
          AND NOT
          (
              (SELECT COUNT(*) FROM sys.index_columns ic WHERE ic.object_id=pk.parent_object_id AND ic.index_id=pk.unique_index_id AND ic.key_ordinal>0)=2
              AND EXISTS(SELECT 1 FROM sys.index_columns ic WHERE ic.object_id=pk.parent_object_id AND ic.index_id=pk.unique_index_id AND ic.key_ordinal=1 AND COL_NAME(ic.object_id,ic.column_id)=N'HouseholdId')
              AND EXISTS(SELECT 1 FROM sys.index_columns ic WHERE ic.object_id=pk.parent_object_id AND ic.index_id=pk.unique_index_id AND ic.key_ordinal=2 AND COL_NAME(ic.object_id,ic.column_id)=N'Key')
          )
    )
    BEGIN
        IF EXISTS(SELECT 1 FROM sys.foreign_keys WHERE referenced_object_id=OBJECT_ID(N'dbo.AppSettings'))
            THROW 58908, 'A foreign key references the current AppSettings primary key; manual review is required.', 1;
        DECLARE @oldPk sysname=(SELECT TOP(1) name FROM sys.key_constraints WHERE parent_object_id=OBJECT_ID(N'dbo.AppSettings') AND type=N'PK');
        IF @oldPk IS NOT NULL
        BEGIN
            DECLARE @dropPkSql nvarchar(max)=N'ALTER TABLE dbo.AppSettings DROP CONSTRAINT '+QUOTENAME(@oldPk)+N';';
            EXEC sys.sp_executesql @dropPkSql;
        END;
    END;

    IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'dbo.AppSettings') AND name=N'HouseholdId' AND is_nullable=1)
        ALTER TABLE dbo.AppSettings ALTER COLUMN HouseholdId int NOT NULL;

    IF NOT EXISTS
    (
        SELECT 1 FROM sys.key_constraints pk
        WHERE pk.parent_object_id=OBJECT_ID(N'dbo.AppSettings') AND pk.type=N'PK'
          AND (SELECT COUNT(*) FROM sys.index_columns ic WHERE ic.object_id=pk.parent_object_id AND ic.index_id=pk.unique_index_id AND ic.key_ordinal>0)=2
          AND EXISTS(SELECT 1 FROM sys.index_columns ic WHERE ic.object_id=pk.parent_object_id AND ic.index_id=pk.unique_index_id AND ic.key_ordinal=1 AND COL_NAME(ic.object_id,ic.column_id)=N'HouseholdId')
          AND EXISTS(SELECT 1 FROM sys.index_columns ic WHERE ic.object_id=pk.parent_object_id AND ic.index_id=pk.unique_index_id AND ic.key_ordinal=2 AND COL_NAME(ic.object_id,ic.column_id)=N'Key')
    )
        ALTER TABLE dbo.AppSettings ADD CONSTRAINT PK_AppSettings_Household_Key PRIMARY KEY CLUSTERED(HouseholdId,[Key]);

    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.BudgetSettings') AND name=N'UX_BudgetSettings_Household')
        CREATE UNIQUE INDEX UX_BudgetSettings_Household ON dbo.BudgetSettings(HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.NutritionSettings') AND name=N'UX_NutritionSettings_Household')
        CREATE UNIQUE INDEX UX_NutritionSettings_Household ON dbo.NutritionSettings(HouseholdId);

    EXEC sys.sp_executesql N'CREATE OR ALTER TRIGGER dbo.TR_AppSettings_HouseholdImmutable ON dbo.AppSettings AFTER UPDATE AS BEGIN SET NOCOUNT ON; IF UPDATE(HouseholdId) BEGIN RAISERROR(N''Tenant ownership is immutable.'',16,1); RETURN; END; END;';
    EXEC sys.sp_executesql N'CREATE OR ALTER TRIGGER dbo.TR_HouseholdMenuGenerationRules_HouseholdImmutable ON dbo.HouseholdMenuGenerationRules AFTER UPDATE AS BEGIN SET NOCOUNT ON; IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.Id=i.Id WHERE i.HouseholdId<>d.HouseholdId) BEGIN RAISERROR(N''Tenant ownership is immutable.'',16,1); RETURN; END; END;';

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT DB_NAME() AS DatabaseName,OBJECT_ID(N'dbo.HouseholdMenuGenerationRules',N'U') AS HouseholdRulesTableId;
SELECT name,is_disabled,is_not_trusted FROM sys.foreign_keys WHERE parent_object_id=OBJECT_ID(N'dbo.HouseholdMenuGenerationRules');
