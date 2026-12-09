/*
  FamilyRecipes: 011 - optional comment column for shopping list items.

  Why: the clients let the user attach a note to a shopping item ("take the lactose-free
  one", "check the expiry date"). PlanningShoppingListItem had no such column, so the
  note could not be persisted and the client could only keep it in memory.

  Additive only: the column is nullable, existing rows are untouched, nothing is dropped.
  Must stay UTF-8 with BOM so sqlcmd reads the Cyrillic comments correctly.
*/
USE FamilyRecipesDB;
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRANSACTION;

 IF COL_LENGTH(N'dbo.PlanningShoppingListItems', N'Note') IS NULL
  ALTER TABLE dbo.PlanningShoppingListItems ADD Note nvarchar(300) NULL;

 COMMIT TRANSACTION;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
