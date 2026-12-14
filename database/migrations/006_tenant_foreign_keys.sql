-- Applies only after a clean audit. Fails before DDL on any unresolved row.
SET XACT_ABORT ON;
IF EXISTS (SELECT 1 FROM dbo.Households WHERE Id<=0) THROW 51200,'Invalid household id.',1;
DECLARE @t TABLE(Name sysname); INSERT @t VALUES(N'FamilyMembers'),(N'Dishes'),(N'IngredientCatalog'),(N'MenuPlans'),(N'PantryItems'),(N'PlanningShoppingLists'),(N'BudgetSettings'),(N'NutritionSettings'),(N'Recipes'),(N'ShoppingLists'),(N'AppSettings');
DECLARE @n sysname,@sql nvarchar(max);
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT Name FROM @t; OPEN c; FETCH NEXT FROM c INTO @n;
WHILE @@FETCH_STATUS=0 BEGIN
 IF OBJECT_ID(N'dbo.'+@n,N'U') IS NULL OR COL_LENGTH(N'dbo.'+@n,N'HouseholdId') IS NULL THROW 51201,'Tenant root or HouseholdId is missing.',1;
 SET @sql=N'IF EXISTS (SELECT 1 FROM dbo.'+QUOTENAME(@n)+N' WHERE HouseholdId IS NULL OR HouseholdId=0 OR NOT EXISTS(SELECT 1 FROM dbo.Households h WHERE h.Id=HouseholdId)) THROW 51202,''Unresolved tenant rows in '+@n+N''',1;'; EXEC sp_executesql @sql;
 FETCH NEXT FROM c INTO @n; END CLOSE c; DEALLOCATE c;
BEGIN TRAN;
DECLARE c2 CURSOR LOCAL FAST_FORWARD FOR SELECT Name FROM @t; OPEN c2; FETCH NEXT FROM c2 INTO @n;
WHILE @@FETCH_STATUS=0 BEGIN
 SET @sql=N'IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name=N''FK_'+@n+N'_Households'') ALTER TABLE dbo.'+QUOTENAME(@n)+N' WITH CHECK ADD CONSTRAINT '+QUOTENAME(N'FK_'+@n+'_Households')+N' FOREIGN KEY(HouseholdId) REFERENCES dbo.Households(Id) ON DELETE NO ACTION;'; EXEC sp_executesql @sql;
 FETCH NEXT FROM c2 INTO @n; END CLOSE c2; DEALLOCATE c2; COMMIT;
