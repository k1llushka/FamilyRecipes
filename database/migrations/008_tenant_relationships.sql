/*
  008: finish tenant constraints for the non-import relations in the matrix.
  SQLCMD script; only test DB. Recipe rows with HouseholdId=0 are legacy data.
  Their child rows remain untouched with HouseholdId=NULL and are invisible to
  tenant-filtered child queries. No ownership is inferred for those records.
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
IF DB_NAME()<>N'FamilyRecipes_TenantTests_FK' THROW 58001,'008 may only run in FamilyRecipes_TenantTests_FK.',1;

/* Tenant roots (Recipes may contain the documented unowned legacy rows). */
IF EXISTS(SELECT 1 FROM dbo.FamilyMembers WHERE HouseholdId IS NULL OR HouseholdId<=0)
 OR EXISTS(SELECT 1 FROM dbo.Dishes WHERE HouseholdId IS NULL OR HouseholdId<=0)
 OR EXISTS(SELECT 1 FROM dbo.IngredientCatalog WHERE HouseholdId IS NULL OR HouseholdId<=0)
 OR EXISTS(SELECT 1 FROM dbo.MenuPlans WHERE HouseholdId IS NULL OR HouseholdId<=0)
 OR EXISTS(SELECT 1 FROM dbo.PantryItems WHERE HouseholdId IS NULL OR HouseholdId<=0)
 OR EXISTS(SELECT 1 FROM dbo.PlanningShoppingLists WHERE HouseholdId IS NULL OR HouseholdId<=0)
 OR EXISTS(SELECT 1 FROM dbo.BudgetSettings WHERE HouseholdId IS NULL OR HouseholdId<=0)
 OR EXISTS(SELECT 1 FROM dbo.NutritionSettings WHERE HouseholdId IS NULL OR HouseholdId<=0)
 OR EXISTS(SELECT 1 FROM dbo.ShoppingLists WHERE HouseholdId IS NULL OR HouseholdId<=0)
 OR EXISTS(SELECT 1 FROM dbo.AppSettings WHERE HouseholdId IS NULL OR HouseholdId<=0)
 THROW 58002,'A tenant root has NULL/zero HouseholdId; 008 stopped without changes.',1;
IF EXISTS(SELECT 1 FROM dbo.FamilyMembers x LEFT JOIN dbo.Households h ON h.Id=x.HouseholdId WHERE h.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.Dishes x LEFT JOIN dbo.Households h ON h.Id=x.HouseholdId WHERE h.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.IngredientCatalog x LEFT JOIN dbo.Households h ON h.Id=x.HouseholdId WHERE h.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.MenuPlans x LEFT JOIN dbo.Households h ON h.Id=x.HouseholdId WHERE h.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.PantryItems x LEFT JOIN dbo.Households h ON h.Id=x.HouseholdId WHERE h.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.PlanningShoppingLists x LEFT JOIN dbo.Households h ON h.Id=x.HouseholdId WHERE h.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.BudgetSettings x LEFT JOIN dbo.Households h ON h.Id=x.HouseholdId WHERE h.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.NutritionSettings x LEFT JOIN dbo.Households h ON h.Id=x.HouseholdId WHERE h.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.ShoppingLists x LEFT JOIN dbo.Households h ON h.Id=x.HouseholdId WHERE h.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.AppSettings x LEFT JOIN dbo.Households h ON h.Id=x.HouseholdId WHERE h.Id IS NULL)
 THROW 58003,'A tenant root points to a missing Household; 008 stopped without changes.',1;

/* Diagnostic only: preserve orphaned legacy Recipes and their children. */
SELECT r.Id,
       (SELECT COUNT(*) FROM dbo.RecipeIngredients ri WHERE ri.RecipeId=r.Id) IngredientRows,
       (SELECT COUNT(*) FROM dbo.RecipeSteps rs WHERE rs.RecipeId=r.Id) StepRows,
       N'HouseholdId=0: retained; child tenant scope remains NULL' AS Disposition
FROM dbo.Recipes r WHERE r.HouseholdId=0 ORDER BY r.Id;

/* Existing relationship preflight. */
IF EXISTS(SELECT 1 FROM dbo.DishIngredients x LEFT JOIN dbo.Dishes p ON p.Id=x.DishId WHERE p.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.DishIngredients x LEFT JOIN dbo.IngredientCatalog p ON p.Id=x.IngredientId WHERE p.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.DishSteps x LEFT JOIN dbo.Dishes p ON p.Id=x.DishId WHERE p.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.FamilyMemberPortions x LEFT JOIN dbo.FamilyMembers p ON p.Id=x.FamilyMemberId WHERE p.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.FamilyMemberDishPortions x LEFT JOIN dbo.FamilyMembers p ON p.Id=x.FamilyMemberId WHERE p.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.FamilyMemberDishPortions x LEFT JOIN dbo.Dishes p ON p.Id=x.DishId WHERE p.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.MenuEntries x LEFT JOIN dbo.MenuPlans p ON p.Id=x.MenuPlanId WHERE p.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.MenuEntries x LEFT JOIN dbo.Dishes p ON p.Id=x.DishId WHERE p.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.MenuEntryMemberPortions x LEFT JOIN dbo.MenuEntries p ON p.Id=x.MenuEntryId WHERE p.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.MenuEntryMemberPortions x LEFT JOIN dbo.FamilyMembers p ON p.Id=x.FamilyMemberId WHERE p.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.PlanningShoppingListItems x LEFT JOIN dbo.PlanningShoppingLists p ON p.Id=x.ShoppingListId WHERE p.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.PlanningShoppingListItems x LEFT JOIN dbo.IngredientCatalog p ON p.Id=x.IngredientId WHERE p.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.ShoppingItems x LEFT JOIN dbo.ShoppingLists p ON p.ListID=x.ListID WHERE p.ListID IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.RecipeIngredients x LEFT JOIN dbo.Recipes p ON p.Id=x.RecipeId WHERE p.Id IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.RecipeIngredients x LEFT JOIN dbo.Ingredients p ON p.IngredientID=x.IngredientId WHERE p.IngredientID IS NULL)
 OR EXISTS(SELECT 1 FROM dbo.RecipeSteps x LEFT JOIN dbo.Recipes p ON p.Id=x.RecipeId WHERE p.Id IS NULL)
 THROW 58004,'An existing relationship is orphaned; 008 stopped without changes.',1;

BEGIN TRANSACTION;
/* Columns added in this batch; the next SQLCMD batch compiles after they exist. */
IF COL_LENGTH(N'dbo.DishIngredients',N'HouseholdId') IS NULL ALTER TABLE dbo.DishIngredients ADD HouseholdId int NULL;
IF COL_LENGTH(N'dbo.DishSteps',N'HouseholdId') IS NULL ALTER TABLE dbo.DishSteps ADD HouseholdId int NULL;
IF COL_LENGTH(N'dbo.FamilyMemberPortions',N'HouseholdId') IS NULL ALTER TABLE dbo.FamilyMemberPortions ADD HouseholdId int NULL;
IF COL_LENGTH(N'dbo.FamilyMemberDishPortions',N'HouseholdId') IS NULL ALTER TABLE dbo.FamilyMemberDishPortions ADD HouseholdId int NULL;
IF COL_LENGTH(N'dbo.MenuEntries',N'HouseholdId') IS NULL ALTER TABLE dbo.MenuEntries ADD HouseholdId int NULL;
IF COL_LENGTH(N'dbo.MenuEntryMemberPortions',N'HouseholdId') IS NULL ALTER TABLE dbo.MenuEntryMemberPortions ADD HouseholdId int NULL;
IF COL_LENGTH(N'dbo.PlanningShoppingListItems',N'HouseholdId') IS NULL ALTER TABLE dbo.PlanningShoppingListItems ADD HouseholdId int NULL;
IF COL_LENGTH(N'dbo.ShoppingItems',N'HouseholdId') IS NULL ALTER TABLE dbo.ShoppingItems ADD HouseholdId int NULL;
IF COL_LENGTH(N'dbo.RecipeIngredients',N'HouseholdId') IS NULL ALTER TABLE dbo.RecipeIngredients ADD HouseholdId int NULL;
IF COL_LENGTH(N'dbo.RecipeSteps',N'HouseholdId') IS NULL ALTER TABLE dbo.RecipeSteps ADD HouseholdId int NULL;
GO
BEGIN TRY
    /* Fill tenant columns only from a valid, known parent. Legacy recipe children
       are intentionally skipped and remain NULL. */
    UPDATE c SET HouseholdId=p.HouseholdId FROM dbo.DishIngredients c JOIN dbo.Dishes p ON p.Id=c.DishId WHERE c.HouseholdId IS NULL;
    UPDATE c SET HouseholdId=p.HouseholdId FROM dbo.DishSteps c JOIN dbo.Dishes p ON p.Id=c.DishId WHERE c.HouseholdId IS NULL;
    UPDATE c SET HouseholdId=p.HouseholdId FROM dbo.FamilyMemberPortions c JOIN dbo.FamilyMembers p ON p.Id=c.FamilyMemberId WHERE c.HouseholdId IS NULL;
    UPDATE c SET HouseholdId=p.HouseholdId FROM dbo.FamilyMemberDishPortions c JOIN dbo.FamilyMembers p ON p.Id=c.FamilyMemberId WHERE c.HouseholdId IS NULL;
    UPDATE c SET HouseholdId=p.HouseholdId FROM dbo.MenuEntries c JOIN dbo.MenuPlans p ON p.Id=c.MenuPlanId WHERE c.HouseholdId IS NULL;
    UPDATE c SET HouseholdId=p.HouseholdId FROM dbo.MenuEntryMemberPortions c JOIN dbo.MenuEntries p ON p.Id=c.MenuEntryId WHERE c.HouseholdId IS NULL;
    UPDATE c SET HouseholdId=p.HouseholdId FROM dbo.PlanningShoppingListItems c JOIN dbo.PlanningShoppingLists p ON p.Id=c.ShoppingListId WHERE c.HouseholdId IS NULL;
    UPDATE c SET HouseholdId=p.HouseholdId FROM dbo.ShoppingItems c JOIN dbo.ShoppingLists p ON p.ListID=c.ListID WHERE c.HouseholdId IS NULL;
    UPDATE c SET HouseholdId=p.HouseholdId FROM dbo.RecipeIngredients c JOIN dbo.Recipes p ON p.Id=c.RecipeId WHERE c.HouseholdId IS NULL AND p.HouseholdId>0;
    UPDATE c SET HouseholdId=p.HouseholdId FROM dbo.RecipeSteps c JOIN dbo.Recipes p ON p.Id=c.RecipeId WHERE c.HouseholdId IS NULL AND p.HouseholdId>0;

    IF EXISTS(SELECT 1 FROM dbo.DishIngredients c JOIN dbo.Dishes d ON d.Id=c.DishId JOIN dbo.IngredientCatalog i ON i.Id=c.IngredientId WHERE d.HouseholdId<>i.HouseholdId OR c.HouseholdId<>d.HouseholdId)
       OR EXISTS(SELECT 1 FROM dbo.DishSteps c JOIN dbo.Dishes p ON p.Id=c.DishId WHERE c.HouseholdId<>p.HouseholdId)
       OR EXISTS(SELECT 1 FROM dbo.FamilyMemberPortions c JOIN dbo.FamilyMembers p ON p.Id=c.FamilyMemberId WHERE c.HouseholdId<>p.HouseholdId)
       OR EXISTS(SELECT 1 FROM dbo.FamilyMemberDishPortions c JOIN dbo.FamilyMembers m ON m.Id=c.FamilyMemberId JOIN dbo.Dishes d ON d.Id=c.DishId WHERE m.HouseholdId<>d.HouseholdId OR c.HouseholdId<>m.HouseholdId)
       OR EXISTS(SELECT 1 FROM dbo.MenuEntries c JOIN dbo.MenuPlans p ON p.Id=c.MenuPlanId JOIN dbo.Dishes d ON d.Id=c.DishId WHERE p.HouseholdId<>d.HouseholdId OR c.HouseholdId<>p.HouseholdId)
       OR EXISTS(SELECT 1 FROM dbo.MenuEntryMemberPortions c JOIN dbo.MenuEntries e ON e.Id=c.MenuEntryId JOIN dbo.FamilyMembers m ON m.Id=c.FamilyMemberId WHERE e.HouseholdId<>m.HouseholdId OR c.HouseholdId<>e.HouseholdId)
       OR EXISTS(SELECT 1 FROM dbo.PlanningShoppingListItems c JOIN dbo.PlanningShoppingLists l ON l.Id=c.ShoppingListId JOIN dbo.IngredientCatalog i ON i.Id=c.IngredientId WHERE l.HouseholdId<>i.HouseholdId OR c.HouseholdId<>l.HouseholdId)
       OR EXISTS(SELECT 1 FROM dbo.ShoppingItems c JOIN dbo.ShoppingLists l ON l.ListID=c.ListID WHERE c.HouseholdId<>l.HouseholdId)
       OR EXISTS(SELECT 1 FROM dbo.RecipeIngredients c JOIN dbo.Recipes r ON r.Id=c.RecipeId WHERE (r.HouseholdId>0 AND c.HouseholdId<>r.HouseholdId) OR (r.HouseholdId=0 AND c.HouseholdId IS NOT NULL))
       OR EXISTS(SELECT 1 FROM dbo.RecipeSteps c JOIN dbo.Recipes r ON r.Id=c.RecipeId WHERE (r.HouseholdId>0 AND c.HouseholdId<>r.HouseholdId) OR (r.HouseholdId=0 AND c.HouseholdId IS NOT NULL))
       THROW 58005,'Cross-household or unresolved child relationship found; 008 transaction rolled back.',1;

    IF EXISTS(SELECT 1 FROM dbo.DishIngredients WHERE HouseholdId IS NULL) OR EXISTS(SELECT 1 FROM dbo.DishSteps WHERE HouseholdId IS NULL)
       OR EXISTS(SELECT 1 FROM dbo.FamilyMemberPortions WHERE HouseholdId IS NULL) OR EXISTS(SELECT 1 FROM dbo.FamilyMemberDishPortions WHERE HouseholdId IS NULL)
       OR EXISTS(SELECT 1 FROM dbo.MenuEntries WHERE HouseholdId IS NULL) OR EXISTS(SELECT 1 FROM dbo.MenuEntryMemberPortions WHERE HouseholdId IS NULL)
       OR EXISTS(SELECT 1 FROM dbo.PlanningShoppingListItems WHERE HouseholdId IS NULL) OR EXISTS(SELECT 1 FROM dbo.ShoppingItems WHERE HouseholdId IS NULL)
       THROW 58006,'A non-legacy tenant child cannot be assigned from its parent; 008 transaction rolled back.',1;

    ALTER TABLE dbo.DishIngredients ALTER COLUMN HouseholdId int NOT NULL;
    ALTER TABLE dbo.DishSteps ALTER COLUMN HouseholdId int NOT NULL;
    ALTER TABLE dbo.FamilyMemberPortions ALTER COLUMN HouseholdId int NOT NULL;
    ALTER TABLE dbo.FamilyMemberDishPortions ALTER COLUMN HouseholdId int NOT NULL;
    ALTER TABLE dbo.MenuEntries ALTER COLUMN HouseholdId int NOT NULL;
    ALTER TABLE dbo.MenuEntryMemberPortions ALTER COLUMN HouseholdId int NOT NULL;
    ALTER TABLE dbo.PlanningShoppingListItems ALTER COLUMN HouseholdId int NOT NULL;
    ALTER TABLE dbo.ShoppingItems ALTER COLUMN HouseholdId int NOT NULL;
    /* Recipe child HouseholdId remains nullable solely for preserved HouseholdId=0 legacy rows. */

    /* Remove old single-column tenant-parent FKs so the composite constraints replace them. */
    DECLARE @drop nvarchar(max)=N'';
    SELECT @drop+=N'ALTER TABLE '+QUOTENAME(OBJECT_SCHEMA_NAME(fk.parent_object_id))+N'.'+QUOTENAME(OBJECT_NAME(fk.parent_object_id))+N' DROP CONSTRAINT '+QUOTENAME(fk.name)+N';'
    FROM sys.foreign_keys fk
    WHERE ((fk.parent_object_id=OBJECT_ID(N'dbo.DishIngredients') AND fk.referenced_object_id IN(OBJECT_ID(N'dbo.Dishes'),OBJECT_ID(N'dbo.IngredientCatalog')))
      OR (fk.parent_object_id=OBJECT_ID(N'dbo.DishSteps') AND fk.referenced_object_id=OBJECT_ID(N'dbo.Dishes'))
      OR (fk.parent_object_id=OBJECT_ID(N'dbo.FamilyMemberPortions') AND fk.referenced_object_id=OBJECT_ID(N'dbo.FamilyMembers'))
      OR (fk.parent_object_id=OBJECT_ID(N'dbo.FamilyMemberDishPortions') AND fk.referenced_object_id IN(OBJECT_ID(N'dbo.FamilyMembers'),OBJECT_ID(N'dbo.Dishes')))
      OR (fk.parent_object_id=OBJECT_ID(N'dbo.MenuEntries') AND fk.referenced_object_id IN(OBJECT_ID(N'dbo.MenuPlans'),OBJECT_ID(N'dbo.Dishes')))
      OR (fk.parent_object_id=OBJECT_ID(N'dbo.MenuEntryMemberPortions') AND fk.referenced_object_id IN(OBJECT_ID(N'dbo.MenuEntries'),OBJECT_ID(N'dbo.FamilyMembers')))
      OR (fk.parent_object_id=OBJECT_ID(N'dbo.PlanningShoppingListItems') AND fk.referenced_object_id IN(OBJECT_ID(N'dbo.PlanningShoppingLists'),OBJECT_ID(N'dbo.IngredientCatalog')))
      OR (fk.parent_object_id=OBJECT_ID(N'dbo.ShoppingItems') AND fk.referenced_object_id=OBJECT_ID(N'dbo.ShoppingLists'))
      OR (fk.parent_object_id=OBJECT_ID(N'dbo.RecipeIngredients') AND fk.referenced_object_id=OBJECT_ID(N'dbo.Recipes'))
      OR (fk.parent_object_id=OBJECT_ID(N'dbo.RecipeSteps') AND fk.referenced_object_id=OBJECT_ID(N'dbo.Recipes'))
      OR (fk.parent_object_id=OBJECT_ID(N'dbo.PantryItems') AND fk.referenced_object_id=OBJECT_ID(N'dbo.IngredientCatalog'))
      OR (fk.parent_object_id=OBJECT_ID(N'dbo.PlanningShoppingLists') AND fk.referenced_object_id=OBJECT_ID(N'dbo.MenuPlans')))
      AND NOT EXISTS(SELECT 1 FROM sys.foreign_key_columns fkc WHERE fkc.constraint_object_id=fk.object_id AND COL_NAME(fkc.parent_object_id,fkc.parent_column_id)=N'HouseholdId');
    IF @drop<>N'' EXEC sys.sp_executesql @drop;

    /* Candidate keys needed by the composite FKs. */
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.FamilyMembers') AND name=N'UQ_FamilyMembers_Id_Household') ALTER TABLE dbo.FamilyMembers ADD CONSTRAINT UQ_FamilyMembers_Id_Household UNIQUE(Id,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.MenuPlans') AND name=N'UQ_MenuPlans_Id_Household') ALTER TABLE dbo.MenuPlans ADD CONSTRAINT UQ_MenuPlans_Id_Household UNIQUE(Id,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.PlanningShoppingLists') AND name=N'UQ_PlanningShoppingLists_Id_Household') ALTER TABLE dbo.PlanningShoppingLists ADD CONSTRAINT UQ_PlanningShoppingLists_Id_Household UNIQUE(Id,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.Recipes') AND name=N'UQ_Recipes_Id_Household') ALTER TABLE dbo.Recipes ADD CONSTRAINT UQ_Recipes_Id_Household UNIQUE(Id,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.ShoppingLists') AND name=N'UQ_ShoppingLists_ListID_Household') ALTER TABLE dbo.ShoppingLists ADD CONSTRAINT UQ_ShoppingLists_ListID_Household UNIQUE(ListID,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.MenuEntries') AND name=N'UQ_MenuEntries_Id_Household') ALTER TABLE dbo.MenuEntries ADD CONSTRAINT UQ_MenuEntries_Id_Household UNIQUE(Id,HouseholdId);

    /* Household root FKs (Recipes intentionally omitted because its two 0 rows are retained). */
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_FamilyMembers_Households_Tenant') ALTER TABLE dbo.FamilyMembers WITH CHECK ADD CONSTRAINT FK_FamilyMembers_Households_Tenant FOREIGN KEY(HouseholdId) REFERENCES dbo.Households(Id);
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_Dishes_Households_Tenant') ALTER TABLE dbo.Dishes WITH CHECK ADD CONSTRAINT FK_Dishes_Households_Tenant FOREIGN KEY(HouseholdId) REFERENCES dbo.Households(Id);
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_IngredientCatalog_Households_Tenant') ALTER TABLE dbo.IngredientCatalog WITH CHECK ADD CONSTRAINT FK_IngredientCatalog_Households_Tenant FOREIGN KEY(HouseholdId) REFERENCES dbo.Households(Id);
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_MenuPlans_Households_Tenant') ALTER TABLE dbo.MenuPlans WITH CHECK ADD CONSTRAINT FK_MenuPlans_Households_Tenant FOREIGN KEY(HouseholdId) REFERENCES dbo.Households(Id);
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_PantryItems_Households_Tenant') ALTER TABLE dbo.PantryItems WITH CHECK ADD CONSTRAINT FK_PantryItems_Households_Tenant FOREIGN KEY(HouseholdId) REFERENCES dbo.Households(Id);
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_PlanningShoppingLists_Households_Tenant') ALTER TABLE dbo.PlanningShoppingLists WITH CHECK ADD CONSTRAINT FK_PlanningShoppingLists_Households_Tenant FOREIGN KEY(HouseholdId) REFERENCES dbo.Households(Id);
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_BudgetSettings_Households_Tenant') ALTER TABLE dbo.BudgetSettings WITH CHECK ADD CONSTRAINT FK_BudgetSettings_Households_Tenant FOREIGN KEY(HouseholdId) REFERENCES dbo.Households(Id);
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_NutritionSettings_Households_Tenant') ALTER TABLE dbo.NutritionSettings WITH CHECK ADD CONSTRAINT FK_NutritionSettings_Households_Tenant FOREIGN KEY(HouseholdId) REFERENCES dbo.Households(Id);
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_ShoppingLists_Households_Tenant') ALTER TABLE dbo.ShoppingLists WITH CHECK ADD CONSTRAINT FK_ShoppingLists_Households_Tenant FOREIGN KEY(HouseholdId) REFERENCES dbo.Households(Id);
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_AppSettings_Households_Tenant') ALTER TABLE dbo.AppSettings WITH CHECK ADD CONSTRAINT FK_AppSettings_Households_Tenant FOREIGN KEY(HouseholdId) REFERENCES dbo.Households(Id);

    /* Composite child relationships. */
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_DishIngredients_Dishes_Tenant') ALTER TABLE dbo.DishIngredients WITH CHECK ADD CONSTRAINT FK_DishIngredients_Dishes_Tenant FOREIGN KEY(DishId,HouseholdId) REFERENCES dbo.Dishes(Id,HouseholdId) ON DELETE CASCADE;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_DishIngredients_IngredientCatalog_Tenant') ALTER TABLE dbo.DishIngredients WITH CHECK ADD CONSTRAINT FK_DishIngredients_IngredientCatalog_Tenant FOREIGN KEY(IngredientId,HouseholdId) REFERENCES dbo.IngredientCatalog(Id,HouseholdId) ON DELETE NO ACTION;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_DishSteps_Dishes_Tenant') ALTER TABLE dbo.DishSteps WITH CHECK ADD CONSTRAINT FK_DishSteps_Dishes_Tenant FOREIGN KEY(DishId,HouseholdId) REFERENCES dbo.Dishes(Id,HouseholdId) ON DELETE CASCADE;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_FamilyMemberPortions_FamilyMembers_Tenant') ALTER TABLE dbo.FamilyMemberPortions WITH CHECK ADD CONSTRAINT FK_FamilyMemberPortions_FamilyMembers_Tenant FOREIGN KEY(FamilyMemberId,HouseholdId) REFERENCES dbo.FamilyMembers(Id,HouseholdId) ON DELETE CASCADE;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_FamilyMemberDishPortions_FamilyMembers_Tenant') ALTER TABLE dbo.FamilyMemberDishPortions WITH CHECK ADD CONSTRAINT FK_FamilyMemberDishPortions_FamilyMembers_Tenant FOREIGN KEY(FamilyMemberId,HouseholdId) REFERENCES dbo.FamilyMembers(Id,HouseholdId) ON DELETE NO ACTION;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_FamilyMemberDishPortions_Dishes_Tenant') ALTER TABLE dbo.FamilyMemberDishPortions WITH CHECK ADD CONSTRAINT FK_FamilyMemberDishPortions_Dishes_Tenant FOREIGN KEY(DishId,HouseholdId) REFERENCES dbo.Dishes(Id,HouseholdId) ON DELETE NO ACTION;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_MenuEntries_MenuPlans_Tenant') ALTER TABLE dbo.MenuEntries WITH CHECK ADD CONSTRAINT FK_MenuEntries_MenuPlans_Tenant FOREIGN KEY(MenuPlanId,HouseholdId) REFERENCES dbo.MenuPlans(Id,HouseholdId) ON DELETE CASCADE;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_MenuEntries_Dishes_Tenant') ALTER TABLE dbo.MenuEntries WITH CHECK ADD CONSTRAINT FK_MenuEntries_Dishes_Tenant FOREIGN KEY(DishId,HouseholdId) REFERENCES dbo.Dishes(Id,HouseholdId) ON DELETE NO ACTION;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_MenuEntryMemberPortions_MenuEntries_Tenant') ALTER TABLE dbo.MenuEntryMemberPortions WITH CHECK ADD CONSTRAINT FK_MenuEntryMemberPortions_MenuEntries_Tenant FOREIGN KEY(MenuEntryId,HouseholdId) REFERENCES dbo.MenuEntries(Id,HouseholdId) ON DELETE CASCADE;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_MenuEntryMemberPortions_FamilyMembers_Tenant') ALTER TABLE dbo.MenuEntryMemberPortions WITH CHECK ADD CONSTRAINT FK_MenuEntryMemberPortions_FamilyMembers_Tenant FOREIGN KEY(FamilyMemberId,HouseholdId) REFERENCES dbo.FamilyMembers(Id,HouseholdId) ON DELETE NO ACTION;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_PantryItems_IngredientCatalog_Tenant') ALTER TABLE dbo.PantryItems WITH CHECK ADD CONSTRAINT FK_PantryItems_IngredientCatalog_Tenant FOREIGN KEY(IngredientId,HouseholdId) REFERENCES dbo.IngredientCatalog(Id,HouseholdId) ON DELETE NO ACTION;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_PlanningShoppingListItems_PlanningShoppingLists_Tenant') ALTER TABLE dbo.PlanningShoppingListItems WITH CHECK ADD CONSTRAINT FK_PlanningShoppingListItems_PlanningShoppingLists_Tenant FOREIGN KEY(ShoppingListId,HouseholdId) REFERENCES dbo.PlanningShoppingLists(Id,HouseholdId) ON DELETE CASCADE;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_PlanningShoppingListItems_IngredientCatalog_Tenant') ALTER TABLE dbo.PlanningShoppingListItems WITH CHECK ADD CONSTRAINT FK_PlanningShoppingListItems_IngredientCatalog_Tenant FOREIGN KEY(IngredientId,HouseholdId) REFERENCES dbo.IngredientCatalog(Id,HouseholdId) ON DELETE NO ACTION;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_ShoppingItems_ShoppingLists_Tenant') ALTER TABLE dbo.ShoppingItems WITH CHECK ADD CONSTRAINT FK_ShoppingItems_ShoppingLists_Tenant FOREIGN KEY(ListID,HouseholdId) REFERENCES dbo.ShoppingLists(ListID,HouseholdId) ON DELETE CASCADE;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_RecipeIngredients_Recipes_Tenant') ALTER TABLE dbo.RecipeIngredients WITH CHECK ADD CONSTRAINT FK_RecipeIngredients_Recipes_Tenant FOREIGN KEY(RecipeId,HouseholdId) REFERENCES dbo.Recipes(Id,HouseholdId) ON DELETE CASCADE;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_RecipeSteps_Recipes_Tenant') ALTER TABLE dbo.RecipeSteps WITH CHECK ADD CONSTRAINT FK_RecipeSteps_Recipes_Tenant FOREIGN KEY(RecipeId,HouseholdId) REFERENCES dbo.Recipes(Id,HouseholdId) ON DELETE CASCADE;
    IF NOT EXISTS(SELECT 1 FROM sys.foreign_keys WHERE name=N'FK_PlanningShoppingLists_MenuPlans_Tenant') ALTER TABLE dbo.PlanningShoppingLists WITH CHECK ADD CONSTRAINT FK_PlanningShoppingLists_MenuPlans_Tenant FOREIGN KEY(MenuPlanId,HouseholdId) REFERENCES dbo.MenuPlans(Id,HouseholdId) ON DELETE NO ACTION;

    /* Supporting indexes for composite child FKs. */
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.DishIngredients') AND name=N'IX_DishIngredients_Dish_Tenant') CREATE INDEX IX_DishIngredients_Dish_Tenant ON dbo.DishIngredients(DishId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.DishIngredients') AND name=N'IX_DishIngredients_Ingredient_Tenant') CREATE INDEX IX_DishIngredients_Ingredient_Tenant ON dbo.DishIngredients(IngredientId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.DishSteps') AND name=N'IX_DishSteps_Dish_Tenant') CREATE INDEX IX_DishSteps_Dish_Tenant ON dbo.DishSteps(DishId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.FamilyMemberPortions') AND name=N'IX_FamilyMemberPortions_Member_Tenant') CREATE INDEX IX_FamilyMemberPortions_Member_Tenant ON dbo.FamilyMemberPortions(FamilyMemberId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.FamilyMemberDishPortions') AND name=N'IX_FamilyMemberDishPortions_Member_Tenant') CREATE INDEX IX_FamilyMemberDishPortions_Member_Tenant ON dbo.FamilyMemberDishPortions(FamilyMemberId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.FamilyMemberDishPortions') AND name=N'IX_FamilyMemberDishPortions_Dish_Tenant') CREATE INDEX IX_FamilyMemberDishPortions_Dish_Tenant ON dbo.FamilyMemberDishPortions(DishId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.MenuEntries') AND name=N'IX_MenuEntries_MenuPlan_Tenant') CREATE INDEX IX_MenuEntries_MenuPlan_Tenant ON dbo.MenuEntries(MenuPlanId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.MenuEntries') AND name=N'IX_MenuEntries_Dish_Tenant') CREATE INDEX IX_MenuEntries_Dish_Tenant ON dbo.MenuEntries(DishId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.MenuEntryMemberPortions') AND name=N'IX_MenuEntryMemberPortions_Entry_Tenant') CREATE INDEX IX_MenuEntryMemberPortions_Entry_Tenant ON dbo.MenuEntryMemberPortions(MenuEntryId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.MenuEntryMemberPortions') AND name=N'IX_MenuEntryMemberPortions_Member_Tenant') CREATE INDEX IX_MenuEntryMemberPortions_Member_Tenant ON dbo.MenuEntryMemberPortions(FamilyMemberId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.PantryItems') AND name=N'IX_PantryItems_Ingredient_Tenant') CREATE INDEX IX_PantryItems_Ingredient_Tenant ON dbo.PantryItems(IngredientId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.PlanningShoppingListItems') AND name=N'IX_PlanningShoppingListItems_List_Tenant') CREATE INDEX IX_PlanningShoppingListItems_List_Tenant ON dbo.PlanningShoppingListItems(ShoppingListId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.PlanningShoppingListItems') AND name=N'IX_PlanningShoppingListItems_Ingredient_Tenant') CREATE INDEX IX_PlanningShoppingListItems_Ingredient_Tenant ON dbo.PlanningShoppingListItems(IngredientId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.ShoppingItems') AND name=N'IX_ShoppingItems_List_Tenant') CREATE INDEX IX_ShoppingItems_List_Tenant ON dbo.ShoppingItems(ListID,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.RecipeIngredients') AND name=N'IX_RecipeIngredients_Recipe_Tenant') CREATE INDEX IX_RecipeIngredients_Recipe_Tenant ON dbo.RecipeIngredients(RecipeId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.RecipeSteps') AND name=N'IX_RecipeSteps_Recipe_Tenant') CREATE INDEX IX_RecipeSteps_Recipe_Tenant ON dbo.RecipeSteps(RecipeId,HouseholdId);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.PlanningShoppingLists') AND name=N'IX_PlanningShoppingLists_MenuPlan_Tenant') CREATE INDEX IX_PlanningShoppingLists_MenuPlan_Tenant ON dbo.PlanningShoppingLists(MenuPlanId,HouseholdId);

    /* Do not allow moving tenant roots across households after creation. */
    DECLARE @table sysname,@trigger sysname,@sql nvarchar(max);
    DECLARE root_cursor CURSOR LOCAL FAST_FORWARD FOR SELECT v.TableName FROM (VALUES(N'FamilyMembers'),(N'Dishes'),(N'IngredientCatalog'),(N'MenuPlans'),(N'PantryItems'),(N'PlanningShoppingLists'),(N'BudgetSettings'),(N'NutritionSettings'),(N'ShoppingLists'),(N'AppSettings'),(N'Recipes')) v(TableName);
    OPEN root_cursor; FETCH NEXT FROM root_cursor INTO @table;
    WHILE @@FETCH_STATUS=0
    BEGIN
        SET @trigger=N'TR_'+@table+N'_HouseholdImmutable';
        SET @sql=N'CREATE OR ALTER TRIGGER dbo.'+QUOTENAME(@trigger)+N' ON dbo.'+QUOTENAME(@table)+N' AFTER UPDATE AS BEGIN SET NOCOUNT ON; IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON '+CASE WHEN @table=N'ShoppingLists' THEN N'd.ListID=i.ListID' WHEN @table=N'AppSettings' THEN N'd.[Key]=i.[Key]' ELSE N'd.Id=i.Id' END+N' WHERE ISNULL(i.HouseholdId,-2147483648)<>ISNULL(d.HouseholdId,-2147483648)) BEGIN RAISERROR(N''Tenant ownership is immutable.'',16,1); RETURN; END; END;';
        EXEC sys.sp_executesql @sql;
        FETCH NEXT FROM root_cursor INTO @table;
    END;
    CLOSE root_cursor; DEALLOCATE root_cursor;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT DB_NAME() DatabaseName,fk.name ForeignKeyName,OBJECT_NAME(fkc.parent_object_id) ChildTable,COL_NAME(fkc.parent_object_id,fkc.parent_column_id) ChildColumn,OBJECT_NAME(fkc.referenced_object_id) ParentTable,COL_NAME(fkc.referenced_object_id,fkc.referenced_column_id) ParentColumn,fk.is_disabled IsDisabled,fk.is_not_trusted IsUntrusted
FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id=fk.object_id
WHERE fk.name LIKE N'%_Tenant' OR fk.name LIKE N'FK_%_Households_Tenant' OR fk.name IN(N'FK_PantryItems_IngredientCatalog_Tenant',N'FK_PlanningShoppingLists_MenuPlans_Tenant')
ORDER BY fk.name,fkc.constraint_column_id;
