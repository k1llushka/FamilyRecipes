-- READ-ONLY audit. No DDL/DML is executed.
SET NOCOUNT ON;
CREATE TABLE #tenant_audit(TableName sysname,IssueType nvarchar(80),RowId nvarchar(200),ParentId nvarchar(200),Details nvarchar(400));
DECLARE @issues TABLE(TableName sysname,IssueType nvarchar(80),RowId nvarchar(200),ParentId nvarchar(200),Details nvarchar(400));
DECLARE @roots TABLE(Name sysname); INSERT @roots VALUES (N'FamilyMembers'),(N'Dishes'),(N'IngredientCatalog'),(N'MenuPlans'),(N'PantryItems'),(N'PlanningShoppingLists'),(N'BudgetSettings'),(N'NutritionSettings'),(N'Recipes'),(N'ShoppingLists'),(N'AppSettings');
DECLARE @n sysname,@key sysname,@sql nvarchar(max); DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT Name FROM @roots; OPEN c; FETCH NEXT FROM c INTO @n;
WHILE @@FETCH_STATUS=0 BEGIN
 IF OBJECT_ID(N'dbo.'+@n,N'U') IS NULL INSERT @issues VALUES(@n,N'MissingTable',N'',N'',N'Tenant root table is missing');
 ELSE IF COL_LENGTH(N'dbo.'+@n,N'HouseholdId') IS NULL INSERT @issues VALUES(@n,N'MissingHouseholdId',N'',N'',N'Root has no tenant column');
 ELSE BEGIN SET @key=CASE WHEN @n=N'ShoppingLists' THEN N'ListID' WHEN @n=N'AppSettings' THEN N'Key' ELSE N'Id' END; SET @sql=N'INSERT INTO #tenant_audit SELECT N'''+@n+N''',CASE WHEN HouseholdId=0 THEN N''HouseholdIdZero'' ELSE N''HouseholdIdNull'' END,CONVERT(nvarchar(200),'+QUOTENAME(@key)+N'),N'''',N'''' FROM dbo.'+QUOTENAME(@n)+N' WHERE HouseholdId=0 OR HouseholdId IS NULL;'; EXEC sp_executesql @sql; END;
 FETCH NEXT FROM c INTO @n; END CLOSE c; DEALLOCATE c;
IF OBJECT_ID(N'dbo.MenuEntries') IS NOT NULL INSERT #tenant_audit SELECT N'MenuEntries',N'OrphanParent',CONVERT(nvarchar(200),e.Id),CONVERT(nvarchar(200),e.MenuPlanId),N'No parent MenuPlan' FROM dbo.MenuEntries e LEFT JOIN dbo.MenuPlans p ON p.Id=e.MenuPlanId WHERE p.Id IS NULL;
IF OBJECT_ID(N'dbo.DishIngredients') IS NOT NULL INSERT #tenant_audit SELECT N'DishIngredients',N'OrphanDish',CONVERT(nvarchar(200),i.Id),CONVERT(nvarchar(200),i.DishId),N'No parent Dish' FROM dbo.DishIngredients i LEFT JOIN dbo.Dishes d ON d.Id=i.DishId WHERE d.Id IS NULL;
IF OBJECT_ID(N'dbo.PlanningShoppingListItems') IS NOT NULL INSERT #tenant_audit SELECT N'PlanningShoppingListItems',N'OrphanList',CONVERT(nvarchar(200),i.Id),CONVERT(nvarchar(200),i.ShoppingListId),N'No parent list' FROM dbo.PlanningShoppingListItems i LEFT JOIN dbo.PlanningShoppingLists l ON l.Id=i.ShoppingListId WHERE l.Id IS NULL;
IF OBJECT_ID(N'dbo.ShoppingItems') IS NOT NULL INSERT #tenant_audit SELECT N'ShoppingItems',N'OrphanList',CONVERT(nvarchar(200),i.ItemID),CONVERT(nvarchar(200),i.ListID),N'No parent list' FROM dbo.ShoppingItems i LEFT JOIN dbo.ShoppingLists l ON l.ListID=i.ListID WHERE l.ListID IS NULL;
SELECT TableName,IssueType,RowId,ParentId,Details FROM #tenant_audit ORDER BY TableName,IssueType,RowId; SELECT TableName,IssueType,COUNT_BIG(*) IssueCount FROM #tenant_audit GROUP BY TableName,IssueType ORDER BY TableName,IssueType;
