-- Этап 5.1. Добавляет tenant-колонки без удаления существующих данных.
-- Перед запуском сохраните резервную копию базы. Старые записи привязываются
-- только к явно выбранному исходному домохозяйству (не к новым пользователям).
DECLARE @tables table(Name sysname);
INSERT INTO @tables VALUES
 (N'FamilyMembers'),(N'Dishes'),(N'IngredientCatalog'),(N'MenuPlans'),
 (N'PantryItems'),(N'PlanningShoppingLists'),(N'BudgetSettings'),
 (N'NutritionSettings'),(N'Recipes'),(N'ShoppingLists'),(N'AppSettings');
DECLARE @name sysname, @sql nvarchar(max);
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT Name FROM @tables;
OPEN c; FETCH NEXT FROM c INTO @name;
WHILE @@FETCH_STATUS = 0
BEGIN
  IF OBJECT_ID(N'dbo.'+@name,N'U') IS NOT NULL AND COL_LENGTH(N'dbo.'+@name,N'HouseholdId') IS NULL
  BEGIN
    SET @sql=N'ALTER TABLE dbo.'+QUOTENAME(@name)+N' ADD HouseholdId int NULL; CREATE INDEX IX_'+@name+N'_HouseholdId ON dbo.'+QUOTENAME(@name)+N'(HouseholdId);';
    EXEC sp_executesql @sql;
  END;
  IF OBJECT_ID(N'dbo.'+@name,N'U') IS NOT NULL AND COL_LENGTH(N'dbo.'+@name,N'HouseholdId') IS NOT NULL
  BEGIN
    SET @sql=N'UPDATE dbo.'+QUOTENAME(@name)+N' SET HouseholdId=ISNULL(HouseholdId,0) WHERE HouseholdId IS NULL;';
    EXEC sp_executesql @sql;
  END;
  FETCH NEXT FROM c INTO @name;
END
CLOSE c; DEALLOCATE c;
-- Заполнение выполняется только после явного выбора исходного household id:
-- UPDATE dbo.Dishes SET HouseholdId=@LegacyHouseholdId WHERE HouseholdId IS NULL;
-- Затем разрешите NULL и добавьте FK на dbo.Households для каждой таблицы.
