/*
  FamilyRecipes: 010 - dish catalog backfill and repair.

  Why this exists
  ---------------
  The API generates a menu only from Dishes rows that are
    Status='Ready', IsActive=1, DefaultPortionGrams>0,
    with at least one ingredient and at least one step.
  The live database held 130 placeholder Dishes rows (Status='NeedsCompletion',
  no ingredients, no steps) while 100 complete recipes lived in the legacy
  Recipes / RecipeIngredients / RecipeSteps tables. Menu generation therefore
  always failed with "в каталоге нет готовых блюд".

  What this script does (idempotent, additive, never deletes anything)
  -------------------------------------------------------------------
    1. Ensures the dish categories used by the catalog and the generator exist
       and carry correct Russian names (repairs earlier mojibake inserts).
    2. Creates one Dish per legacy recipe, tagged Source='legacy:recipe:<Id>'.
    3. Copies ingredients and steps for those dishes.
    4. Recomputes DefaultPortionGrams from the recipe's own ingredient weights.
    5. Recomputes each legacy dish's category from its legacy recipe category.
    6. Assigns an ingredient category to catalog rows that have none.

  Nothing is invented: nutrition columns stay NULL, so the clients show
  "Нет данных" instead of a made-up value.

  IMPORTANT - encoding
  --------------------
  This file must stay UTF-8 **with BOM**. `sqlcmd -i` reads UTF-8 without BOM
  using the Windows console code page and silently mangles every Cyrillic
  literal, which produced mojibake category names in an earlier run.
  Do not strip the BOM.

  Usage
  -----
    sqlcmd -S localhost -E -d FamilyRecipesDB -i database\migrations\010_backfill_dishes_from_recipes.sql
*/
USE FamilyRecipesDB;
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRANSACTION;

 /* ---------- 1. Dish categories: ensure present, repair names ---------- */
 MERGE dbo.DishCategories AS target
 USING (VALUES
     (N'Appetizers', N'Закуски'),
     (N'Desserts',   N'Десерты'),
     (N'Bakery',     N'Выпечка'),
     (N'Drinks',     N'Напитки')
 ) AS source([Key], Name)
 ON target.[Key] = source.[Key]
 WHEN MATCHED AND target.Name <> source.Name THEN UPDATE SET target.Name = source.Name
 WHEN NOT MATCHED THEN INSERT([Key], Name, IsActive) VALUES(source.[Key], source.Name, 1);

 /* Repair names of the categories the catalog relies on, matched by Key. */
 UPDATE target SET target.Name = source.Name
 FROM dbo.DishCategories AS target
 JOIN (VALUES
     (N'Breakfasts',      N'Завтраки'),
     (N'Soups',           N'Супы'),
     (N'Sides',           N'Гарниры'),
     (N'Mains',           N'Вторые блюда'),
     (N'CombinedDinners', N'Общие блюда на ужин'),
     (N'Salads',          N'Салаты')
 ) AS source([Key], Name) ON target.[Key] = source.[Key]
 WHERE target.Name <> source.Name;

 /* ---------- 2. Ingredient catalog rows for every legacy ingredient ---------- */
 INSERT dbo.IngredientCatalog(Name, DefaultUnit, IsActive, HouseholdId)
 SELECT i.Name, N'г', 1, 1
 FROM dbo.Ingredients i
 WHERE NOT EXISTS (SELECT 1 FROM dbo.IngredientCatalog c WHERE c.Name = i.Name);

 /* ---------- 3. One Dish per legacy recipe ---------- */
 DECLARE @recipeId int, @dishId int, @grams decimal(12,3), @servings int,
         @portion decimal(12,3), @name nvarchar(160), @description nvarchar(2000),
         @cook int, @categoryKey nvarchar(60);

 DECLARE recipe_cursor CURSOR LOCAL FAST_FORWARD FOR
  SELECT r.Id, r.Name, r.Description, r.CookMinutes, r.Servings,
         CASE c.Name
           WHEN N'Завтраки'      THEN N'Breakfasts'
           WHEN N'Первые блюда'  THEN N'Soups'
           WHEN N'Вторые блюда'  THEN N'CombinedDinners'
           WHEN N'Салаты'        THEN N'Salads'
           WHEN N'Закуски'       THEN N'Appetizers'
           WHEN N'Десерты'       THEN N'Desserts'
           WHEN N'Выпечка'       THEN N'Bakery'
           WHEN N'Напитки'       THEN N'Drinks'
           ELSE N'CombinedDinners'
         END
  FROM dbo.Recipes r
  LEFT JOIN dbo.Categories c ON c.CategoryID = r.CategoryId
  WHERE NOT EXISTS (
     SELECT 1 FROM dbo.Dishes d
     WHERE d.Source = N'legacy:recipe:' + CONVERT(nvarchar(20), r.Id))
  ORDER BY r.Id;

 OPEN recipe_cursor;
 FETCH NEXT FROM recipe_cursor INTO @recipeId, @name, @description, @cook, @servings, @categoryKey;
 WHILE @@FETCH_STATUS = 0
 BEGIN
  /* Raw weight of weighable ingredients (pieces and spoons are not weighed). */
  SELECT @grams = ISNULL(SUM(CASE
      WHEN LOWER(LTRIM(RTRIM(ri.Unit))) = N'кг' THEN ri.Quantity * 1000
      WHEN LOWER(LTRIM(RTRIM(ri.Unit))) = N'л'  THEN ri.Quantity * 1000
      WHEN LOWER(LTRIM(RTRIM(ri.Unit))) IN (N'г', N'гр', N'мл') THEN ri.Quantity
      ELSE 0 END), 0)
  FROM dbo.RecipeIngredients ri
  WHERE ri.RecipeId = @recipeId;

  SET @portion = CASE
      WHEN @servings > 0 AND @grams >= @servings THEN ROUND(@grams / @servings, 0)
      ELSE 300 END;
  IF @portion < 50   SET @portion = 50;
  IF @portion > 1500 SET @portion = 1500;

  INSERT dbo.Dishes(Name, CategoryId, Description, CookingTime, DefaultPortionGrams,
                    CookingLossPercent, Status, IsActive, Source, HouseholdId,
                    CaloriesPer100Grams, ProteinPer100Grams, FatPer100Grams,
                    CarbohydratesPer100Grams)
  SELECT LEFT(@name, 160), dc.Id, LEFT(ISNULL(@description, N''), 2000), @cook, @portion,
         NULL, N'Ready', 1, N'legacy:recipe:' + CONVERT(nvarchar(20), @recipeId), 1,
         NULL, NULL, NULL, NULL
  FROM dbo.DishCategories dc WHERE dc.[Key] = @categoryKey;

  SET @dishId = SCOPE_IDENTITY();

  INSERT dbo.DishIngredients(DishId, IngredientId, Quantity, Unit, HouseholdId)
  SELECT @dishId, c.Id, ri.Quantity, LEFT(ri.Unit, 30), 1
  FROM dbo.RecipeIngredients ri
  JOIN dbo.Ingredients i ON i.IngredientID = ri.IngredientId
  JOIN dbo.IngredientCatalog c ON c.Name = i.Name
  WHERE ri.RecipeId = @recipeId AND ri.Quantity > 0
    AND NOT EXISTS (SELECT 1 FROM dbo.DishIngredients d
                    WHERE d.DishId = @dishId AND d.IngredientId = c.Id AND d.Unit = LEFT(ri.Unit, 30));

  INSERT dbo.DishSteps(DishId, StepNumber, Instruction, HouseholdId)
  SELECT @dishId, ROW_NUMBER() OVER (ORDER BY s.StepNumber), LEFT(s.StepText, 1500), 1
  FROM dbo.RecipeSteps s WHERE s.RecipeId = @recipeId;

  /* A recipe without ingredients or steps cannot be used by the generator. */
  IF NOT EXISTS (SELECT 1 FROM dbo.DishIngredients d WHERE d.DishId = @dishId)
     OR NOT EXISTS (SELECT 1 FROM dbo.DishSteps d WHERE d.DishId = @dishId)
    UPDATE dbo.Dishes SET Status = N'NeedsCompletion' WHERE Id = @dishId;

  FETCH NEXT FROM recipe_cursor INTO @recipeId, @name, @description, @cook, @servings, @categoryKey;
 END
 CLOSE recipe_cursor;
 DEALLOCATE recipe_cursor;

 /* ---------- 4. Repair already imported legacy dishes ---------- */
 /* 4a. Category from the legacy recipe category (fixes dishes that landed in one bucket). */
 UPDATE d SET d.CategoryId = dc.Id
 FROM dbo.Dishes d
 JOIN dbo.Recipes r ON d.Source = N'legacy:recipe:' + CONVERT(nvarchar(20), r.Id)
 JOIN dbo.Categories c ON c.CategoryID = r.CategoryId
 JOIN dbo.DishCategories dc ON dc.[Key] = CASE c.Name
     WHEN N'Завтраки'     THEN N'Breakfasts'
     WHEN N'Первые блюда' THEN N'Soups'
     WHEN N'Вторые блюда' THEN N'CombinedDinners'
     WHEN N'Салаты'       THEN N'Salads'
     WHEN N'Закуски'      THEN N'Appetizers'
     WHEN N'Десерты'      THEN N'Desserts'
     WHEN N'Выпечка'      THEN N'Bakery'
     WHEN N'Напитки'      THEN N'Drinks'
     ELSE N'CombinedDinners' END
 WHERE d.CategoryId <> dc.Id;

 /* 4b. Portion weight from the recipe's own ingredient weights. */
 UPDATE d SET d.DefaultPortionGrams = x.Portion
 FROM dbo.Dishes d
 JOIN dbo.Recipes r ON d.Source = N'legacy:recipe:' + CONVERT(nvarchar(20), r.Id)
 CROSS APPLY (
    SELECT CASE
        WHEN r.Servings > 0 AND w.Grams >= r.Servings THEN ROUND(w.Grams / r.Servings, 0)
        ELSE 300 END AS Portion
    FROM (SELECT ISNULL(SUM(CASE
             WHEN LOWER(LTRIM(RTRIM(ri.Unit))) = N'кг' THEN ri.Quantity * 1000
             WHEN LOWER(LTRIM(RTRIM(ri.Unit))) = N'л'  THEN ri.Quantity * 1000
             WHEN LOWER(LTRIM(RTRIM(ri.Unit))) IN (N'г', N'гр', N'мл') THEN ri.Quantity
             ELSE 0 END), 0) AS Grams
          FROM dbo.RecipeIngredients ri WHERE ri.RecipeId = r.Id) w
 ) x
 WHERE d.DefaultPortionGrams IS NULL
    OR d.DefaultPortionGrams = 300
    OR ABS(d.DefaultPortionGrams - x.Portion) > 1;

 /* Keep the repaired portions inside the range the API accepts. */
 UPDATE dbo.Dishes SET DefaultPortionGrams = 50
 WHERE Source LIKE N'legacy:recipe:%' AND (DefaultPortionGrams IS NULL OR DefaultPortionGrams < 50);
 UPDATE dbo.Dishes SET DefaultPortionGrams = 1500
 WHERE Source LIKE N'legacy:recipe:%' AND DefaultPortionGrams > 1500;

 /* ---------- 5. Ingredient categories for catalog rows that have none ---------- */
 UPDATE c SET c.CategoryId = cat.Id
 FROM dbo.IngredientCatalog c
 JOIN dbo.IngredientCategories cat ON cat.Name = (
   CASE
    WHEN c.Name LIKE N'%куриц%' OR c.Name LIKE N'%куриное%' OR c.Name LIKE N'%кур%'
      OR c.Name LIKE N'%индей%' OR c.Name LIKE N'%говя%' OR c.Name LIKE N'%свинин%'
      OR c.Name LIKE N'%фарш%' OR c.Name LIKE N'%колбас%' OR c.Name LIKE N'%сосиск%'
      OR c.Name LIKE N'%бекон%' OR c.Name LIKE N'%печен%' OR c.Name LIKE N'%мясо%'
      OR c.Name LIKE N'%ветчин%' OR c.Name LIKE N'%окорок%' THEN N'Мясо и птица'
    WHEN c.Name LIKE N'%рыб%' OR c.Name LIKE N'%лосос%' OR c.Name LIKE N'%треск%'
      OR c.Name LIKE N'%минтай%' OR c.Name LIKE N'%сельд%' OR c.Name LIKE N'%скумбри%'
      OR c.Name LIKE N'%тунец%' OR c.Name LIKE N'%кревет%' OR c.Name LIKE N'%икра%' THEN N'Рыба'
    WHEN c.Name LIKE N'%картоф%' OR c.Name LIKE N'%морков%' OR c.Name LIKE N'%лук%'
      OR c.Name LIKE N'%чеснок%' OR c.Name LIKE N'%помидор%' OR c.Name LIKE N'%томат%'
      OR c.Name LIKE N'%огур%' OR c.Name LIKE N'%капуст%' OR c.Name LIKE N'%свекл%'
      OR c.Name LIKE N'%кабач%' OR c.Name LIKE N'%баклажан%' OR c.Name LIKE N'%перец%'
      OR c.Name LIKE N'%тыкв%' OR c.Name LIKE N'%зелен%' OR c.Name LIKE N'%укроп%'
      OR c.Name LIKE N'%петрушк%' OR c.Name LIKE N'%гриб%' OR c.Name LIKE N'%шампиньон%'
      OR c.Name LIKE N'%салат%' THEN N'Овощи'
    WHEN c.Name LIKE N'%яблок%' OR c.Name LIKE N'%банан%' OR c.Name LIKE N'%апельсин%'
      OR c.Name LIKE N'%лимон%' OR c.Name LIKE N'%груш%' OR c.Name LIKE N'%виноград%'
      OR c.Name LIKE N'%клубник%' OR c.Name LIKE N'%ягод%' OR c.Name LIKE N'%фрукт%'
      OR c.Name LIKE N'%изюм%' OR c.Name LIKE N'%чернослив%' THEN N'Фрукты'
    WHEN c.Name LIKE N'%молок%' OR c.Name LIKE N'%кефир%' OR c.Name LIKE N'%сливк%'
      OR c.Name LIKE N'%сметан%' OR c.Name LIKE N'%творог%' OR c.Name LIKE N'%сыр%'
      OR c.Name LIKE N'%йогурт%' OR c.Name LIKE N'%масло сливочн%' THEN N'Молочные продукты'
    WHEN c.Name LIKE N'%рис%' OR c.Name LIKE N'%греч%' OR c.Name LIKE N'%пшен%'
      OR c.Name LIKE N'%перлов%' OR c.Name LIKE N'%овсян%' OR c.Name LIKE N'%макарон%'
      OR c.Name LIKE N'%спагетти%' OR c.Name LIKE N'%вермишел%' OR c.Name LIKE N'%мука%'
      OR c.Name LIKE N'%крупа%' OR c.Name LIKE N'%фасол%' OR c.Name LIKE N'%чечевиц%'
      OR c.Name LIKE N'%горох%' THEN N'Крупы и макароны'
    WHEN c.Name LIKE N'%хлеб%' OR c.Name LIKE N'%батон%' OR c.Name LIKE N'%булк%'
      OR c.Name LIKE N'%лаваш%' OR c.Name LIKE N'%багет%' THEN N'Хлеб и выпечка'
    WHEN c.Name LIKE N'%соль%' OR c.Name LIKE N'%сахар%' OR c.Name LIKE N'%перец%'
      OR c.Name LIKE N'%паприк%' OR c.Name LIKE N'%корица%' OR c.Name LIKE N'%специ%'
      OR c.Name LIKE N'%приправ%' OR c.Name LIKE N'%ванил%' OR c.Name LIKE N'%сода%'
      OR c.Name LIKE N'%дрожж%' OR c.Name LIKE N'%горчиц%' OR c.Name LIKE N'%уксус%'
      OR c.Name LIKE N'%бульон%' THEN N'Специи'
    WHEN c.Name LIKE N'%масло растительн%' OR c.Name LIKE N'%оливков%'
      OR c.Name LIKE N'%подсолнечн%' OR c.Name LIKE N'%вода%' OR c.Name LIKE N'%сок%'
      OR c.Name LIKE N'%чай%' OR c.Name LIKE N'%кофе%' OR c.Name LIKE N'%какао%'
      OR c.Name LIKE N'%шоколад%' OR c.Name LIKE N'%мед%' OR c.Name LIKE N'%варень%'
      OR c.Name LIKE N'%соус%' OR c.Name LIKE N'%орех%' OR c.Name LIKE N'%консерв%'
      THEN N'Бакалея'
    ELSE N'Прочее'
   END)
 WHERE c.CategoryId IS NULL;

 COMMIT TRANSACTION;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
