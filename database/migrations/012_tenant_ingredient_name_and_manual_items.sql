/*
  FamilyRecipes: 012 - tenant-scoped ingredient names + manual shopping items.

  1) dbo.IngredientCatalog was created in 001 with a global UNIQUE(Name), but since
     migrations 005-008 the catalog is tenant scoped (HouseholdId). Two households could
     not both have "Молоко": the second one failed with a 2627/2627->HTTP 500 while adding
     a manual shopping item. The unique key becomes (Name, HouseholdId).

  2) PlanningShoppingListItems needs to know which rows were typed in by a user, because
     POST /shopping-lists/{id}/recalculate rebuilds the basket from the menu plan and used
     to delete every manual row together with the calculated ones.

  Additive and reversible: the old constraint is recreated by 001 if it is ever rolled back.
  Must stay UTF-8 with BOM so sqlcmd reads the Cyrillic comments correctly.
*/
USE FamilyRecipesDB;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRANSACTION;

 -- 1) global UNIQUE(Name) -> tenant scoped UNIQUE(Name,HouseholdId)
 IF COL_LENGTH(N'dbo.IngredientCatalog',N'HouseholdId') IS NULL
  ALTER TABLE dbo.IngredientCatalog ADD HouseholdId int NOT NULL CONSTRAINT DF_IngredientCatalog_HouseholdId DEFAULT(0);

 UPDATE dbo.IngredientCatalog SET HouseholdId=0 WHERE HouseholdId IS NULL;

 IF EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.IngredientCatalog') AND name=N'UQ_IngredientCatalog_Name')
  ALTER TABLE dbo.IngredientCatalog DROP CONSTRAINT UQ_IngredientCatalog_Name;

 IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.IngredientCatalog') AND name=N'UQ_IngredientCatalog_Name_Household')
  CREATE UNIQUE INDEX UQ_IngredientCatalog_Name_Household ON dbo.IngredientCatalog(Name,HouseholdId);

 -- 2) manual shopping items survive a recalculation
 IF COL_LENGTH(N'dbo.PlanningShoppingListItems',N'IsManual') IS NULL
  ALTER TABLE dbo.PlanningShoppingListItems ADD IsManual bit NOT NULL CONSTRAINT DF_PlanningShoppingListItems_IsManual DEFAULT(0);

 COMMIT TRANSACTION;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;

-- verification
SELECT i.name AS index_name, c.name AS column_name, ic.key_ordinal
FROM sys.indexes i
 JOIN sys.index_columns ic ON ic.object_id=i.object_id AND ic.index_id=i.index_id
 JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id
WHERE i.object_id=OBJECT_ID(N'dbo.IngredientCatalog') AND i.is_unique=1
ORDER BY i.name, ic.key_ordinal;
SELECT COL_LENGTH(N'dbo.PlanningShoppingListItems',N'IsManual') AS IsManualColumnId,
       COL_LENGTH(N'dbo.IngredientCatalog',N'HouseholdId') AS HouseholdIdColumnId;
