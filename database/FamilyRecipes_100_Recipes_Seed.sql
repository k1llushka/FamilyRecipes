/* FamilyRecipes: 100 дополнительных рецептов. SQL Server. Idempotent seed. */
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRANSACTION;

 -- Ensure default constraints for seeding tenant columns and timestamps
 IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_Recipes_HouseholdId')
  ALTER TABLE dbo.Recipes ADD CONSTRAINT DF_Recipes_HouseholdId DEFAULT (1) FOR HouseholdId;
 IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_Recipes_CreatedAt')
  ALTER TABLE dbo.Recipes ADD CONSTRAINT DF_Recipes_CreatedAt DEFAULT (SYSUTCDATETIME()) FOR CreatedAt;
 IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_RecipeIngredients_HouseholdId')
  ALTER TABLE dbo.RecipeIngredients ADD CONSTRAINT DF_RecipeIngredients_HouseholdId DEFAULT (1) FOR HouseholdId;
 IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_RecipeSteps_HouseholdId')
  ALTER TABLE dbo.RecipeSteps ADD CONSTRAINT DF_RecipeSteps_HouseholdId DEFAULT (1) FOR HouseholdId;


 -- Ensure default constraints for seeding tenant columns
 IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_Recipes_HouseholdId')
  ALTER TABLE dbo.Recipes ADD CONSTRAINT DF_Recipes_HouseholdId DEFAULT (1) FOR HouseholdId;
 IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_RecipeIngredients_HouseholdId')
  ALTER TABLE dbo.RecipeIngredients ADD CONSTRAINT DF_RecipeIngredients_HouseholdId DEFAULT (1) FOR HouseholdId;
 IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_RecipeSteps_HouseholdId')
  ALTER TABLE dbo.RecipeSteps ADD CONSTRAINT DF_RecipeSteps_HouseholdId DEFAULT (1) FOR HouseholdId;

 IF OBJECT_ID(N'dbo.Categories',N'U') IS NULL OR OBJECT_ID(N'dbo.Recipes',N'U') IS NULL OR OBJECT_ID(N'dbo.Ingredients',N'U') IS NULL OR OBJECT_ID(N'dbo.RecipeIngredients',N'U') IS NULL OR OBJECT_ID(N'dbo.RecipeSteps',N'U') IS NULL
  THROW 51000, N'Ожидаемая схема Recipes/Categories/Ingredients/RecipeIngredients/RecipeSteps не найдена. Скрипт остановлен.', 1;

 IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE Name=N'Завтраки') INSERT dbo.Categories(Name) VALUES(N'Завтраки');
 IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE Name=N'Первые блюда') INSERT dbo.Categories(Name) VALUES(N'Первые блюда');
 IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE Name=N'Вторые блюда') INSERT dbo.Categories(Name) VALUES(N'Вторые блюда');
 IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE Name=N'Салаты') INSERT dbo.Categories(Name) VALUES(N'Салаты');
 IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE Name=N'Десерты') INSERT dbo.Categories(Name) VALUES(N'Десерты');
 IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE Name=N'Выпечка') INSERT dbo.Categories(Name) VALUES(N'Выпечка');
 IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE Name=N'Напитки') INSERT dbo.Categories(Name) VALUES(N'Напитки');
 IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE Name=N'Закуски') INSERT dbo.Categories(Name) VALUES(N'Закуски');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Баклажаны') INSERT dbo.Ingredients(Name) VALUES(N'Баклажаны');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Бананы') INSERT dbo.Ingredients(Name) VALUES(N'Бананы');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Болгарский перец') INSERT dbo.Ingredients(Name) VALUES(N'Болгарский перец');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Ванильный сахар') INSERT dbo.Ingredients(Name) VALUES(N'Ванильный сахар');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Вермишель') INSERT dbo.Ingredients(Name) VALUES(N'Вермишель');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Вода') INSERT dbo.Ingredients(Name) VALUES(N'Вода');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Говядина') INSERT dbo.Ingredients(Name) VALUES(N'Говядина');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Горох колотый') INSERT dbo.Ingredients(Name) VALUES(N'Горох колотый');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Горошек зелёный') INSERT dbo.Ingredients(Name) VALUES(N'Горошек зелёный');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Гречка') INSERT dbo.Ingredients(Name) VALUES(N'Гречка');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Груши') INSERT dbo.Ingredients(Name) VALUES(N'Груши');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Желатин') INSERT dbo.Ingredients(Name) VALUES(N'Желатин');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Зелень') INSERT dbo.Ingredients(Name) VALUES(N'Зелень');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Зелёный лук') INSERT dbo.Ingredients(Name) VALUES(N'Зелёный лук');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Изюм') INSERT dbo.Ingredients(Name) VALUES(N'Изюм');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Имбирь') INSERT dbo.Ingredients(Name) VALUES(N'Имбирь');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Йогурт натуральный') INSERT dbo.Ingredients(Name) VALUES(N'Йогурт натуральный');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Кабачки') INSERT dbo.Ingredients(Name) VALUES(N'Кабачки');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Какао-порошок') INSERT dbo.Ingredients(Name) VALUES(N'Какао-порошок');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Капуста белокочанная') INSERT dbo.Ingredients(Name) VALUES(N'Капуста белокочанная');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Картофель') INSERT dbo.Ingredients(Name) VALUES(N'Картофель');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Кефир') INSERT dbo.Ingredients(Name) VALUES(N'Кефир');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Клюква') INSERT dbo.Ingredients(Name) VALUES(N'Клюква');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Копчёная курица') INSERT dbo.Ingredients(Name) VALUES(N'Копчёная курица');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Корица молотая') INSERT dbo.Ingredients(Name) VALUES(N'Корица молотая');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Крахмал') INSERT dbo.Ingredients(Name) VALUES(N'Крахмал');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Кукуруза консервированная') INSERT dbo.Ingredients(Name) VALUES(N'Кукуруза консервированная');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Куриная печень') INSERT dbo.Ingredients(Name) VALUES(N'Куриная печень');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Куриное филе') INSERT dbo.Ingredients(Name) VALUES(N'Куриное филе');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Куриные бёдра') INSERT dbo.Ingredients(Name) VALUES(N'Куриные бёдра');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Куриный фарш') INSERT dbo.Ingredients(Name) VALUES(N'Куриный фарш');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Курица') INSERT dbo.Ingredients(Name) VALUES(N'Курица');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Лаваш') INSERT dbo.Ingredients(Name) VALUES(N'Лаваш');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Лимон') INSERT dbo.Ingredients(Name) VALUES(N'Лимон');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Лук репчатый') INSERT dbo.Ingredients(Name) VALUES(N'Лук репчатый');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Майонез') INSERT dbo.Ingredients(Name) VALUES(N'Майонез');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Макароны') INSERT dbo.Ingredients(Name) VALUES(N'Макароны');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Манная крупа') INSERT dbo.Ingredients(Name) VALUES(N'Манная крупа');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Масло растительное') INSERT dbo.Ingredients(Name) VALUES(N'Масло растительное');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Молоко') INSERT dbo.Ingredients(Name) VALUES(N'Молоко');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Морковь') INSERT dbo.Ingredients(Name) VALUES(N'Морковь');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Мороженое') INSERT dbo.Ingredients(Name) VALUES(N'Мороженое');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Мука пшеничная') INSERT dbo.Ingredients(Name) VALUES(N'Мука пшеничная');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Мёд') INSERT dbo.Ingredients(Name) VALUES(N'Мёд');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Нут') INSERT dbo.Ingredients(Name) VALUES(N'Нут');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Овсяные хлопья') INSERT dbo.Ingredients(Name) VALUES(N'Овсяные хлопья');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Огурцы') INSERT dbo.Ingredients(Name) VALUES(N'Огурцы');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Панировочные сухари') INSERT dbo.Ingredients(Name) VALUES(N'Панировочные сухари');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Паприка молотая') INSERT dbo.Ingredients(Name) VALUES(N'Паприка молотая');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Перец чёрный молотый') INSERT dbo.Ingredients(Name) VALUES(N'Перец чёрный молотый');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Перловка') INSERT dbo.Ingredients(Name) VALUES(N'Перловка');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Помидоры') INSERT dbo.Ingredients(Name) VALUES(N'Помидоры');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Пшено') INSERT dbo.Ingredients(Name) VALUES(N'Пшено');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Редис') INSERT dbo.Ingredients(Name) VALUES(N'Редис');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Редька') INSERT dbo.Ingredients(Name) VALUES(N'Редька');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Рис') INSERT dbo.Ingredients(Name) VALUES(N'Рис');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Сахар') INSERT dbo.Ingredients(Name) VALUES(N'Сахар');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Свинина') INSERT dbo.Ingredients(Name) VALUES(N'Свинина');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Свёкла') INSERT dbo.Ingredients(Name) VALUES(N'Свёкла');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Сливки') INSERT dbo.Ingredients(Name) VALUES(N'Сливки');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Сливочное масло') INSERT dbo.Ingredients(Name) VALUES(N'Сливочное масло');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Сметана') INSERT dbo.Ingredients(Name) VALUES(N'Сметана');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Соль') INSERT dbo.Ingredients(Name) VALUES(N'Соль');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Солёные огурцы') INSERT dbo.Ingredients(Name) VALUES(N'Солёные огурцы');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Сухофрукты') INSERT dbo.Ingredients(Name) VALUES(N'Сухофрукты');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Сыр твёрдый') INSERT dbo.Ingredients(Name) VALUES(N'Сыр твёрдый');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Тахини') INSERT dbo.Ingredients(Name) VALUES(N'Тахини');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Творог') INSERT dbo.Ingredients(Name) VALUES(N'Творог');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Творожный сыр') INSERT dbo.Ingredients(Name) VALUES(N'Творожный сыр');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Томаты в собственном соку') INSERT dbo.Ingredients(Name) VALUES(N'Томаты в собственном соку');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Тыква') INSERT dbo.Ingredients(Name) VALUES(N'Тыква');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Укроп') INSERT dbo.Ingredients(Name) VALUES(N'Укроп');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Фарш мясной') INSERT dbo.Ingredients(Name) VALUES(N'Фарш мясной');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Фасоль консервированная') INSERT dbo.Ingredients(Name) VALUES(N'Фасоль консервированная');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Филе белой рыбы') INSERT dbo.Ingredients(Name) VALUES(N'Филе белой рыбы');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Хлеб') INSERT dbo.Ingredients(Name) VALUES(N'Хлеб');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Чеснок') INSERT dbo.Ingredients(Name) VALUES(N'Чеснок');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Чечевица красная') INSERT dbo.Ingredients(Name) VALUES(N'Чечевица красная');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Шампиньоны') INSERT dbo.Ingredients(Name) VALUES(N'Шампиньоны');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Яблоки') INSERT dbo.Ingredients(Name) VALUES(N'Яблоки');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Ягоды замороженные') INSERT dbo.Ingredients(Name) VALUES(N'Ягоды замороженные');
 IF NOT EXISTS (SELECT 1 FROM dbo.Ingredients WHERE Name=N'Яйца') INSERT dbo.Ingredients(Name) VALUES(N'Яйца');

 -- Рецепт 001: Омлет с помидорами
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Омлет с помидорами')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Омлет с помидорами',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Завтраки'),12,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Омлет с помидорами' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Омлет с помидорами' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Омлет с помидорами' AND i.Name=N'Помидоры')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Омлет с помидорами' AND i.Name=N'Помидоры';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Омлет с помидорами' AND i.Name=N'Молоко')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Омлет с помидорами' AND i.Name=N'Молоко';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Омлет с помидорами' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Омлет с помидорами' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Омлет с помидорами' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Омлет с помидорами' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Омлет с помидорами' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Омлет с помидорами' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Омлет с помидорами' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: яйца, помидоры и молоко. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Омлет с помидорами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Омлет с помидорами' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Омлет с помидорами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Омлет с помидорами' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 12 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Омлет с помидорами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Омлет с помидорами' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Омлет с помидорами';

 -- Рецепт 002: Омлет с сыром
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Омлет с сыром')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Омлет с сыром',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Завтраки'),10,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Омлет с сыром' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Омлет с сыром' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Омлет с сыром' AND i.Name=N'Сыр твёрдый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Омлет с сыром' AND i.Name=N'Сыр твёрдый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Омлет с сыром' AND i.Name=N'Молоко')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Омлет с сыром' AND i.Name=N'Молоко';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Омлет с сыром' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Омлет с сыром' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Омлет с сыром' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Омлет с сыром' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Омлет с сыром' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Омлет с сыром' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Омлет с сыром' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: яйца, сыр твёрдый и молоко. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Омлет с сыром';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Омлет с сыром' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Омлет с сыром';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Омлет с сыром' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 10 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Омлет с сыром';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Омлет с сыром' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Омлет с сыром';

 -- Рецепт 003: Сырники классические
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Сырники классические')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Сырники классические',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Завтраки'),25,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Сырники классические' AND i.Name=N'Творог')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Сырники классические' AND i.Name=N'Творог';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Сырники классические' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Сырники классические' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Сырники классические' AND i.Name=N'Мука пшеничная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Сырники классические' AND i.Name=N'Мука пшеничная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Сырники классические' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Сырники классические' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Сырники классические' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Сырники классические' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Сырники классические' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Сырники классические' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Сырники классические' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: творог, яйца и мука пшеничная. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Сырники классические';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Сырники классические' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Сырники классические';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Сырники классические' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 25 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Сырники классические';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Сырники классические' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Сырники классические';

 -- Рецепт 004: Творожная запеканка
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Творожная запеканка')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Творожная запеканка',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Завтраки'),50,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Творожная запеканка' AND i.Name=N'Творог')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Творожная запеканка' AND i.Name=N'Творог';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Творожная запеканка' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Творожная запеканка' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Творожная запеканка' AND i.Name=N'Манная крупа')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Творожная запеканка' AND i.Name=N'Манная крупа';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Творожная запеканка' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Творожная запеканка' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Творожная запеканка' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Творожная запеканка' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Творожная запеканка' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Творожная запеканка' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Творожная запеканка' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: творог, яйца и манная крупа. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Творожная запеканка';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Творожная запеканка' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Творожная запеканка';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Творожная запеканка' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 50 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Творожная запеканка';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Творожная запеканка' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Творожная запеканка';

 -- Рецепт 005: Овсяная каша с бананом
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Овсяная каша с бананом')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Овсяная каша с бананом',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Завтраки'),10,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овсяная каша с бананом' AND i.Name=N'Овсяные хлопья')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овсяная каша с бананом' AND i.Name=N'Овсяные хлопья';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овсяная каша с бананом' AND i.Name=N'Бананы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овсяная каша с бананом' AND i.Name=N'Бананы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овсяная каша с бананом' AND i.Name=N'Молоко')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овсяная каша с бананом' AND i.Name=N'Молоко';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овсяная каша с бананом' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овсяная каша с бананом' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овсяная каша с бананом' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овсяная каша с бананом' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овсяная каша с бананом' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овсяная каша с бананом' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Овсяная каша с бананом' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: овсяные хлопья, бананы и молоко. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Овсяная каша с бананом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Овсяная каша с бананом' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Овсяная каша с бананом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Овсяная каша с бананом' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 10 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Овсяная каша с бананом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Овсяная каша с бананом' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Овсяная каша с бананом';

 -- Рецепт 006: Рисовая молочная каша
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Рисовая молочная каша')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Рисовая молочная каша',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Завтраки'),30,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рисовая молочная каша' AND i.Name=N'Рис')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рисовая молочная каша' AND i.Name=N'Рис';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рисовая молочная каша' AND i.Name=N'Молоко')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рисовая молочная каша' AND i.Name=N'Молоко';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рисовая молочная каша' AND i.Name=N'Сахар')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рисовая молочная каша' AND i.Name=N'Сахар';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рисовая молочная каша' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рисовая молочная каша' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рисовая молочная каша' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рисовая молочная каша' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рисовая молочная каша' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рисовая молочная каша' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рисовая молочная каша' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: рис, молоко и сахар. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Рисовая молочная каша';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рисовая молочная каша' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Рисовая молочная каша';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рисовая молочная каша' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 30 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Рисовая молочная каша';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рисовая молочная каша' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Рисовая молочная каша';

 -- Рецепт 007: Пшённая каша с тыквой
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Пшённая каша с тыквой')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Пшённая каша с тыквой',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Завтраки'),30,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пшённая каша с тыквой' AND i.Name=N'Пшено')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пшённая каша с тыквой' AND i.Name=N'Пшено';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пшённая каша с тыквой' AND i.Name=N'Тыква')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пшённая каша с тыквой' AND i.Name=N'Тыква';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пшённая каша с тыквой' AND i.Name=N'Молоко')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пшённая каша с тыквой' AND i.Name=N'Молоко';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пшённая каша с тыквой' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пшённая каша с тыквой' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пшённая каша с тыквой' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пшённая каша с тыквой' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пшённая каша с тыквой' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пшённая каша с тыквой' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пшённая каша с тыквой' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: пшено, тыква и молоко. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Пшённая каша с тыквой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пшённая каша с тыквой' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Пшённая каша с тыквой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пшённая каша с тыквой' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 30 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Пшённая каша с тыквой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пшённая каша с тыквой' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Пшённая каша с тыквой';

 -- Рецепт 008: Гречневая каша с яйцом
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Гречневая каша с яйцом')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Гречневая каша с яйцом',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Завтраки'),20,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гречневая каша с яйцом' AND i.Name=N'Гречка')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гречневая каша с яйцом' AND i.Name=N'Гречка';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гречневая каша с яйцом' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гречневая каша с яйцом' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гречневая каша с яйцом' AND i.Name=N'Сливочное масло')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гречневая каша с яйцом' AND i.Name=N'Сливочное масло';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гречневая каша с яйцом' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гречневая каша с яйцом' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гречневая каша с яйцом' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гречневая каша с яйцом' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гречневая каша с яйцом' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гречневая каша с яйцом' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гречневая каша с яйцом' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: гречка, яйца и сливочное масло. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Гречневая каша с яйцом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гречневая каша с яйцом' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Гречневая каша с яйцом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гречневая каша с яйцом' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 20 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Гречневая каша с яйцом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гречневая каша с яйцом' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Гречневая каша с яйцом';

 -- Рецепт 009: Блины на молоке
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Блины на молоке')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Блины на молоке',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Завтраки'),35,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Блины на молоке' AND i.Name=N'Мука пшеничная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Блины на молоке' AND i.Name=N'Мука пшеничная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Блины на молоке' AND i.Name=N'Молоко')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Блины на молоке' AND i.Name=N'Молоко';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Блины на молоке' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Блины на молоке' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Блины на молоке' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Блины на молоке' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Блины на молоке' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Блины на молоке' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Блины на молоке' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Блины на молоке' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Блины на молоке' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: мука пшеничная, молоко и яйца. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Блины на молоке';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Блины на молоке' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Блины на молоке';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Блины на молоке' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 35 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Блины на молоке';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Блины на молоке' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Блины на молоке';

 -- Рецепт 010: Оладьи на кефире
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Оладьи на кефире')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Оладьи на кефире',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Завтраки'),25,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Оладьи на кефире' AND i.Name=N'Мука пшеничная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Оладьи на кефире' AND i.Name=N'Мука пшеничная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Оладьи на кефире' AND i.Name=N'Кефир')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Оладьи на кефире' AND i.Name=N'Кефир';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Оладьи на кефире' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Оладьи на кефире' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Оладьи на кефире' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Оладьи на кефире' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Оладьи на кефире' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Оладьи на кефире' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Оладьи на кефире' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Оладьи на кефире' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Оладьи на кефире' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: мука пшеничная, кефир и яйца. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Оладьи на кефире';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Оладьи на кефире' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Оладьи на кефире';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Оладьи на кефире' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 25 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Оладьи на кефире';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Оладьи на кефире' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Оладьи на кефире';

 -- Рецепт 011: Гренки с сыром
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Гренки с сыром')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Гренки с сыром',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Завтраки'),15,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гренки с сыром' AND i.Name=N'Хлеб')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гренки с сыром' AND i.Name=N'Хлеб';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гренки с сыром' AND i.Name=N'Сыр твёрдый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гренки с сыром' AND i.Name=N'Сыр твёрдый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гренки с сыром' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гренки с сыром' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гренки с сыром' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гренки с сыром' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гренки с сыром' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гренки с сыром' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гренки с сыром' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гренки с сыром' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гренки с сыром' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: хлеб, сыр твёрдый и яйца. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Гренки с сыром';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гренки с сыром' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Гренки с сыром';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гренки с сыром' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 15 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Гренки с сыром';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гренки с сыром' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Гренки с сыром';

 -- Рецепт 012: Тосты с творожным сыром
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Тосты с творожным сыром')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Тосты с творожным сыром',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Завтраки'),8,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Тосты с творожным сыром' AND i.Name=N'Хлеб')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Тосты с творожным сыром' AND i.Name=N'Хлеб';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Тосты с творожным сыром' AND i.Name=N'Творожный сыр')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Тосты с творожным сыром' AND i.Name=N'Творожный сыр';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Тосты с творожным сыром' AND i.Name=N'Огурцы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Тосты с творожным сыром' AND i.Name=N'Огурцы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Тосты с творожным сыром' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Тосты с творожным сыром' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Тосты с творожным сыром' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Тосты с творожным сыром' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Тосты с творожным сыром' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Тосты с творожным сыром' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Тосты с творожным сыром' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: хлеб, творожный сыр и огурцы. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Тосты с творожным сыром';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Тосты с творожным сыром' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Тосты с творожным сыром';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Тосты с творожным сыром' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 8 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Тосты с творожным сыром';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Тосты с творожным сыром' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Тосты с творожным сыром';

 -- Рецепт 013: Яичница с луком
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Яичница с луком')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Яичница с луком',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Завтраки'),8,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яичница с луком' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яичница с луком' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яичница с луком' AND i.Name=N'Лук репчатый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яичница с луком' AND i.Name=N'Лук репчатый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яичница с луком' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яичница с луком' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яичница с луком' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яичница с луком' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яичница с луком' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яичница с луком' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яичница с луком' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яичница с луком' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Яичница с луком' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: яйца, лук репчатый и масло растительное. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Яичница с луком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Яичница с луком' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Яичница с луком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Яичница с луком' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 8 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Яичница с луком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Яичница с луком' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Яичница с луком';

 -- Рецепт 014: Запечённые яблоки с творогом
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Запечённые яблоки с творогом')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Запечённые яблоки с творогом',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Завтраки'),25,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые яблоки с творогом' AND i.Name=N'Яблоки')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые яблоки с творогом' AND i.Name=N'Яблоки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые яблоки с творогом' AND i.Name=N'Творог')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые яблоки с творогом' AND i.Name=N'Творог';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые яблоки с творогом' AND i.Name=N'Мёд')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые яблоки с творогом' AND i.Name=N'Мёд';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые яблоки с творогом' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые яблоки с творогом' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые яблоки с творогом' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые яблоки с творогом' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые яблоки с творогом' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые яблоки с творогом' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Запечённые яблоки с творогом' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: яблоки, творог и мёд. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Запечённые яблоки с творогом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Запечённые яблоки с творогом' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Запечённые яблоки с творогом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Запечённые яблоки с творогом' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 25 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Запечённые яблоки с творогом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Запечённые яблоки с творогом' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Запечённые яблоки с творогом';

 -- Рецепт 015: Манная каша
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Манная каша')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Манная каша',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Завтраки'),12,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Манная каша' AND i.Name=N'Манная крупа')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Манная каша' AND i.Name=N'Манная крупа';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Манная каша' AND i.Name=N'Молоко')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Манная каша' AND i.Name=N'Молоко';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Манная каша' AND i.Name=N'Сахар')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Манная каша' AND i.Name=N'Сахар';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Манная каша' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Манная каша' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Манная каша' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Манная каша' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Манная каша' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Манная каша' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Манная каша' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: манная крупа, молоко и сахар. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Манная каша';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Манная каша' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Манная каша';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Манная каша' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 12 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Манная каша';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Манная каша' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Манная каша';

 -- Рецепт 016: Щи из свежей капусты
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Щи из свежей капусты')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Щи из свежей капусты',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Первые блюда'),60,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Щи из свежей капусты' AND i.Name=N'Капуста белокочанная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Щи из свежей капусты' AND i.Name=N'Капуста белокочанная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Щи из свежей капусты' AND i.Name=N'Картофель')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Щи из свежей капусты' AND i.Name=N'Картофель';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Щи из свежей капусты' AND i.Name=N'Морковь')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Щи из свежей капусты' AND i.Name=N'Морковь';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Щи из свежей капусты' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Щи из свежей капусты' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Щи из свежей капусты' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Щи из свежей капусты' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Щи из свежей капусты' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Щи из свежей капусты' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Щи из свежей капусты' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Промойте и подготовьте капуста белокочанная, картофель и морковь. Нарежьте овощи небольшими кусочками.' FROM dbo.Recipes WHERE Name=N'Щи из свежей капусты';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Щи из свежей капусты' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'В кастрюле доведите до кипения воду или бульон. Добавьте основной ингредиент с учётом времени его приготовления.' FROM dbo.Recipes WHERE Name=N'Щи из свежей капусты';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Щи из свежей капусты' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте овощи и остальные ингредиенты. Варите на умеренном огне до мягкости продуктов, периодически снимая пену.' FROM dbo.Recipes WHERE Name=N'Щи из свежей капусты';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Щи из свежей капусты' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Посолите и поперчите по вкусу. Доведите до готовности, дайте настояться 5–10 минут и подавайте.' FROM dbo.Recipes WHERE Name=N'Щи из свежей капусты';

 -- Рецепт 017: Борщ домашний
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Борщ домашний')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Борщ домашний',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Первые блюда'),90,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Борщ домашний' AND i.Name=N'Свёкла')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Борщ домашний' AND i.Name=N'Свёкла';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Борщ домашний' AND i.Name=N'Капуста белокочанная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Борщ домашний' AND i.Name=N'Капуста белокочанная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Борщ домашний' AND i.Name=N'Говядина')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Борщ домашний' AND i.Name=N'Говядина';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Борщ домашний' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Борщ домашний' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Борщ домашний' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Борщ домашний' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Борщ домашний' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Борщ домашний' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Борщ домашний' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Промойте и подготовьте свёкла, капуста белокочанная и говядина. Нарежьте овощи небольшими кусочками.' FROM dbo.Recipes WHERE Name=N'Борщ домашний';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Борщ домашний' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'В кастрюле доведите до кипения воду или бульон. Добавьте основной ингредиент с учётом времени его приготовления.' FROM dbo.Recipes WHERE Name=N'Борщ домашний';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Борщ домашний' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте овощи и остальные ингредиенты. Варите на умеренном огне до мягкости продуктов, периодически снимая пену.' FROM dbo.Recipes WHERE Name=N'Борщ домашний';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Борщ домашний' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Посолите и поперчите по вкусу. Доведите до готовности, дайте настояться 5–10 минут и подавайте.' FROM dbo.Recipes WHERE Name=N'Борщ домашний';

 -- Рецепт 018: Куриный суп с вермишелью
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Куриный суп с вермишелью')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Куриный суп с вермишелью',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Первые блюда'),55,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриный суп с вермишелью' AND i.Name=N'Курица')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриный суп с вермишелью' AND i.Name=N'Курица';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриный суп с вермишелью' AND i.Name=N'Вермишель')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,1,N'ч.л.',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриный суп с вермишелью' AND i.Name=N'Вермишель';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриный суп с вермишелью' AND i.Name=N'Морковь')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриный суп с вермишелью' AND i.Name=N'Морковь';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриный суп с вермишелью' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриный суп с вермишелью' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриный суп с вермишелью' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриный суп с вермишелью' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриный суп с вермишелью' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриный суп с вермишелью' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Куриный суп с вермишелью' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Промойте и подготовьте курица, вермишель и морковь. Нарежьте овощи небольшими кусочками.' FROM dbo.Recipes WHERE Name=N'Куриный суп с вермишелью';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Куриный суп с вермишелью' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'В кастрюле доведите до кипения воду или бульон. Добавьте основной ингредиент с учётом времени его приготовления.' FROM dbo.Recipes WHERE Name=N'Куриный суп с вермишелью';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Куриный суп с вермишелью' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте овощи и остальные ингредиенты. Варите на умеренном огне до мягкости продуктов, периодически снимая пену.' FROM dbo.Recipes WHERE Name=N'Куриный суп с вермишелью';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Куриный суп с вермишелью' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Посолите и поперчите по вкусу. Доведите до готовности, дайте настояться 5–10 минут и подавайте.' FROM dbo.Recipes WHERE Name=N'Куриный суп с вермишелью';

 -- Рецепт 019: Гороховый суп
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Гороховый суп')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Гороховый суп',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Первые блюда'),80,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гороховый суп' AND i.Name=N'Горох колотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гороховый суп' AND i.Name=N'Горох колотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гороховый суп' AND i.Name=N'Картофель')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гороховый суп' AND i.Name=N'Картофель';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гороховый суп' AND i.Name=N'Копчёная курица')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гороховый суп' AND i.Name=N'Копчёная курица';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гороховый суп' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гороховый суп' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гороховый суп' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гороховый суп' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гороховый суп' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гороховый суп' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гороховый суп' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Промойте и подготовьте горох колотый, картофель и копчёная курица. Нарежьте овощи небольшими кусочками.' FROM dbo.Recipes WHERE Name=N'Гороховый суп';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гороховый суп' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'В кастрюле доведите до кипения воду или бульон. Добавьте основной ингредиент с учётом времени его приготовления.' FROM dbo.Recipes WHERE Name=N'Гороховый суп';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гороховый суп' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте овощи и остальные ингредиенты. Варите на умеренном огне до мягкости продуктов, периодически снимая пену.' FROM dbo.Recipes WHERE Name=N'Гороховый суп';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гороховый суп' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Посолите и поперчите по вкусу. Доведите до готовности, дайте настояться 5–10 минут и подавайте.' FROM dbo.Recipes WHERE Name=N'Гороховый суп';

 -- Рецепт 020: Рассольник с перловкой
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Рассольник с перловкой')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Рассольник с перловкой',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Первые блюда'),90,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рассольник с перловкой' AND i.Name=N'Перловка')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рассольник с перловкой' AND i.Name=N'Перловка';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рассольник с перловкой' AND i.Name=N'Солёные огурцы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рассольник с перловкой' AND i.Name=N'Солёные огурцы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рассольник с перловкой' AND i.Name=N'Говядина')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рассольник с перловкой' AND i.Name=N'Говядина';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рассольник с перловкой' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рассольник с перловкой' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рассольник с перловкой' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рассольник с перловкой' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рассольник с перловкой' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рассольник с перловкой' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рассольник с перловкой' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Промойте и подготовьте перловка, солёные огурцы и говядина. Нарежьте овощи небольшими кусочками.' FROM dbo.Recipes WHERE Name=N'Рассольник с перловкой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рассольник с перловкой' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'В кастрюле доведите до кипения воду или бульон. Добавьте основной ингредиент с учётом времени его приготовления.' FROM dbo.Recipes WHERE Name=N'Рассольник с перловкой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рассольник с перловкой' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте овощи и остальные ингредиенты. Варите на умеренном огне до мягкости продуктов, периодически снимая пену.' FROM dbo.Recipes WHERE Name=N'Рассольник с перловкой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рассольник с перловкой' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Посолите и поперчите по вкусу. Доведите до готовности, дайте настояться 5–10 минут и подавайте.' FROM dbo.Recipes WHERE Name=N'Рассольник с перловкой';

 -- Рецепт 021: Суп-пюре из тыквы
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Суп-пюре из тыквы')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Суп-пюре из тыквы',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Первые блюда'),40,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп-пюре из тыквы' AND i.Name=N'Тыква')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп-пюре из тыквы' AND i.Name=N'Тыква';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп-пюре из тыквы' AND i.Name=N'Сливки')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп-пюре из тыквы' AND i.Name=N'Сливки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп-пюре из тыквы' AND i.Name=N'Лук репчатый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп-пюре из тыквы' AND i.Name=N'Лук репчатый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп-пюре из тыквы' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп-пюре из тыквы' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп-пюре из тыквы' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп-пюре из тыквы' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп-пюре из тыквы' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп-пюре из тыквы' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Суп-пюре из тыквы' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Промойте и подготовьте тыква, сливки и лук репчатый. Нарежьте овощи небольшими кусочками.' FROM dbo.Recipes WHERE Name=N'Суп-пюре из тыквы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Суп-пюре из тыквы' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'В кастрюле доведите до кипения воду или бульон. Добавьте основной ингредиент с учётом времени его приготовления.' FROM dbo.Recipes WHERE Name=N'Суп-пюре из тыквы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Суп-пюре из тыквы' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте овощи и остальные ингредиенты. Варите на умеренном огне до мягкости продуктов, периодически снимая пену.' FROM dbo.Recipes WHERE Name=N'Суп-пюре из тыквы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Суп-пюре из тыквы' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Посолите и поперчите по вкусу. Доведите до готовности, дайте настояться 5–10 минут и подавайте.' FROM dbo.Recipes WHERE Name=N'Суп-пюре из тыквы';

 -- Рецепт 022: Овощной суп
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Овощной суп')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Овощной суп',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Первые блюда'),40,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощной суп' AND i.Name=N'Картофель')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощной суп' AND i.Name=N'Картофель';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощной суп' AND i.Name=N'Кабачки')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощной суп' AND i.Name=N'Кабачки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощной суп' AND i.Name=N'Морковь')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощной суп' AND i.Name=N'Морковь';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощной суп' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощной суп' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощной суп' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощной суп' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощной суп' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощной суп' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Овощной суп' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Промойте и подготовьте картофель, кабачки и морковь. Нарежьте овощи небольшими кусочками.' FROM dbo.Recipes WHERE Name=N'Овощной суп';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Овощной суп' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'В кастрюле доведите до кипения воду или бульон. Добавьте основной ингредиент с учётом времени его приготовления.' FROM dbo.Recipes WHERE Name=N'Овощной суп';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Овощной суп' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте овощи и остальные ингредиенты. Варите на умеренном огне до мягкости продуктов, периодически снимая пену.' FROM dbo.Recipes WHERE Name=N'Овощной суп';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Овощной суп' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Посолите и поперчите по вкусу. Доведите до готовности, дайте настояться 5–10 минут и подавайте.' FROM dbo.Recipes WHERE Name=N'Овощной суп';

 -- Рецепт 023: Грибной суп с картофелем
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Грибной суп с картофелем')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Грибной суп с картофелем',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Первые блюда'),45,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Грибной суп с картофелем' AND i.Name=N'Шампиньоны')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Грибной суп с картофелем' AND i.Name=N'Шампиньоны';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Грибной суп с картофелем' AND i.Name=N'Картофель')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Грибной суп с картофелем' AND i.Name=N'Картофель';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Грибной суп с картофелем' AND i.Name=N'Сметана')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Грибной суп с картофелем' AND i.Name=N'Сметана';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Грибной суп с картофелем' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Грибной суп с картофелем' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Грибной суп с картофелем' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Грибной суп с картофелем' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Грибной суп с картофелем' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Грибной суп с картофелем' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Грибной суп с картофелем' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Промойте и подготовьте шампиньоны, картофель и сметана. Нарежьте овощи небольшими кусочками.' FROM dbo.Recipes WHERE Name=N'Грибной суп с картофелем';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Грибной суп с картофелем' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'В кастрюле доведите до кипения воду или бульон. Добавьте основной ингредиент с учётом времени его приготовления.' FROM dbo.Recipes WHERE Name=N'Грибной суп с картофелем';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Грибной суп с картофелем' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте овощи и остальные ингредиенты. Варите на умеренном огне до мягкости продуктов, периодически снимая пену.' FROM dbo.Recipes WHERE Name=N'Грибной суп с картофелем';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Грибной суп с картофелем' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Посолите и поперчите по вкусу. Доведите до готовности, дайте настояться 5–10 минут и подавайте.' FROM dbo.Recipes WHERE Name=N'Грибной суп с картофелем';

 -- Рецепт 024: Чечевичный суп
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Чечевичный суп')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Чечевичный суп',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Первые блюда'),40,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Чечевичный суп' AND i.Name=N'Чечевица красная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Чечевичный суп' AND i.Name=N'Чечевица красная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Чечевичный суп' AND i.Name=N'Морковь')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Чечевичный суп' AND i.Name=N'Морковь';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Чечевичный суп' AND i.Name=N'Томаты в собственном соку')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Чечевичный суп' AND i.Name=N'Томаты в собственном соку';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Чечевичный суп' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Чечевичный суп' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Чечевичный суп' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Чечевичный суп' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Чечевичный суп' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Чечевичный суп' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Чечевичный суп' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Промойте и подготовьте чечевица красная, морковь и томаты в собственном соку. Нарежьте овощи небольшими кусочками.' FROM dbo.Recipes WHERE Name=N'Чечевичный суп';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Чечевичный суп' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'В кастрюле доведите до кипения воду или бульон. Добавьте основной ингредиент с учётом времени его приготовления.' FROM dbo.Recipes WHERE Name=N'Чечевичный суп';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Чечевичный суп' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте овощи и остальные ингредиенты. Варите на умеренном огне до мягкости продуктов, периодически снимая пену.' FROM dbo.Recipes WHERE Name=N'Чечевичный суп';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Чечевичный суп' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Посолите и поперчите по вкусу. Доведите до готовности, дайте настояться 5–10 минут и подавайте.' FROM dbo.Recipes WHERE Name=N'Чечевичный суп';

 -- Рецепт 025: Суп с фрикадельками
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Суп с фрикадельками')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Суп с фрикадельками',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Первые блюда'),50,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп с фрикадельками' AND i.Name=N'Фарш мясной')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп с фрикадельками' AND i.Name=N'Фарш мясной';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп с фрикадельками' AND i.Name=N'Картофель')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп с фрикадельками' AND i.Name=N'Картофель';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп с фрикадельками' AND i.Name=N'Вермишель')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,1,N'ч.л.',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп с фрикадельками' AND i.Name=N'Вермишель';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп с фрикадельками' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп с фрикадельками' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп с фрикадельками' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп с фрикадельками' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп с фрикадельками' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп с фрикадельками' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Суп с фрикадельками' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Промойте и подготовьте фарш мясной, картофель и вермишель. Нарежьте овощи небольшими кусочками.' FROM dbo.Recipes WHERE Name=N'Суп с фрикадельками';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Суп с фрикадельками' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'В кастрюле доведите до кипения воду или бульон. Добавьте основной ингредиент с учётом времени его приготовления.' FROM dbo.Recipes WHERE Name=N'Суп с фрикадельками';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Суп с фрикадельками' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте овощи и остальные ингредиенты. Варите на умеренном огне до мягкости продуктов, периодически снимая пену.' FROM dbo.Recipes WHERE Name=N'Суп с фрикадельками';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Суп с фрикадельками' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Посолите и поперчите по вкусу. Доведите до готовности, дайте настояться 5–10 минут и подавайте.' FROM dbo.Recipes WHERE Name=N'Суп с фрикадельками';

 -- Рецепт 026: Суп с фасолью
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Суп с фасолью')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Суп с фасолью',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Первые блюда'),45,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп с фасолью' AND i.Name=N'Фасоль консервированная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп с фасолью' AND i.Name=N'Фасоль консервированная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп с фасолью' AND i.Name=N'Картофель')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп с фасолью' AND i.Name=N'Картофель';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп с фасолью' AND i.Name=N'Морковь')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп с фасолью' AND i.Name=N'Морковь';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп с фасолью' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп с фасолью' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп с фасолью' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп с фасолью' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Суп с фасолью' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Суп с фасолью' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Суп с фасолью' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Промойте и подготовьте фасоль консервированная, картофель и морковь. Нарежьте овощи небольшими кусочками.' FROM dbo.Recipes WHERE Name=N'Суп с фасолью';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Суп с фасолью' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'В кастрюле доведите до кипения воду или бульон. Добавьте основной ингредиент с учётом времени его приготовления.' FROM dbo.Recipes WHERE Name=N'Суп с фасолью';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Суп с фасолью' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте овощи и остальные ингредиенты. Варите на умеренном огне до мягкости продуктов, периодически снимая пену.' FROM dbo.Recipes WHERE Name=N'Суп с фасолью';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Суп с фасолью' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Посолите и поперчите по вкусу. Доведите до готовности, дайте настояться 5–10 минут и подавайте.' FROM dbo.Recipes WHERE Name=N'Суп с фасолью';

 -- Рецепт 027: Уха из белой рыбы
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Уха из белой рыбы')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Уха из белой рыбы',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Первые блюда'),45,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Уха из белой рыбы' AND i.Name=N'Филе белой рыбы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Уха из белой рыбы' AND i.Name=N'Филе белой рыбы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Уха из белой рыбы' AND i.Name=N'Картофель')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Уха из белой рыбы' AND i.Name=N'Картофель';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Уха из белой рыбы' AND i.Name=N'Лук репчатый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Уха из белой рыбы' AND i.Name=N'Лук репчатый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Уха из белой рыбы' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Уха из белой рыбы' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Уха из белой рыбы' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Уха из белой рыбы' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Уха из белой рыбы' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Уха из белой рыбы' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Уха из белой рыбы' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Промойте и подготовьте филе белой рыбы, картофель и лук репчатый. Нарежьте овощи небольшими кусочками.' FROM dbo.Recipes WHERE Name=N'Уха из белой рыбы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Уха из белой рыбы' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'В кастрюле доведите до кипения воду или бульон. Добавьте основной ингредиент с учётом времени его приготовления.' FROM dbo.Recipes WHERE Name=N'Уха из белой рыбы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Уха из белой рыбы' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте овощи и остальные ингредиенты. Варите на умеренном огне до мягкости продуктов, периодически снимая пену.' FROM dbo.Recipes WHERE Name=N'Уха из белой рыбы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Уха из белой рыбы' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Посолите и поперчите по вкусу. Доведите до готовности, дайте настояться 5–10 минут и подавайте.' FROM dbo.Recipes WHERE Name=N'Уха из белой рыбы';

 -- Рецепт 028: Курица запечённая с картофелем
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Курица запечённая с картофелем')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Курица запечённая с картофелем',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),60,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Курица запечённая с картофелем' AND i.Name=N'Куриные бёдра')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Курица запечённая с картофелем' AND i.Name=N'Куриные бёдра';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Курица запечённая с картофелем' AND i.Name=N'Картофель')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Курица запечённая с картофелем' AND i.Name=N'Картофель';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Курица запечённая с картофелем' AND i.Name=N'Чеснок')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Курица запечённая с картофелем' AND i.Name=N'Чеснок';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Курица запечённая с картофелем' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Курица запечённая с картофелем' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Курица запечённая с картофелем' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Курица запечённая с картофелем' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Курица запечённая с картофелем' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Курица запечённая с картофелем' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Курица запечённая с картофелем' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте куриные бёдра, картофель и чеснок. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Курица запечённая с картофелем';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Курица запечённая с картофелем' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Курица запечённая с картофелем';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Курица запечённая с картофелем' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 60 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Курица запечённая с картофелем';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Курица запечённая с картофелем' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Курица запечённая с картофелем';

 -- Рецепт 029: Куриные котлеты
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Куриные котлеты')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Куриные котлеты',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),35,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриные котлеты' AND i.Name=N'Куриный фарш')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриные котлеты' AND i.Name=N'Куриный фарш';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриные котлеты' AND i.Name=N'Лук репчатый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриные котлеты' AND i.Name=N'Лук репчатый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриные котлеты' AND i.Name=N'Панировочные сухари')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриные котлеты' AND i.Name=N'Панировочные сухари';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриные котлеты' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриные котлеты' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриные котлеты' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриные котлеты' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриные котлеты' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриные котлеты' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Куриные котлеты' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте куриный фарш, лук репчатый и панировочные сухари. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Куриные котлеты';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Куриные котлеты' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Куриные котлеты';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Куриные котлеты' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 35 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Куриные котлеты';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Куриные котлеты' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Куриные котлеты';

 -- Рецепт 030: Тефтели в томатном соусе
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Тефтели в томатном соусе')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Тефтели в томатном соусе',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),50,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Тефтели в томатном соусе' AND i.Name=N'Фарш мясной')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Тефтели в томатном соусе' AND i.Name=N'Фарш мясной';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Тефтели в томатном соусе' AND i.Name=N'Рис')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Тефтели в томатном соусе' AND i.Name=N'Рис';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Тефтели в томатном соусе' AND i.Name=N'Томаты в собственном соку')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Тефтели в томатном соусе' AND i.Name=N'Томаты в собственном соку';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Тефтели в томатном соусе' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Тефтели в томатном соусе' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Тефтели в томатном соусе' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Тефтели в томатном соусе' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Тефтели в томатном соусе' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Тефтели в томатном соусе' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Тефтели в томатном соусе' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте фарш мясной, рис и томаты в собственном соку. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Тефтели в томатном соусе';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Тефтели в томатном соусе' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Тефтели в томатном соусе';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Тефтели в томатном соусе' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 50 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Тефтели в томатном соусе';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Тефтели в томатном соусе' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Тефтели в томатном соусе';

 -- Рецепт 031: Говядина тушёная с овощами
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Говядина тушёная с овощами')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Говядина тушёная с овощами',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),100,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Говядина тушёная с овощами' AND i.Name=N'Говядина')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Говядина тушёная с овощами' AND i.Name=N'Говядина';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Говядина тушёная с овощами' AND i.Name=N'Морковь')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Говядина тушёная с овощами' AND i.Name=N'Морковь';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Говядина тушёная с овощами' AND i.Name=N'Лук репчатый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Говядина тушёная с овощами' AND i.Name=N'Лук репчатый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Говядина тушёная с овощами' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Говядина тушёная с овощами' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Говядина тушёная с овощами' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Говядина тушёная с овощами' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Говядина тушёная с овощами' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Говядина тушёная с овощами' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Говядина тушёная с овощами' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте говядина, морковь и лук репчатый. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Говядина тушёная с овощами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Говядина тушёная с овощами' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Говядина тушёная с овощами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Говядина тушёная с овощами' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 100 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Говядина тушёная с овощами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Говядина тушёная с овощами' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Говядина тушёная с овощами';

 -- Рецепт 032: Свинина с гречкой
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Свинина с гречкой')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Свинина с гречкой',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),55,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свинина с гречкой' AND i.Name=N'Свинина')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свинина с гречкой' AND i.Name=N'Свинина';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свинина с гречкой' AND i.Name=N'Гречка')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свинина с гречкой' AND i.Name=N'Гречка';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свинина с гречкой' AND i.Name=N'Лук репчатый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свинина с гречкой' AND i.Name=N'Лук репчатый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свинина с гречкой' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свинина с гречкой' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свинина с гречкой' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свинина с гречкой' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свинина с гречкой' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свинина с гречкой' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Свинина с гречкой' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте свинина, гречка и лук репчатый. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Свинина с гречкой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Свинина с гречкой' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Свинина с гречкой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Свинина с гречкой' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 55 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Свинина с гречкой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Свинина с гречкой' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Свинина с гречкой';

 -- Рецепт 033: Плов с курицей
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Плов с курицей')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Плов с курицей',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),60,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Плов с курицей' AND i.Name=N'Курица')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Плов с курицей' AND i.Name=N'Курица';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Плов с курицей' AND i.Name=N'Рис')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Плов с курицей' AND i.Name=N'Рис';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Плов с курицей' AND i.Name=N'Морковь')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Плов с курицей' AND i.Name=N'Морковь';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Плов с курицей' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Плов с курицей' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Плов с курицей' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Плов с курицей' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Плов с курицей' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Плов с курицей' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Плов с курицей' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте курица, рис и морковь. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Плов с курицей';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Плов с курицей' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Плов с курицей';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Плов с курицей' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 60 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Плов с курицей';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Плов с курицей' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Плов с курицей';

 -- Рецепт 034: Макароны по-флотски
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Макароны по-флотски')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Макароны по-флотски',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),30,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Макароны по-флотски' AND i.Name=N'Фарш мясной')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Макароны по-флотски' AND i.Name=N'Фарш мясной';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Макароны по-флотски' AND i.Name=N'Макароны')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Макароны по-флотски' AND i.Name=N'Макароны';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Макароны по-флотски' AND i.Name=N'Лук репчатый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Макароны по-флотски' AND i.Name=N'Лук репчатый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Макароны по-флотски' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Макароны по-флотски' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Макароны по-флотски' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Макароны по-флотски' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Макароны по-флотски' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Макароны по-флотски' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Макароны по-флотски' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте фарш мясной, макароны и лук репчатый. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Макароны по-флотски';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Макароны по-флотски' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Макароны по-флотски';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Макароны по-флотски' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 30 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Макароны по-флотски';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Макароны по-флотски' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Макароны по-флотски';

 -- Рецепт 035: Рыба запечённая с лимоном
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Рыба запечённая с лимоном')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Рыба запечённая с лимоном',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),30,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рыба запечённая с лимоном' AND i.Name=N'Филе белой рыбы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рыба запечённая с лимоном' AND i.Name=N'Филе белой рыбы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рыба запечённая с лимоном' AND i.Name=N'Лимон')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рыба запечённая с лимоном' AND i.Name=N'Лимон';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рыба запечённая с лимоном' AND i.Name=N'Сметана')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рыба запечённая с лимоном' AND i.Name=N'Сметана';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рыба запечённая с лимоном' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рыба запечённая с лимоном' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рыба запечённая с лимоном' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рыба запечённая с лимоном' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рыба запечённая с лимоном' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рыба запечённая с лимоном' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рыба запечённая с лимоном' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте филе белой рыбы, лимон и сметана. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Рыба запечённая с лимоном';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рыба запечённая с лимоном' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Рыба запечённая с лимоном';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рыба запечённая с лимоном' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 30 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Рыба запечённая с лимоном';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рыба запечённая с лимоном' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Рыба запечённая с лимоном';

 -- Рецепт 036: Картофельная запеканка с фаршем
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Картофельная запеканка с фаршем')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Картофельная запеканка с фаршем',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),60,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофельная запеканка с фаршем' AND i.Name=N'Фарш мясной')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофельная запеканка с фаршем' AND i.Name=N'Фарш мясной';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофельная запеканка с фаршем' AND i.Name=N'Картофель')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофельная запеканка с фаршем' AND i.Name=N'Картофель';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофельная запеканка с фаршем' AND i.Name=N'Сыр твёрдый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофельная запеканка с фаршем' AND i.Name=N'Сыр твёрдый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофельная запеканка с фаршем' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофельная запеканка с фаршем' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофельная запеканка с фаршем' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофельная запеканка с фаршем' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофельная запеканка с фаршем' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофельная запеканка с фаршем' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Картофельная запеканка с фаршем' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте фарш мясной, картофель и сыр твёрдый. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Картофельная запеканка с фаршем';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Картофельная запеканка с фаршем' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Картофельная запеканка с фаршем';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Картофельная запеканка с фаршем' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 60 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Картофельная запеканка с фаршем';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Картофельная запеканка с фаршем' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Картофельная запеканка с фаршем';

 -- Рецепт 037: Гречка с грибами
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Гречка с грибами')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Гречка с грибами',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),35,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гречка с грибами' AND i.Name=N'Гречка')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гречка с грибами' AND i.Name=N'Гречка';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гречка с грибами' AND i.Name=N'Шампиньоны')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гречка с грибами' AND i.Name=N'Шампиньоны';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гречка с грибами' AND i.Name=N'Лук репчатый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гречка с грибами' AND i.Name=N'Лук репчатый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гречка с грибами' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гречка с грибами' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гречка с грибами' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гречка с грибами' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гречка с грибами' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гречка с грибами' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гречка с грибами' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте гречка, шампиньоны и лук репчатый. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Гречка с грибами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гречка с грибами' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Гречка с грибами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гречка с грибами' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 35 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Гречка с грибами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гречка с грибами' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Гречка с грибами';

 -- Рецепт 038: Рис с овощами
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Рис с овощами')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Рис с овощами',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),30,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рис с овощами' AND i.Name=N'Рис')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рис с овощами' AND i.Name=N'Рис';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рис с овощами' AND i.Name=N'Болгарский перец')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рис с овощами' AND i.Name=N'Болгарский перец';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рис с овощами' AND i.Name=N'Морковь')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рис с овощами' AND i.Name=N'Морковь';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рис с овощами' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рис с овощами' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рис с овощами' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рис с овощами' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рис с овощами' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рис с овощами' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рис с овощами' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте рис, болгарский перец и морковь. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Рис с овощами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рис с овощами' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Рис с овощами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рис с овощами' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 30 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Рис с овощами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рис с овощами' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Рис с овощами';

 -- Рецепт 039: Кабачки фаршированные
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Кабачки фаршированные')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Кабачки фаршированные',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),55,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кабачки фаршированные' AND i.Name=N'Кабачки')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кабачки фаршированные' AND i.Name=N'Кабачки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кабачки фаршированные' AND i.Name=N'Фарш мясной')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кабачки фаршированные' AND i.Name=N'Фарш мясной';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кабачки фаршированные' AND i.Name=N'Рис')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кабачки фаршированные' AND i.Name=N'Рис';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кабачки фаршированные' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кабачки фаршированные' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кабачки фаршированные' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кабачки фаршированные' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кабачки фаршированные' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кабачки фаршированные' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Кабачки фаршированные' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте кабачки, фарш мясной и рис. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Кабачки фаршированные';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Кабачки фаршированные' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Кабачки фаршированные';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Кабачки фаршированные' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 55 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Кабачки фаршированные';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Кабачки фаршированные' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Кабачки фаршированные';

 -- Рецепт 040: Перец фаршированный
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Перец фаршированный')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Перец фаршированный',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),70,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Перец фаршированный' AND i.Name=N'Болгарский перец')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Перец фаршированный' AND i.Name=N'Болгарский перец';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Перец фаршированный' AND i.Name=N'Фарш мясной')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Перец фаршированный' AND i.Name=N'Фарш мясной';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Перец фаршированный' AND i.Name=N'Рис')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Перец фаршированный' AND i.Name=N'Рис';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Перец фаршированный' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Перец фаршированный' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Перец фаршированный' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Перец фаршированный' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Перец фаршированный' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Перец фаршированный' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Перец фаршированный' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте болгарский перец, фарш мясной и рис. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Перец фаршированный';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Перец фаршированный' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Перец фаршированный';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Перец фаршированный' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 70 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Перец фаршированный';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Перец фаршированный' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Перец фаршированный';

 -- Рецепт 041: Куриное филе в сливочном соусе
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Куриное филе в сливочном соусе')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Куриное филе в сливочном соусе',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),30,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриное филе в сливочном соусе' AND i.Name=N'Куриное филе')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриное филе в сливочном соусе' AND i.Name=N'Куриное филе';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриное филе в сливочном соусе' AND i.Name=N'Сливки')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриное филе в сливочном соусе' AND i.Name=N'Сливки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриное филе в сливочном соусе' AND i.Name=N'Чеснок')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриное филе в сливочном соусе' AND i.Name=N'Чеснок';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриное филе в сливочном соусе' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриное филе в сливочном соусе' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриное филе в сливочном соусе' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриное филе в сливочном соусе' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Куриное филе в сливочном соусе' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Куриное филе в сливочном соусе' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Куриное филе в сливочном соусе' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте куриное филе, сливки и чеснок. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Куриное филе в сливочном соусе';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Куриное филе в сливочном соусе' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Куриное филе в сливочном соусе';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Куриное филе в сливочном соусе' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 30 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Куриное филе в сливочном соусе';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Куриное филе в сливочном соусе' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Куриное филе в сливочном соусе';

 -- Рецепт 042: Свинина тушёная с капустой
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Свинина тушёная с капустой')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Свинина тушёная с капустой',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),65,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свинина тушёная с капустой' AND i.Name=N'Свинина')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свинина тушёная с капустой' AND i.Name=N'Свинина';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свинина тушёная с капустой' AND i.Name=N'Капуста белокочанная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свинина тушёная с капустой' AND i.Name=N'Капуста белокочанная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свинина тушёная с капустой' AND i.Name=N'Морковь')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свинина тушёная с капустой' AND i.Name=N'Морковь';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свинина тушёная с капустой' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свинина тушёная с капустой' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свинина тушёная с капустой' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свинина тушёная с капустой' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свинина тушёная с капустой' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свинина тушёная с капустой' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Свинина тушёная с капустой' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте свинина, капуста белокочанная и морковь. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Свинина тушёная с капустой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Свинина тушёная с капустой' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Свинина тушёная с капустой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Свинина тушёная с капустой' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 65 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Свинина тушёная с капустой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Свинина тушёная с капустой' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Свинина тушёная с капустой';

 -- Рецепт 043: Овощное рагу
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Овощное рагу')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Овощное рагу',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),45,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощное рагу' AND i.Name=N'Картофель')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощное рагу' AND i.Name=N'Картофель';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощное рагу' AND i.Name=N'Кабачки')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощное рагу' AND i.Name=N'Кабачки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощное рагу' AND i.Name=N'Баклажаны')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощное рагу' AND i.Name=N'Баклажаны';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощное рагу' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощное рагу' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощное рагу' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощное рагу' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощное рагу' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощное рагу' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Овощное рагу' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте картофель, кабачки и баклажаны. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Овощное рагу';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Овощное рагу' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Овощное рагу';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Овощное рагу' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 45 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Овощное рагу';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Овощное рагу' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Овощное рагу';

 -- Рецепт 044: Паста с курицей
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Паста с курицей')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Паста с курицей',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),30,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Паста с курицей' AND i.Name=N'Макароны')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Паста с курицей' AND i.Name=N'Макароны';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Паста с курицей' AND i.Name=N'Куриное филе')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Паста с курицей' AND i.Name=N'Куриное филе';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Паста с курицей' AND i.Name=N'Сливки')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Паста с курицей' AND i.Name=N'Сливки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Паста с курицей' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Паста с курицей' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Паста с курицей' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Паста с курицей' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Паста с курицей' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Паста с курицей' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Паста с курицей' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте макароны, куриное филе и сливки. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Паста с курицей';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Паста с курицей' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Паста с курицей';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Паста с курицей' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 30 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Паста с курицей';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Паста с курицей' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Паста с курицей';

 -- Рецепт 045: Запечённые рыбные котлеты
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Запечённые рыбные котлеты')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Запечённые рыбные котлеты',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),40,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые рыбные котлеты' AND i.Name=N'Филе белой рыбы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые рыбные котлеты' AND i.Name=N'Филе белой рыбы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые рыбные котлеты' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые рыбные котлеты' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые рыбные котлеты' AND i.Name=N'Панировочные сухари')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые рыбные котлеты' AND i.Name=N'Панировочные сухари';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые рыбные котлеты' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые рыбные котлеты' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые рыбные котлеты' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые рыбные котлеты' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые рыбные котлеты' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые рыбные котлеты' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Запечённые рыбные котлеты' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте филе белой рыбы, яйца и панировочные сухари. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Запечённые рыбные котлеты';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Запечённые рыбные котлеты' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Запечённые рыбные котлеты';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Запечённые рыбные котлеты' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 40 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Запечённые рыбные котлеты';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Запечённые рыбные котлеты' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Запечённые рыбные котлеты';

 -- Рецепт 046: Картофель по-деревенски
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Картофель по-деревенски')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Картофель по-деревенски',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),40,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофель по-деревенски' AND i.Name=N'Картофель')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофель по-деревенски' AND i.Name=N'Картофель';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофель по-деревенски' AND i.Name=N'Паприка молотая')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофель по-деревенски' AND i.Name=N'Паприка молотая';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофель по-деревенски' AND i.Name=N'Чеснок')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофель по-деревенски' AND i.Name=N'Чеснок';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофель по-деревенски' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофель по-деревенски' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофель по-деревенски' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофель по-деревенски' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофель по-деревенски' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофель по-деревенски' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Картофель по-деревенски' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте картофель, паприка молотая и чеснок. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Картофель по-деревенски';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Картофель по-деревенски' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Картофель по-деревенски';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Картофель по-деревенски' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 40 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Картофель по-деревенски';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Картофель по-деревенски' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Картофель по-деревенски';

 -- Рецепт 047: Голубцы ленивые
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Голубцы ленивые')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Голубцы ленивые',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Вторые блюда'),55,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Голубцы ленивые' AND i.Name=N'Фарш мясной')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Голубцы ленивые' AND i.Name=N'Фарш мясной';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Голубцы ленивые' AND i.Name=N'Капуста белокочанная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Голубцы ленивые' AND i.Name=N'Капуста белокочанная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Голубцы ленивые' AND i.Name=N'Рис')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Голубцы ленивые' AND i.Name=N'Рис';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Голубцы ленивые' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Голубцы ленивые' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Голубцы ленивые' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Голубцы ленивые' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Голубцы ленивые' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Голубцы ленивые' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Голубцы ленивые' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте фарш мясной, капуста белокочанная и рис. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Голубцы ленивые';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Голубцы ленивые' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Голубцы ленивые';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Голубцы ленивые' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 55 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Голубцы ленивые';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Голубцы ленивые' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Голубцы ленивые';

 -- Рецепт 048: Салат из огурцов и помидоров
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Салат из огурцов и помидоров')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Салат из огурцов и помидоров',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Салаты'),5,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из огурцов и помидоров' AND i.Name=N'Огурцы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из огурцов и помидоров' AND i.Name=N'Огурцы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из огурцов и помидоров' AND i.Name=N'Помидоры')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из огурцов и помидоров' AND i.Name=N'Помидоры';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из огурцов и помидоров' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из огурцов и помидоров' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из огурцов и помидоров' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из огурцов и помидоров' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из огурцов и помидоров' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из огурцов и помидоров' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из огурцов и помидоров' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из огурцов и помидоров' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из огурцов и помидоров' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Вымойте и обсушите огурцы, помидоры и масло растительное. При необходимости отварите или обжарьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Салат из огурцов и помидоров';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из огурцов и помидоров' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Нарежьте продукты одинаковыми кусочками и переложите в салатник.' FROM dbo.Recipes WHERE Name=N'Салат из огурцов и помидоров';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из огурцов и помидоров' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте масло, соль и перец. Аккуратно перемешайте.' FROM dbo.Recipes WHERE Name=N'Салат из огурцов и помидоров';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из огурцов и помидоров' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Подавайте сразу после приготовления; заправку добавляйте непосредственно перед подачей.' FROM dbo.Recipes WHERE Name=N'Салат из огурцов и помидоров';

 -- Рецепт 049: Капустный витаминный салат
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Капустный витаминный салат')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Капустный витаминный салат',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Салаты'),10,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Капустный витаминный салат' AND i.Name=N'Капуста белокочанная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Капустный витаминный салат' AND i.Name=N'Капуста белокочанная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Капустный витаминный салат' AND i.Name=N'Морковь')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Капустный витаминный салат' AND i.Name=N'Морковь';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Капустный витаминный салат' AND i.Name=N'Яблоки')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Капустный витаминный салат' AND i.Name=N'Яблоки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Капустный витаминный салат' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Капустный витаминный салат' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Капустный витаминный салат' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Капустный витаминный салат' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Капустный витаминный салат' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Капустный витаминный салат' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Капустный витаминный салат' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Вымойте и обсушите капуста белокочанная, морковь и яблоки. При необходимости отварите или обжарьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Капустный витаминный салат';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Капустный витаминный салат' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Нарежьте продукты одинаковыми кусочками и переложите в салатник.' FROM dbo.Recipes WHERE Name=N'Капустный витаминный салат';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Капустный витаминный салат' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте масло, соль и перец. Аккуратно перемешайте.' FROM dbo.Recipes WHERE Name=N'Капустный витаминный салат';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Капустный витаминный салат' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Подавайте сразу после приготовления; заправку добавляйте непосредственно перед подачей.' FROM dbo.Recipes WHERE Name=N'Капустный витаминный салат';

 -- Рецепт 050: Салат с редисом и огурцом
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Салат с редисом и огурцом')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Салат с редисом и огурцом',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Салаты'),8,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с редисом и огурцом' AND i.Name=N'Редис')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с редисом и огурцом' AND i.Name=N'Редис';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с редисом и огурцом' AND i.Name=N'Огурцы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с редисом и огурцом' AND i.Name=N'Огурцы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с редисом и огурцом' AND i.Name=N'Сметана')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с редисом и огурцом' AND i.Name=N'Сметана';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с редисом и огурцом' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с редисом и огурцом' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с редисом и огурцом' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с редисом и огурцом' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с редисом и огурцом' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с редисом и огурцом' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с редисом и огурцом' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Вымойте и обсушите редис, огурцы и сметана. При необходимости отварите или обжарьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Салат с редисом и огурцом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с редисом и огурцом' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Нарежьте продукты одинаковыми кусочками и переложите в салатник.' FROM dbo.Recipes WHERE Name=N'Салат с редисом и огурцом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с редисом и огурцом' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте масло, соль и перец. Аккуратно перемешайте.' FROM dbo.Recipes WHERE Name=N'Салат с редисом и огурцом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с редисом и огурцом' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Подавайте сразу после приготовления; заправку добавляйте непосредственно перед подачей.' FROM dbo.Recipes WHERE Name=N'Салат с редисом и огурцом';

 -- Рецепт 051: Салат с жареным баклажаном
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Салат с жареным баклажаном')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Салат с жареным баклажаном',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Салаты'),20,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с жареным баклажаном' AND i.Name=N'Баклажаны')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с жареным баклажаном' AND i.Name=N'Баклажаны';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с жареным баклажаном' AND i.Name=N'Помидоры')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с жареным баклажаном' AND i.Name=N'Помидоры';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с жареным баклажаном' AND i.Name=N'Зелень')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с жареным баклажаном' AND i.Name=N'Зелень';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с жареным баклажаном' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с жареным баклажаном' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с жареным баклажаном' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с жареным баклажаном' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с жареным баклажаном' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с жареным баклажаном' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с жареным баклажаном' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Вымойте и обсушите баклажаны, помидоры и зелень. При необходимости отварите или обжарьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Салат с жареным баклажаном';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с жареным баклажаном' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Нарежьте продукты одинаковыми кусочками и переложите в салатник.' FROM dbo.Recipes WHERE Name=N'Салат с жареным баклажаном';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с жареным баклажаном' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте масло, соль и перец. Аккуратно перемешайте.' FROM dbo.Recipes WHERE Name=N'Салат с жареным баклажаном';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с жареным баклажаном' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Подавайте сразу после приготовления; заправку добавляйте непосредственно перед подачей.' FROM dbo.Recipes WHERE Name=N'Салат с жареным баклажаном';

 -- Рецепт 052: Свекольный салат с чесноком
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Свекольный салат с чесноком')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Свекольный салат с чесноком',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Салаты'),50,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свекольный салат с чесноком' AND i.Name=N'Свёкла')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свекольный салат с чесноком' AND i.Name=N'Свёкла';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свекольный салат с чесноком' AND i.Name=N'Чеснок')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свекольный салат с чесноком' AND i.Name=N'Чеснок';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свекольный салат с чесноком' AND i.Name=N'Сметана')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свекольный салат с чесноком' AND i.Name=N'Сметана';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свекольный салат с чесноком' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свекольный салат с чесноком' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свекольный салат с чесноком' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свекольный салат с чесноком' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Свекольный салат с чесноком' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Свекольный салат с чесноком' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Свекольный салат с чесноком' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Вымойте и обсушите свёкла, чеснок и сметана. При необходимости отварите или обжарьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Свекольный салат с чесноком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Свекольный салат с чесноком' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Нарежьте продукты одинаковыми кусочками и переложите в салатник.' FROM dbo.Recipes WHERE Name=N'Свекольный салат с чесноком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Свекольный салат с чесноком' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте масло, соль и перец. Аккуратно перемешайте.' FROM dbo.Recipes WHERE Name=N'Свекольный салат с чесноком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Свекольный салат с чесноком' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Подавайте сразу после приготовления; заправку добавляйте непосредственно перед подачей.' FROM dbo.Recipes WHERE Name=N'Свекольный салат с чесноком';

 -- Рецепт 053: Морковный салат с яблоком
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Морковный салат с яблоком')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Морковный салат с яблоком',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Салаты'),10,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Морковный салат с яблоком' AND i.Name=N'Морковь')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Морковный салат с яблоком' AND i.Name=N'Морковь';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Морковный салат с яблоком' AND i.Name=N'Яблоки')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Морковный салат с яблоком' AND i.Name=N'Яблоки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Морковный салат с яблоком' AND i.Name=N'Лимон')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Морковный салат с яблоком' AND i.Name=N'Лимон';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Морковный салат с яблоком' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Морковный салат с яблоком' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Морковный салат с яблоком' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Морковный салат с яблоком' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Морковный салат с яблоком' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Морковный салат с яблоком' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Морковный салат с яблоком' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Вымойте и обсушите морковь, яблоки и лимон. При необходимости отварите или обжарьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Морковный салат с яблоком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Морковный салат с яблоком' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Нарежьте продукты одинаковыми кусочками и переложите в салатник.' FROM dbo.Recipes WHERE Name=N'Морковный салат с яблоком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Морковный салат с яблоком' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте масло, соль и перец. Аккуратно перемешайте.' FROM dbo.Recipes WHERE Name=N'Морковный салат с яблоком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Морковный салат с яблоком' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Подавайте сразу после приготовления; заправку добавляйте непосредственно перед подачей.' FROM dbo.Recipes WHERE Name=N'Морковный салат с яблоком';

 -- Рецепт 054: Салат из огурцов со сметаной
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Салат из огурцов со сметаной')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Салат из огурцов со сметаной',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Салаты'),5,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из огурцов со сметаной' AND i.Name=N'Огурцы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из огурцов со сметаной' AND i.Name=N'Огурцы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из огурцов со сметаной' AND i.Name=N'Сметана')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из огурцов со сметаной' AND i.Name=N'Сметана';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из огурцов со сметаной' AND i.Name=N'Укроп')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из огурцов со сметаной' AND i.Name=N'Укроп';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из огурцов со сметаной' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из огурцов со сметаной' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из огурцов со сметаной' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из огурцов со сметаной' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из огурцов со сметаной' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из огурцов со сметаной' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из огурцов со сметаной' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Вымойте и обсушите огурцы, сметана и укроп. При необходимости отварите или обжарьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Салат из огурцов со сметаной';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из огурцов со сметаной' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Нарежьте продукты одинаковыми кусочками и переложите в салатник.' FROM dbo.Recipes WHERE Name=N'Салат из огурцов со сметаной';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из огурцов со сметаной' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте масло, соль и перец. Аккуратно перемешайте.' FROM dbo.Recipes WHERE Name=N'Салат из огурцов со сметаной';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из огурцов со сметаной' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Подавайте сразу после приготовления; заправку добавляйте непосредственно перед подачей.' FROM dbo.Recipes WHERE Name=N'Салат из огурцов со сметаной';

 -- Рецепт 055: Салат из помидоров с луком
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Салат из помидоров с луком')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Салат из помидоров с луком',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Салаты'),5,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из помидоров с луком' AND i.Name=N'Помидоры')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из помидоров с луком' AND i.Name=N'Помидоры';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из помидоров с луком' AND i.Name=N'Лук репчатый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из помидоров с луком' AND i.Name=N'Лук репчатый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из помидоров с луком' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из помидоров с луком' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из помидоров с луком' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из помидоров с луком' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из помидоров с луком' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из помидоров с луком' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из помидоров с луком' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из помидоров с луком' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из помидоров с луком' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Вымойте и обсушите помидоры, лук репчатый и масло растительное. При необходимости отварите или обжарьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Салат из помидоров с луком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из помидоров с луком' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Нарежьте продукты одинаковыми кусочками и переложите в салатник.' FROM dbo.Recipes WHERE Name=N'Салат из помидоров с луком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из помидоров с луком' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте масло, соль и перец. Аккуратно перемешайте.' FROM dbo.Recipes WHERE Name=N'Салат из помидоров с луком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из помидоров с луком' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Подавайте сразу после приготовления; заправку добавляйте непосредственно перед подачей.' FROM dbo.Recipes WHERE Name=N'Салат из помидоров с луком';

 -- Рецепт 056: Винегрет домашний
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Винегрет домашний')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Винегрет домашний',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Салаты'),60,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Винегрет домашний' AND i.Name=N'Свёкла')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Винегрет домашний' AND i.Name=N'Свёкла';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Винегрет домашний' AND i.Name=N'Картофель')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Винегрет домашний' AND i.Name=N'Картофель';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Винегрет домашний' AND i.Name=N'Солёные огурцы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Винегрет домашний' AND i.Name=N'Солёные огурцы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Винегрет домашний' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Винегрет домашний' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Винегрет домашний' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Винегрет домашний' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Винегрет домашний' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Винегрет домашний' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Винегрет домашний' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Вымойте и обсушите свёкла, картофель и солёные огурцы. При необходимости отварите или обжарьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Винегрет домашний';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Винегрет домашний' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Нарежьте продукты одинаковыми кусочками и переложите в салатник.' FROM dbo.Recipes WHERE Name=N'Винегрет домашний';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Винегрет домашний' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте масло, соль и перец. Аккуратно перемешайте.' FROM dbo.Recipes WHERE Name=N'Винегрет домашний';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Винегрет домашний' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Подавайте сразу после приготовления; заправку добавляйте непосредственно перед подачей.' FROM dbo.Recipes WHERE Name=N'Винегрет домашний';

 -- Рецепт 057: Салат с курицей и кукурузой
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Салат с курицей и кукурузой')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Салат с курицей и кукурузой',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Салаты'),25,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с курицей и кукурузой' AND i.Name=N'Куриное филе')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с курицей и кукурузой' AND i.Name=N'Куриное филе';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с курицей и кукурузой' AND i.Name=N'Кукуруза консервированная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с курицей и кукурузой' AND i.Name=N'Кукуруза консервированная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с курицей и кукурузой' AND i.Name=N'Огурцы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с курицей и кукурузой' AND i.Name=N'Огурцы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с курицей и кукурузой' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с курицей и кукурузой' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с курицей и кукурузой' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с курицей и кукурузой' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с курицей и кукурузой' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с курицей и кукурузой' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с курицей и кукурузой' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Вымойте и обсушите куриное филе, кукуруза консервированная и огурцы. При необходимости отварите или обжарьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Салат с курицей и кукурузой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с курицей и кукурузой' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Нарежьте продукты одинаковыми кусочками и переложите в салатник.' FROM dbo.Recipes WHERE Name=N'Салат с курицей и кукурузой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с курицей и кукурузой' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте масло, соль и перец. Аккуратно перемешайте.' FROM dbo.Recipes WHERE Name=N'Салат с курицей и кукурузой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с курицей и кукурузой' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Подавайте сразу после приготовления; заправку добавляйте непосредственно перед подачей.' FROM dbo.Recipes WHERE Name=N'Салат с курицей и кукурузой';

 -- Рецепт 058: Салат с яйцом и зелёным горошком
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Салат с яйцом и зелёным горошком')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Салат с яйцом и зелёным горошком',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Салаты'),15,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с яйцом и зелёным горошком' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с яйцом и зелёным горошком' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с яйцом и зелёным горошком' AND i.Name=N'Горошек зелёный')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с яйцом и зелёным горошком' AND i.Name=N'Горошек зелёный';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с яйцом и зелёным горошком' AND i.Name=N'Огурцы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с яйцом и зелёным горошком' AND i.Name=N'Огурцы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с яйцом и зелёным горошком' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с яйцом и зелёным горошком' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с яйцом и зелёным горошком' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с яйцом и зелёным горошком' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с яйцом и зелёным горошком' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с яйцом и зелёным горошком' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с яйцом и зелёным горошком' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Вымойте и обсушите яйца, горошек зелёный и огурцы. При необходимости отварите или обжарьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Салат с яйцом и зелёным горошком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с яйцом и зелёным горошком' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Нарежьте продукты одинаковыми кусочками и переложите в салатник.' FROM dbo.Recipes WHERE Name=N'Салат с яйцом и зелёным горошком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с яйцом и зелёным горошком' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте масло, соль и перец. Аккуратно перемешайте.' FROM dbo.Recipes WHERE Name=N'Салат с яйцом и зелёным горошком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с яйцом и зелёным горошком' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Подавайте сразу после приготовления; заправку добавляйте непосредственно перед подачей.' FROM dbo.Recipes WHERE Name=N'Салат с яйцом и зелёным горошком';

 -- Рецепт 059: Салат из моркови с чесноком
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Салат из моркови с чесноком')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Салат из моркови с чесноком',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Салаты'),10,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из моркови с чесноком' AND i.Name=N'Морковь')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из моркови с чесноком' AND i.Name=N'Морковь';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из моркови с чесноком' AND i.Name=N'Чеснок')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из моркови с чесноком' AND i.Name=N'Чеснок';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из моркови с чесноком' AND i.Name=N'Майонез')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из моркови с чесноком' AND i.Name=N'Майонез';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из моркови с чесноком' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из моркови с чесноком' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из моркови с чесноком' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из моркови с чесноком' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из моркови с чесноком' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из моркови с чесноком' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из моркови с чесноком' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Вымойте и обсушите морковь, чеснок и майонез. При необходимости отварите или обжарьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Салат из моркови с чесноком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из моркови с чесноком' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Нарежьте продукты одинаковыми кусочками и переложите в салатник.' FROM dbo.Recipes WHERE Name=N'Салат из моркови с чесноком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из моркови с чесноком' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте масло, соль и перец. Аккуратно перемешайте.' FROM dbo.Recipes WHERE Name=N'Салат из моркови с чесноком';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из моркови с чесноком' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Подавайте сразу после приготовления; заправку добавляйте непосредственно перед подачей.' FROM dbo.Recipes WHERE Name=N'Салат из моркови с чесноком';

 -- Рецепт 060: Салат из редьки
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Салат из редьки')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Салат из редьки',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Салаты'),12,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из редьки' AND i.Name=N'Редька')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из редьки' AND i.Name=N'Редька';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из редьки' AND i.Name=N'Морковь')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из редьки' AND i.Name=N'Морковь';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из редьки' AND i.Name=N'Сметана')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из редьки' AND i.Name=N'Сметана';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из редьки' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из редьки' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из редьки' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из редьки' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат из редьки' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат из редьки' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из редьки' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Вымойте и обсушите редька, морковь и сметана. При необходимости отварите или обжарьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Салат из редьки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из редьки' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Нарежьте продукты одинаковыми кусочками и переложите в салатник.' FROM dbo.Recipes WHERE Name=N'Салат из редьки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из редьки' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте масло, соль и перец. Аккуратно перемешайте.' FROM dbo.Recipes WHERE Name=N'Салат из редьки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат из редьки' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Подавайте сразу после приготовления; заправку добавляйте непосредственно перед подачей.' FROM dbo.Recipes WHERE Name=N'Салат из редьки';

 -- Рецепт 061: Салат картофельный
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Салат картофельный')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Салат картофельный',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Салаты'),35,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат картофельный' AND i.Name=N'Картофель')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат картофельный' AND i.Name=N'Картофель';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат картофельный' AND i.Name=N'Солёные огурцы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат картофельный' AND i.Name=N'Солёные огурцы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат картофельный' AND i.Name=N'Зелёный лук')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат картофельный' AND i.Name=N'Зелёный лук';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат картофельный' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат картофельный' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат картофельный' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат картофельный' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат картофельный' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат картофельный' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат картофельный' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Вымойте и обсушите картофель, солёные огурцы и зелёный лук. При необходимости отварите или обжарьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Салат картофельный';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат картофельный' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Нарежьте продукты одинаковыми кусочками и переложите в салатник.' FROM dbo.Recipes WHERE Name=N'Салат картофельный';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат картофельный' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте масло, соль и перец. Аккуратно перемешайте.' FROM dbo.Recipes WHERE Name=N'Салат картофельный';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат картофельный' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Подавайте сразу после приготовления; заправку добавляйте непосредственно перед подачей.' FROM dbo.Recipes WHERE Name=N'Салат картофельный';

 -- Рецепт 062: Салат с фасолью и овощами
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Салат с фасолью и овощами')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Салат с фасолью и овощами',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Салаты'),12,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с фасолью и овощами' AND i.Name=N'Фасоль консервированная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с фасолью и овощами' AND i.Name=N'Фасоль консервированная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с фасолью и овощами' AND i.Name=N'Помидоры')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с фасолью и овощами' AND i.Name=N'Помидоры';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с фасолью и овощами' AND i.Name=N'Болгарский перец')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с фасолью и овощами' AND i.Name=N'Болгарский перец';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с фасолью и овощами' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с фасолью и овощами' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с фасолью и овощами' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с фасолью и овощами' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Салат с фасолью и овощами' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Салат с фасолью и овощами' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с фасолью и овощами' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Вымойте и обсушите фасоль консервированная, помидоры и болгарский перец. При необходимости отварите или обжарьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Салат с фасолью и овощами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с фасолью и овощами' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Нарежьте продукты одинаковыми кусочками и переложите в салатник.' FROM dbo.Recipes WHERE Name=N'Салат с фасолью и овощами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с фасолью и овощами' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Добавьте масло, соль и перец. Аккуратно перемешайте.' FROM dbo.Recipes WHERE Name=N'Салат с фасолью и овощами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Салат с фасолью и овощами' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Подавайте сразу после приготовления; заправку добавляйте непосредственно перед подачей.' FROM dbo.Recipes WHERE Name=N'Салат с фасолью и овощами';

 -- Рецепт 063: Шарлотка с яблоками
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Шарлотка с яблоками')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Шарлотка с яблоками',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Десерты'),55,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Шарлотка с яблоками' AND i.Name=N'Яблоки')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Шарлотка с яблоками' AND i.Name=N'Яблоки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Шарлотка с яблоками' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Шарлотка с яблоками' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Шарлотка с яблоками' AND i.Name=N'Мука пшеничная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Шарлотка с яблоками' AND i.Name=N'Мука пшеничная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Шарлотка с яблоками' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Шарлотка с яблоками' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Шарлотка с яблоками' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Шарлотка с яблоками' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Шарлотка с яблоками' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Шарлотка с яблоками' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Шарлотка с яблоками' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: яблоки, яйца и мука пшеничная. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Шарлотка с яблоками';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Шарлотка с яблоками' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Шарлотка с яблоками';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Шарлотка с яблоками' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 55 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Шарлотка с яблоками';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Шарлотка с яблоками' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Шарлотка с яблоками';

 -- Рецепт 064: Манник на кефире
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Манник на кефире')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Манник на кефире',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Десерты'),50,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Манник на кефире' AND i.Name=N'Манная крупа')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Манник на кефире' AND i.Name=N'Манная крупа';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Манник на кефире' AND i.Name=N'Кефир')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Манник на кефире' AND i.Name=N'Кефир';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Манник на кефире' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Манник на кефире' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Манник на кефире' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Манник на кефире' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Манник на кефире' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Манник на кефире' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Манник на кефире' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Манник на кефире' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Манник на кефире' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: манная крупа, кефир и яйца. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Манник на кефире';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Манник на кефире' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Манник на кефире';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Манник на кефире' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 50 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Манник на кефире';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Манник на кефире' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Манник на кефире';

 -- Рецепт 065: Творожный десерт с ягодами
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Творожный десерт с ягодами')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Творожный десерт с ягодами',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Десерты'),15,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Творожный десерт с ягодами' AND i.Name=N'Творог')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Творожный десерт с ягодами' AND i.Name=N'Творог';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Творожный десерт с ягодами' AND i.Name=N'Ягоды замороженные')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Творожный десерт с ягодами' AND i.Name=N'Ягоды замороженные';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Творожный десерт с ягодами' AND i.Name=N'Сметана')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Творожный десерт с ягодами' AND i.Name=N'Сметана';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Творожный десерт с ягодами' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Творожный десерт с ягодами' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Творожный десерт с ягодами' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Творожный десерт с ягодами' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Творожный десерт с ягодами' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Творожный десерт с ягодами' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Творожный десерт с ягодами' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: творог, ягоды замороженные и сметана. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Творожный десерт с ягодами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Творожный десерт с ягодами' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Творожный десерт с ягодами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Творожный десерт с ягодами' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 15 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Творожный десерт с ягодами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Творожный десерт с ягодами' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Творожный десерт с ягодами';

 -- Рецепт 066: Желе ягодное
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Желе ягодное')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Желе ягодное',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Десерты'),20,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Желе ягодное' AND i.Name=N'Желатин')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,1,N'ч.л.',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Желе ягодное' AND i.Name=N'Желатин';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Желе ягодное' AND i.Name=N'Ягоды замороженные')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Желе ягодное' AND i.Name=N'Ягоды замороженные';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Желе ягодное' AND i.Name=N'Сахар')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Желе ягодное' AND i.Name=N'Сахар';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Желе ягодное' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Желе ягодное' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Желе ягодное' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Желе ягодное' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Желе ягодное' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Желе ягодное' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Желе ягодное' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: желатин, ягоды замороженные и сахар. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Желе ягодное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Желе ягодное' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Желе ягодное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Желе ягодное' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 20 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Желе ягодное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Желе ягодное' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Желе ягодное';

 -- Рецепт 067: Банановый десерт с йогуртом
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Банановый десерт с йогуртом')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Банановый десерт с йогуртом',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Десерты'),5,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Банановый десерт с йогуртом' AND i.Name=N'Бананы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Банановый десерт с йогуртом' AND i.Name=N'Бананы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Банановый десерт с йогуртом' AND i.Name=N'Йогурт натуральный')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Банановый десерт с йогуртом' AND i.Name=N'Йогурт натуральный';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Банановый десерт с йогуртом' AND i.Name=N'Мёд')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Банановый десерт с йогуртом' AND i.Name=N'Мёд';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Банановый десерт с йогуртом' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Банановый десерт с йогуртом' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Банановый десерт с йогуртом' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Банановый десерт с йогуртом' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Банановый десерт с йогуртом' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Банановый десерт с йогуртом' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Банановый десерт с йогуртом' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: бананы, йогурт натуральный и мёд. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Банановый десерт с йогуртом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Банановый десерт с йогуртом' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Банановый десерт с йогуртом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Банановый десерт с йогуртом' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 5 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Банановый десерт с йогуртом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Банановый десерт с йогуртом' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Банановый десерт с йогуртом';

 -- Рецепт 068: Яблочный крамбл
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Яблочный крамбл')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Яблочный крамбл',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Десерты'),40,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яблочный крамбл' AND i.Name=N'Яблоки')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яблочный крамбл' AND i.Name=N'Яблоки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яблочный крамбл' AND i.Name=N'Мука пшеничная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яблочный крамбл' AND i.Name=N'Мука пшеничная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яблочный крамбл' AND i.Name=N'Сливочное масло')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яблочный крамбл' AND i.Name=N'Сливочное масло';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яблочный крамбл' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яблочный крамбл' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яблочный крамбл' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яблочный крамбл' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яблочный крамбл' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яблочный крамбл' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Яблочный крамбл' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: яблоки, мука пшеничная и сливочное масло. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Яблочный крамбл';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Яблочный крамбл' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Яблочный крамбл';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Яблочный крамбл' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 40 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Яблочный крамбл';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Яблочный крамбл' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Яблочный крамбл';

 -- Рецепт 069: Запеканка творожная с изюмом
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Запеканка творожная с изюмом')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Запеканка творожная с изюмом',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Десерты'),55,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запеканка творожная с изюмом' AND i.Name=N'Творог')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запеканка творожная с изюмом' AND i.Name=N'Творог';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запеканка творожная с изюмом' AND i.Name=N'Изюм')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запеканка творожная с изюмом' AND i.Name=N'Изюм';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запеканка творожная с изюмом' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запеканка творожная с изюмом' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запеканка творожная с изюмом' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запеканка творожная с изюмом' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запеканка творожная с изюмом' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запеканка творожная с изюмом' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запеканка творожная с изюмом' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запеканка творожная с изюмом' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Запеканка творожная с изюмом' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: творог, изюм и яйца. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Запеканка творожная с изюмом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Запеканка творожная с изюмом' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Запеканка творожная с изюмом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Запеканка творожная с изюмом' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 55 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Запеканка творожная с изюмом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Запеканка творожная с изюмом' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Запеканка творожная с изюмом';

 -- Рецепт 070: Печёные груши с мёдом
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Печёные груши с мёдом')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Печёные груши с мёдом',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Десерты'),25,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Печёные груши с мёдом' AND i.Name=N'Груши')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Печёные груши с мёдом' AND i.Name=N'Груши';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Печёные груши с мёдом' AND i.Name=N'Мёд')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Печёные груши с мёдом' AND i.Name=N'Мёд';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Печёные груши с мёдом' AND i.Name=N'Корица молотая')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Печёные груши с мёдом' AND i.Name=N'Корица молотая';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Печёные груши с мёдом' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Печёные груши с мёдом' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Печёные груши с мёдом' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Печёные груши с мёдом' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Печёные груши с мёдом' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Печёные груши с мёдом' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Печёные груши с мёдом' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: груши, мёд и корица молотая. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Печёные груши с мёдом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Печёные груши с мёдом' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Печёные груши с мёдом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Печёные груши с мёдом' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 25 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Печёные груши с мёдом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Печёные груши с мёдом' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Печёные груши с мёдом';

 -- Рецепт 071: Молочный рисовый пудинг
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Молочный рисовый пудинг')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Молочный рисовый пудинг',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Десерты'),45,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Молочный рисовый пудинг' AND i.Name=N'Рис')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Молочный рисовый пудинг' AND i.Name=N'Рис';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Молочный рисовый пудинг' AND i.Name=N'Молоко')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Молочный рисовый пудинг' AND i.Name=N'Молоко';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Молочный рисовый пудинг' AND i.Name=N'Ванильный сахар')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Молочный рисовый пудинг' AND i.Name=N'Ванильный сахар';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Молочный рисовый пудинг' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Молочный рисовый пудинг' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Молочный рисовый пудинг' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Молочный рисовый пудинг' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Молочный рисовый пудинг' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Молочный рисовый пудинг' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Молочный рисовый пудинг' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: рис, молоко и ванильный сахар. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Молочный рисовый пудинг';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Молочный рисовый пудинг' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Молочный рисовый пудинг';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Молочный рисовый пудинг' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 45 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Молочный рисовый пудинг';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Молочный рисовый пудинг' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Молочный рисовый пудинг';

 -- Рецепт 072: Домашний ягодный мусс
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Домашний ягодный мусс')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Домашний ягодный мусс',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Десерты'),25,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Домашний ягодный мусс' AND i.Name=N'Ягоды замороженные')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Домашний ягодный мусс' AND i.Name=N'Ягоды замороженные';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Домашний ягодный мусс' AND i.Name=N'Желатин')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,1,N'ч.л.',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Домашний ягодный мусс' AND i.Name=N'Желатин';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Домашний ягодный мусс' AND i.Name=N'Сахар')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Домашний ягодный мусс' AND i.Name=N'Сахар';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Домашний ягодный мусс' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Домашний ягодный мусс' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Домашний ягодный мусс' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Домашний ягодный мусс' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Домашний ягодный мусс' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Домашний ягодный мусс' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Домашний ягодный мусс' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: ягоды замороженные, желатин и сахар. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Домашний ягодный мусс';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Домашний ягодный мусс' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Домашний ягодный мусс';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Домашний ягодный мусс' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 25 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Домашний ягодный мусс';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Домашний ягодный мусс' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Домашний ягодный мусс';

 -- Рецепт 073: Пирог с капустой
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Пирог с капустой')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Пирог с капустой',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Выпечка'),70,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с капустой' AND i.Name=N'Капуста белокочанная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с капустой' AND i.Name=N'Капуста белокочанная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с капустой' AND i.Name=N'Мука пшеничная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с капустой' AND i.Name=N'Мука пшеничная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с капустой' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с капустой' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с капустой' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с капустой' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с капустой' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с капустой' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с капустой' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с капустой' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пирог с капустой' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: капуста белокочанная, мука пшеничная и яйца. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Пирог с капустой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пирог с капустой' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Пирог с капустой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пирог с капустой' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 70 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Пирог с капустой';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пирог с капустой' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Пирог с капустой';

 -- Рецепт 074: Пирог с картофелем
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Пирог с картофелем')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Пирог с картофелем',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Выпечка'),65,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с картофелем' AND i.Name=N'Картофель')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с картофелем' AND i.Name=N'Картофель';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с картофелем' AND i.Name=N'Мука пшеничная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с картофелем' AND i.Name=N'Мука пшеничная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с картофелем' AND i.Name=N'Лук репчатый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с картофелем' AND i.Name=N'Лук репчатый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с картофелем' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с картофелем' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с картофелем' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с картофелем' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с картофелем' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с картофелем' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пирог с картофелем' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: картофель, мука пшеничная и лук репчатый. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Пирог с картофелем';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пирог с картофелем' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Пирог с картофелем';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пирог с картофелем' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 65 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Пирог с картофелем';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пирог с картофелем' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Пирог с картофелем';

 -- Рецепт 075: Яблочные маффины
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Яблочные маффины')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Яблочные маффины',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Выпечка'),35,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яблочные маффины' AND i.Name=N'Яблоки')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яблочные маффины' AND i.Name=N'Яблоки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яблочные маффины' AND i.Name=N'Мука пшеничная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яблочные маффины' AND i.Name=N'Мука пшеничная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яблочные маффины' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яблочные маффины' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яблочные маффины' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яблочные маффины' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яблочные маффины' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яблочные маффины' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яблочные маффины' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яблочные маффины' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Яблочные маффины' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: яблоки, мука пшеничная и яйца. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Яблочные маффины';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Яблочные маффины' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Яблочные маффины';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Яблочные маффины' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 35 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Яблочные маффины';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Яблочные маффины' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Яблочные маффины';

 -- Рецепт 076: Сырные лепёшки
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Сырные лепёшки')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Сырные лепёшки',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Выпечка'),25,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Сырные лепёшки' AND i.Name=N'Сыр твёрдый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Сырные лепёшки' AND i.Name=N'Сыр твёрдый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Сырные лепёшки' AND i.Name=N'Мука пшеничная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Сырные лепёшки' AND i.Name=N'Мука пшеничная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Сырные лепёшки' AND i.Name=N'Кефир')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Сырные лепёшки' AND i.Name=N'Кефир';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Сырные лепёшки' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Сырные лепёшки' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Сырные лепёшки' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Сырные лепёшки' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Сырные лепёшки' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Сырные лепёшки' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Сырные лепёшки' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: сыр твёрдый, мука пшеничная и кефир. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Сырные лепёшки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Сырные лепёшки' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Сырные лепёшки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Сырные лепёшки' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 25 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Сырные лепёшки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Сырные лепёшки' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Сырные лепёшки';

 -- Рецепт 077: Пицца домашняя с курицей
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Пицца домашняя с курицей')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Пицца домашняя с курицей',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Выпечка'),45,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пицца домашняя с курицей' AND i.Name=N'Мука пшеничная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пицца домашняя с курицей' AND i.Name=N'Мука пшеничная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пицца домашняя с курицей' AND i.Name=N'Куриное филе')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пицца домашняя с курицей' AND i.Name=N'Куриное филе';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пицца домашняя с курицей' AND i.Name=N'Сыр твёрдый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пицца домашняя с курицей' AND i.Name=N'Сыр твёрдый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пицца домашняя с курицей' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пицца домашняя с курицей' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пицца домашняя с курицей' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пицца домашняя с курицей' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пицца домашняя с курицей' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пицца домашняя с курицей' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пицца домашняя с курицей' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: мука пшеничная, куриное филе и сыр твёрдый. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Пицца домашняя с курицей';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пицца домашняя с курицей' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Пицца домашняя с курицей';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пицца домашняя с курицей' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 45 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Пицца домашняя с курицей';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пицца домашняя с курицей' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Пицца домашняя с курицей';

 -- Рецепт 078: Булочки с корицей
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Булочки с корицей')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Булочки с корицей',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Выпечка'),100,4,N'Сложная',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Булочки с корицей' AND i.Name=N'Мука пшеничная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Булочки с корицей' AND i.Name=N'Мука пшеничная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Булочки с корицей' AND i.Name=N'Корица молотая')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Булочки с корицей' AND i.Name=N'Корица молотая';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Булочки с корицей' AND i.Name=N'Молоко')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Булочки с корицей' AND i.Name=N'Молоко';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Булочки с корицей' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Булочки с корицей' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Булочки с корицей' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Булочки с корицей' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Булочки с корицей' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Булочки с корицей' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Булочки с корицей' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: мука пшеничная, корица молотая и молоко. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Булочки с корицей';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Булочки с корицей' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Булочки с корицей';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Булочки с корицей' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 100 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Булочки с корицей';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Булочки с корицей' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Булочки с корицей';

 -- Рецепт 079: Печенье овсяное
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Печенье овсяное')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Печенье овсяное',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Выпечка'),30,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Печенье овсяное' AND i.Name=N'Овсяные хлопья')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Печенье овсяное' AND i.Name=N'Овсяные хлопья';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Печенье овсяное' AND i.Name=N'Сливочное масло')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Печенье овсяное' AND i.Name=N'Сливочное масло';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Печенье овсяное' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Печенье овсяное' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Печенье овсяное' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Печенье овсяное' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Печенье овсяное' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Печенье овсяное' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Печенье овсяное' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Печенье овсяное' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Печенье овсяное' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: овсяные хлопья, сливочное масло и яйца. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Печенье овсяное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Печенье овсяное' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Печенье овсяное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Печенье овсяное' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 30 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Печенье овсяное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Печенье овсяное' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Печенье овсяное';

 -- Рецепт 080: Лаваш с сыром и зеленью
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Лаваш с сыром и зеленью')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Лаваш с сыром и зеленью',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Выпечка'),15,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лаваш с сыром и зеленью' AND i.Name=N'Лаваш')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лаваш с сыром и зеленью' AND i.Name=N'Лаваш';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лаваш с сыром и зеленью' AND i.Name=N'Сыр твёрдый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лаваш с сыром и зеленью' AND i.Name=N'Сыр твёрдый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лаваш с сыром и зеленью' AND i.Name=N'Зелень')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лаваш с сыром и зеленью' AND i.Name=N'Зелень';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лаваш с сыром и зеленью' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лаваш с сыром и зеленью' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лаваш с сыром и зеленью' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лаваш с сыром и зеленью' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лаваш с сыром и зеленью' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лаваш с сыром и зеленью' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Лаваш с сыром и зеленью' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: лаваш, сыр твёрдый и зелень. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Лаваш с сыром и зеленью';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Лаваш с сыром и зеленью' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Лаваш с сыром и зеленью';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Лаваш с сыром и зеленью' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 15 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Лаваш с сыром и зеленью';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Лаваш с сыром и зеленью' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Лаваш с сыром и зеленью';

 -- Рецепт 081: Кексы ванильные
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Кексы ванильные')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Кексы ванильные',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Выпечка'),35,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кексы ванильные' AND i.Name=N'Мука пшеничная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кексы ванильные' AND i.Name=N'Мука пшеничная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кексы ванильные' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кексы ванильные' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кексы ванильные' AND i.Name=N'Молоко')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кексы ванильные' AND i.Name=N'Молоко';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кексы ванильные' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кексы ванильные' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кексы ванильные' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кексы ванильные' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кексы ванильные' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кексы ванильные' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Кексы ванильные' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: мука пшеничная, яйца и молоко. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Кексы ванильные';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Кексы ванильные' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Кексы ванильные';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Кексы ванильные' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 35 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Кексы ванильные';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Кексы ванильные' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Кексы ванильные';

 -- Рецепт 082: Пирог с ягодами
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Пирог с ягодами')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Пирог с ягодами',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Выпечка'),55,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с ягодами' AND i.Name=N'Ягоды замороженные')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с ягодами' AND i.Name=N'Ягоды замороженные';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с ягодами' AND i.Name=N'Мука пшеничная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с ягодами' AND i.Name=N'Мука пшеничная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с ягодами' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с ягодами' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с ягодами' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с ягодами' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с ягодами' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с ягодами' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Пирог с ягодами' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Пирог с ягодами' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пирог с ягодами' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте продукты: ягоды замороженные, мука пшеничная и яйца. Отмерьте ингредиенты.' FROM dbo.Recipes WHERE Name=N'Пирог с ягодами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пирог с ягодами' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте или соедините подготовленные ингредиенты согласно рецепту. При необходимости добавьте соль или сахар по вкусу.' FROM dbo.Recipes WHERE Name=N'Пирог с ягодами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пирог с ягодами' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте блюдо до готовности около 55 минут, контролируя температуру и не допуская подгорания.' FROM dbo.Recipes WHERE Name=N'Пирог с ягодами';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Пирог с ягодами' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Остудите при необходимости, разделите на 4 порции и подавайте.' FROM dbo.Recipes WHERE Name=N'Пирог с ягодами';

 -- Рецепт 083: Компот из сухофруктов
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Компот из сухофруктов')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Компот из сухофруктов',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Напитки'),35,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Компот из сухофруктов' AND i.Name=N'Сухофрукты')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Компот из сухофруктов' AND i.Name=N'Сухофрукты';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Компот из сухофруктов' AND i.Name=N'Сахар')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Компот из сухофруктов' AND i.Name=N'Сахар';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Компот из сухофруктов' AND i.Name=N'Вода')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Компот из сухофруктов' AND i.Name=N'Вода';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Компот из сухофруктов' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Компот из сухофруктов' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Компот из сухофруктов' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Компот из сухофруктов' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Компот из сухофруктов' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Компот из сухофруктов' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Компот из сухофруктов' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте сухофрукты, сахар и вода; фрукты или ягоды промойте.' FROM dbo.Recipes WHERE Name=N'Компот из сухофруктов';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Компот из сухофруктов' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Соедините ингредиенты с указанной жидкостью. Для горячего напитка нагрейте, для холодного используйте охлаждённую основу.' FROM dbo.Recipes WHERE Name=N'Компот из сухофруктов';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Компот из сухофруктов' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Дайте напитку настояться или пробейте блендером в зависимости от состава. При необходимости процедите.' FROM dbo.Recipes WHERE Name=N'Компот из сухофруктов';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Компот из сухофруктов' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Охладите до желаемой температуры и подавайте.' FROM dbo.Recipes WHERE Name=N'Компот из сухофруктов';

 -- Рецепт 084: Морс клюквенный
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Морс клюквенный')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Морс клюквенный',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Напитки'),20,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Морс клюквенный' AND i.Name=N'Клюква')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Морс клюквенный' AND i.Name=N'Клюква';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Морс клюквенный' AND i.Name=N'Сахар')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Морс клюквенный' AND i.Name=N'Сахар';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Морс клюквенный' AND i.Name=N'Вода')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Морс клюквенный' AND i.Name=N'Вода';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Морс клюквенный' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Морс клюквенный' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Морс клюквенный' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Морс клюквенный' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Морс клюквенный' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Морс клюквенный' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Морс клюквенный' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте клюква, сахар и вода; фрукты или ягоды промойте.' FROM dbo.Recipes WHERE Name=N'Морс клюквенный';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Морс клюквенный' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Соедините ингредиенты с указанной жидкостью. Для горячего напитка нагрейте, для холодного используйте охлаждённую основу.' FROM dbo.Recipes WHERE Name=N'Морс клюквенный';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Морс клюквенный' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Дайте напитку настояться или пробейте блендером в зависимости от состава. При необходимости процедите.' FROM dbo.Recipes WHERE Name=N'Морс клюквенный';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Морс клюквенный' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Охладите до желаемой температуры и подавайте.' FROM dbo.Recipes WHERE Name=N'Морс клюквенный';

 -- Рецепт 085: Лимонад домашний
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Лимонад домашний')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Лимонад домашний',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Напитки'),10,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лимонад домашний' AND i.Name=N'Лимон')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лимонад домашний' AND i.Name=N'Лимон';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лимонад домашний' AND i.Name=N'Сахар')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лимонад домашний' AND i.Name=N'Сахар';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лимонад домашний' AND i.Name=N'Вода')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лимонад домашний' AND i.Name=N'Вода';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лимонад домашний' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лимонад домашний' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лимонад домашний' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лимонад домашний' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лимонад домашний' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лимонад домашний' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Лимонад домашний' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте лимон, сахар и вода; фрукты или ягоды промойте.' FROM dbo.Recipes WHERE Name=N'Лимонад домашний';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Лимонад домашний' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Соедините ингредиенты с указанной жидкостью. Для горячего напитка нагрейте, для холодного используйте охлаждённую основу.' FROM dbo.Recipes WHERE Name=N'Лимонад домашний';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Лимонад домашний' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Дайте напитку настояться или пробейте блендером в зависимости от состава. При необходимости процедите.' FROM dbo.Recipes WHERE Name=N'Лимонад домашний';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Лимонад домашний' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Охладите до желаемой температуры и подавайте.' FROM dbo.Recipes WHERE Name=N'Лимонад домашний';

 -- Рецепт 086: Какао на молоке
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Какао на молоке')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Какао на молоке',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Напитки'),8,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Какао на молоке' AND i.Name=N'Какао-порошок')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,1,N'ч.л.',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Какао на молоке' AND i.Name=N'Какао-порошок';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Какао на молоке' AND i.Name=N'Молоко')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Какао на молоке' AND i.Name=N'Молоко';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Какао на молоке' AND i.Name=N'Сахар')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Какао на молоке' AND i.Name=N'Сахар';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Какао на молоке' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Какао на молоке' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Какао на молоке' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Какао на молоке' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Какао на молоке' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Какао на молоке' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Какао на молоке' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте какао-порошок, молоко и сахар; фрукты или ягоды промойте.' FROM dbo.Recipes WHERE Name=N'Какао на молоке';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Какао на молоке' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Соедините ингредиенты с указанной жидкостью. Для горячего напитка нагрейте, для холодного используйте охлаждённую основу.' FROM dbo.Recipes WHERE Name=N'Какао на молоке';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Какао на молоке' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Дайте напитку настояться или пробейте блендером в зависимости от состава. При необходимости процедите.' FROM dbo.Recipes WHERE Name=N'Какао на молоке';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Какао на молоке' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Охладите до желаемой температуры и подавайте.' FROM dbo.Recipes WHERE Name=N'Какао на молоке';

 -- Рецепт 087: Ягодный смузи
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Ягодный смузи')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Ягодный смузи',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Напитки'),5,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Ягодный смузи' AND i.Name=N'Ягоды замороженные')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Ягодный смузи' AND i.Name=N'Ягоды замороженные';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Ягодный смузи' AND i.Name=N'Бананы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Ягодный смузи' AND i.Name=N'Бананы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Ягодный смузи' AND i.Name=N'Йогурт натуральный')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Ягодный смузи' AND i.Name=N'Йогурт натуральный';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Ягодный смузи' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Ягодный смузи' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Ягодный смузи' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Ягодный смузи' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Ягодный смузи' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Ягодный смузи' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Ягодный смузи' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте ягоды замороженные, бананы и йогурт натуральный; фрукты или ягоды промойте.' FROM dbo.Recipes WHERE Name=N'Ягодный смузи';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Ягодный смузи' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Соедините ингредиенты с указанной жидкостью. Для горячего напитка нагрейте, для холодного используйте охлаждённую основу.' FROM dbo.Recipes WHERE Name=N'Ягодный смузи';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Ягодный смузи' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Дайте напитку настояться или пробейте блендером в зависимости от состава. При необходимости процедите.' FROM dbo.Recipes WHERE Name=N'Ягодный смузи';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Ягодный смузи' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Охладите до желаемой температуры и подавайте.' FROM dbo.Recipes WHERE Name=N'Ягодный смузи';

 -- Рецепт 088: Молочный коктейль с бананом
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Молочный коктейль с бананом')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Молочный коктейль с бананом',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Напитки'),5,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Молочный коктейль с бананом' AND i.Name=N'Молоко')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Молочный коктейль с бананом' AND i.Name=N'Молоко';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Молочный коктейль с бананом' AND i.Name=N'Бананы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Молочный коктейль с бананом' AND i.Name=N'Бананы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Молочный коктейль с бананом' AND i.Name=N'Мороженое')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Молочный коктейль с бананом' AND i.Name=N'Мороженое';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Молочный коктейль с бананом' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Молочный коктейль с бананом' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Молочный коктейль с бананом' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Молочный коктейль с бананом' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Молочный коктейль с бананом' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Молочный коктейль с бананом' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Молочный коктейль с бананом' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте молоко, бананы и мороженое; фрукты или ягоды промойте.' FROM dbo.Recipes WHERE Name=N'Молочный коктейль с бананом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Молочный коктейль с бананом' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Соедините ингредиенты с указанной жидкостью. Для горячего напитка нагрейте, для холодного используйте охлаждённую основу.' FROM dbo.Recipes WHERE Name=N'Молочный коктейль с бананом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Молочный коктейль с бананом' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Дайте напитку настояться или пробейте блендером в зависимости от состава. При необходимости процедите.' FROM dbo.Recipes WHERE Name=N'Молочный коктейль с бананом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Молочный коктейль с бананом' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Охладите до желаемой температуры и подавайте.' FROM dbo.Recipes WHERE Name=N'Молочный коктейль с бананом';

 -- Рецепт 089: Чай с имбирём и лимоном
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Чай с имбирём и лимоном')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Чай с имбирём и лимоном',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Напитки'),8,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Чай с имбирём и лимоном' AND i.Name=N'Имбирь')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Чай с имбирём и лимоном' AND i.Name=N'Имбирь';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Чай с имбирём и лимоном' AND i.Name=N'Лимон')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Чай с имбирём и лимоном' AND i.Name=N'Лимон';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Чай с имбирём и лимоном' AND i.Name=N'Мёд')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Чай с имбирём и лимоном' AND i.Name=N'Мёд';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Чай с имбирём и лимоном' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Чай с имбирём и лимоном' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Чай с имбирём и лимоном' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Чай с имбирём и лимоном' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Чай с имбирём и лимоном' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Чай с имбирём и лимоном' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Чай с имбирём и лимоном' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте имбирь, лимон и мёд; фрукты или ягоды промойте.' FROM dbo.Recipes WHERE Name=N'Чай с имбирём и лимоном';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Чай с имбирём и лимоном' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Соедините ингредиенты с указанной жидкостью. Для горячего напитка нагрейте, для холодного используйте охлаждённую основу.' FROM dbo.Recipes WHERE Name=N'Чай с имбирём и лимоном';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Чай с имбирём и лимоном' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Дайте напитку настояться или пробейте блендером в зависимости от состава. При необходимости процедите.' FROM dbo.Recipes WHERE Name=N'Чай с имбирём и лимоном';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Чай с имбирём и лимоном' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Охладите до желаемой температуры и подавайте.' FROM dbo.Recipes WHERE Name=N'Чай с имбирём и лимоном';

 -- Рецепт 090: Кисель ягодный
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Кисель ягодный')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Кисель ягодный',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Напитки'),20,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кисель ягодный' AND i.Name=N'Ягоды замороженные')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кисель ягодный' AND i.Name=N'Ягоды замороженные';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кисель ягодный' AND i.Name=N'Крахмал')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кисель ягодный' AND i.Name=N'Крахмал';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кисель ягодный' AND i.Name=N'Сахар')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кисель ягодный' AND i.Name=N'Сахар';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кисель ягодный' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кисель ягодный' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кисель ягодный' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кисель ягодный' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Кисель ягодный' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Кисель ягодный' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Кисель ягодный' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте ягоды замороженные, крахмал и сахар; фрукты или ягоды промойте.' FROM dbo.Recipes WHERE Name=N'Кисель ягодный';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Кисель ягодный' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Соедините ингредиенты с указанной жидкостью. Для горячего напитка нагрейте, для холодного используйте охлаждённую основу.' FROM dbo.Recipes WHERE Name=N'Кисель ягодный';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Кисель ягодный' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Дайте напитку настояться или пробейте блендером в зависимости от состава. При необходимости процедите.' FROM dbo.Recipes WHERE Name=N'Кисель ягодный';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Кисель ягодный' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Охладите до желаемой температуры и подавайте.' FROM dbo.Recipes WHERE Name=N'Кисель ягодный';

 -- Рецепт 091: Яйца фаршированные сыром
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Яйца фаршированные сыром')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Яйца фаршированные сыром',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Закуски'),20,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яйца фаршированные сыром' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яйца фаршированные сыром' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яйца фаршированные сыром' AND i.Name=N'Сыр твёрдый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яйца фаршированные сыром' AND i.Name=N'Сыр твёрдый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яйца фаршированные сыром' AND i.Name=N'Майонез')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яйца фаршированные сыром' AND i.Name=N'Майонез';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яйца фаршированные сыром' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яйца фаршированные сыром' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яйца фаршированные сыром' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яйца фаршированные сыром' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Яйца фаршированные сыром' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Яйца фаршированные сыром' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Яйца фаршированные сыром' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте яйца, сыр твёрдый и майонез. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Яйца фаршированные сыром';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Яйца фаршированные сыром' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Яйца фаршированные сыром';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Яйца фаршированные сыром' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 20 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Яйца фаршированные сыром';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Яйца фаршированные сыром' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Яйца фаршированные сыром';

 -- Рецепт 092: Рулетики из кабачков
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Рулетики из кабачков')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Рулетики из кабачков',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Закуски'),25,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рулетики из кабачков' AND i.Name=N'Кабачки')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рулетики из кабачков' AND i.Name=N'Кабачки';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рулетики из кабачков' AND i.Name=N'Творожный сыр')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рулетики из кабачков' AND i.Name=N'Творожный сыр';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рулетики из кабачков' AND i.Name=N'Чеснок')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рулетики из кабачков' AND i.Name=N'Чеснок';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рулетики из кабачков' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рулетики из кабачков' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рулетики из кабачков' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рулетики из кабачков' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Рулетики из кабачков' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Рулетики из кабачков' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рулетики из кабачков' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте кабачки, творожный сыр и чеснок. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Рулетики из кабачков';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рулетики из кабачков' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Рулетики из кабачков';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рулетики из кабачков' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 25 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Рулетики из кабачков';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Рулетики из кабачков' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Рулетики из кабачков';

 -- Рецепт 093: Бутерброды с сыром и помидором
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Бутерброды с сыром и помидором')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Бутерброды с сыром и помидором',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Закуски'),10,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Бутерброды с сыром и помидором' AND i.Name=N'Хлеб')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Бутерброды с сыром и помидором' AND i.Name=N'Хлеб';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Бутерброды с сыром и помидором' AND i.Name=N'Сыр твёрдый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Бутерброды с сыром и помидором' AND i.Name=N'Сыр твёрдый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Бутерброды с сыром и помидором' AND i.Name=N'Помидоры')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Бутерброды с сыром и помидором' AND i.Name=N'Помидоры';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Бутерброды с сыром и помидором' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Бутерброды с сыром и помидором' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Бутерброды с сыром и помидором' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Бутерброды с сыром и помидором' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Бутерброды с сыром и помидором' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Бутерброды с сыром и помидором' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Бутерброды с сыром и помидором' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте хлеб, сыр твёрдый и помидоры. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Бутерброды с сыром и помидором';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Бутерброды с сыром и помидором' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Бутерброды с сыром и помидором';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Бутерброды с сыром и помидором' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 10 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Бутерброды с сыром и помидором';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Бутерброды с сыром и помидором' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Бутерброды с сыром и помидором';

 -- Рецепт 094: Паштет из куриной печени
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Паштет из куриной печени')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Паштет из куриной печени',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Закуски'),35,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Паштет из куриной печени' AND i.Name=N'Куриная печень')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Паштет из куриной печени' AND i.Name=N'Куриная печень';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Паштет из куриной печени' AND i.Name=N'Лук репчатый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Паштет из куриной печени' AND i.Name=N'Лук репчатый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Паштет из куриной печени' AND i.Name=N'Сливочное масло')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Паштет из куриной печени' AND i.Name=N'Сливочное масло';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Паштет из куриной печени' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Паштет из куриной печени' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Паштет из куриной печени' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Паштет из куриной печени' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Паштет из куриной печени' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Паштет из куриной печени' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Паштет из куриной печени' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте куриная печень, лук репчатый и сливочное масло. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Паштет из куриной печени';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Паштет из куриной печени' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Паштет из куриной печени';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Паштет из куриной печени' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 35 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Паштет из куриной печени';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Паштет из куриной печени' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Паштет из куриной печени';

 -- Рецепт 095: Хумус домашний
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Хумус домашний')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Хумус домашний',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Закуски'),15,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Хумус домашний' AND i.Name=N'Нут')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Хумус домашний' AND i.Name=N'Нут';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Хумус домашний' AND i.Name=N'Тахини')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Хумус домашний' AND i.Name=N'Тахини';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Хумус домашний' AND i.Name=N'Лимон')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Хумус домашний' AND i.Name=N'Лимон';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Хумус домашний' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Хумус домашний' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Хумус домашний' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Хумус домашний' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Хумус домашний' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Хумус домашний' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Хумус домашний' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте нут, тахини и лимон. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Хумус домашний';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Хумус домашний' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Хумус домашний';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Хумус домашний' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 15 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Хумус домашний';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Хумус домашний' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Хумус домашний';

 -- Рецепт 096: Гренки чесночные
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Гренки чесночные')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Гренки чесночные',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Закуски'),12,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гренки чесночные' AND i.Name=N'Хлеб')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гренки чесночные' AND i.Name=N'Хлеб';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гренки чесночные' AND i.Name=N'Чеснок')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гренки чесночные' AND i.Name=N'Чеснок';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гренки чесночные' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гренки чесночные' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гренки чесночные' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гренки чесночные' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гренки чесночные' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гренки чесночные' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Гренки чесночные' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Гренки чесночные' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гренки чесночные' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте хлеб, чеснок и масло растительное. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Гренки чесночные';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гренки чесночные' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Гренки чесночные';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гренки чесночные' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 12 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Гренки чесночные';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Гренки чесночные' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Гренки чесночные';

 -- Рецепт 097: Запечённые шампиньоны с сыром
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Запечённые шампиньоны с сыром')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Запечённые шампиньоны с сыром',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Закуски'),25,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые шампиньоны с сыром' AND i.Name=N'Шампиньоны')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые шампиньоны с сыром' AND i.Name=N'Шампиньоны';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые шампиньоны с сыром' AND i.Name=N'Сыр твёрдый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые шампиньоны с сыром' AND i.Name=N'Сыр твёрдый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые шампиньоны с сыром' AND i.Name=N'Сметана')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые шампиньоны с сыром' AND i.Name=N'Сметана';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые шампиньоны с сыром' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые шампиньоны с сыром' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые шампиньоны с сыром' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые шампиньоны с сыром' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Запечённые шампиньоны с сыром' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Запечённые шампиньоны с сыром' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Запечённые шампиньоны с сыром' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте шампиньоны, сыр твёрдый и сметана. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Запечённые шампиньоны с сыром';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Запечённые шампиньоны с сыром' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Запечённые шампиньоны с сыром';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Запечённые шампиньоны с сыром' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 25 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Запечённые шампиньоны с сыром';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Запечённые шампиньоны с сыром' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Запечённые шампиньоны с сыром';

 -- Рецепт 098: Овощные палочки с соусом
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Овощные палочки с соусом')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Овощные палочки с соусом',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Закуски'),10,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощные палочки с соусом' AND i.Name=N'Морковь')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощные палочки с соусом' AND i.Name=N'Морковь';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощные палочки с соусом' AND i.Name=N'Огурцы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощные палочки с соусом' AND i.Name=N'Огурцы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощные палочки с соусом' AND i.Name=N'Йогурт натуральный')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'мл',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощные палочки с соусом' AND i.Name=N'Йогурт натуральный';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощные палочки с соусом' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощные палочки с соусом' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощные палочки с соусом' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощные палочки с соусом' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Овощные палочки с соусом' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Овощные палочки с соусом' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Овощные палочки с соусом' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте морковь, огурцы и йогурт натуральный. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Овощные палочки с соусом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Овощные палочки с соусом' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Овощные палочки с соусом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Овощные палочки с соусом' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 10 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Овощные палочки с соусом';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Овощные палочки с соусом' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Овощные палочки с соусом';

 -- Рецепт 099: Лаваш с курицей
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Лаваш с курицей')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Лаваш с курицей',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Закуски'),20,4,N'Лёгкая',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лаваш с курицей' AND i.Name=N'Лаваш')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лаваш с курицей' AND i.Name=N'Лаваш';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лаваш с курицей' AND i.Name=N'Куриное филе')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лаваш с курицей' AND i.Name=N'Куриное филе';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лаваш с курицей' AND i.Name=N'Огурцы')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лаваш с курицей' AND i.Name=N'Огурцы';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лаваш с курицей' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лаваш с курицей' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лаваш с курицей' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лаваш с курицей' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Лаваш с курицей' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Лаваш с курицей' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Лаваш с курицей' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте лаваш, куриное филе и огурцы. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Лаваш с курицей';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Лаваш с курицей' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Лаваш с курицей';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Лаваш с курицей' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 20 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Лаваш с курицей';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Лаваш с курицей' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Лаваш с курицей';

 -- Рецепт 100: Картофельные драники
 IF NOT EXISTS (SELECT 1 FROM dbo.Recipes WHERE Name=N'Картофельные драники')
  INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)
  VALUES(N'Картофельные драники',N'Домашний рецепт. Количество ингредиентов рассчитано ориентировочно на 4 порции. При необходимости скорректируйте подачу и вкус.',(SELECT CategoryID FROM dbo.Categories WHERE Name=N'Закуски'),30,4,N'Средняя',N'Соль и чёрный перец добавляйте по вкусу. Учитывайте индивидуальные ограничения и фактическую готовность продуктов.');
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофельные драники' AND i.Name=N'Картофель')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,200,N'г',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофельные драники' AND i.Name=N'Картофель';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофельные драники' AND i.Name=N'Яйца')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,4,N'шт',N'Овощная/дополнительная часть' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофельные драники' AND i.Name=N'Яйца';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофельные драники' AND i.Name=N'Мука пшеничная')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,100,N'г',N'Дополнение' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофельные драники' AND i.Name=N'Мука пшеничная';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофельные драники' AND i.Name=N'Масло растительное')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,15,N'мл',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофельные драники' AND i.Name=N'Масло растительное';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофельные драники' AND i.Name=N'Соль')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофельные драники' AND i.Name=N'Соль';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeIngredients ri JOIN dbo.Recipes r ON r.Id=ri.RecipeId JOIN dbo.Ingredients i ON i.IngredientID=ri.IngredientId WHERE r.Name=N'Картофельные драники' AND i.Name=N'Перец чёрный молотый')
  INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)
  SELECT r.Id,i.IngredientID,3,N'г',N'По вкусу' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'Картофельные драники' AND i.Name=N'Перец чёрный молотый';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Картофельные драники' AND s.StepNumber=1)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,1,N'Подготовьте картофель, яйца и мука пшеничная. Вымойте, очистите и нарежьте продукты.' FROM dbo.Recipes WHERE Name=N'Картофельные драники';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Картофельные драники' AND s.StepNumber=2)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,2,N'Смешайте ингредиенты или сформируйте заготовки. Подготовьте противень, сковороду или форму по способу приготовления.' FROM dbo.Recipes WHERE Name=N'Картофельные драники';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Картофельные драники' AND s.StepNumber=3)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,3,N'Приготовьте на умеренном огне или в разогретой до 180 °C духовке примерно 30 минут, до полной готовности.' FROM dbo.Recipes WHERE Name=N'Картофельные драники';
 IF NOT EXISTS (SELECT 1 FROM dbo.RecipeSteps s JOIN dbo.Recipes r ON r.Id=s.RecipeId WHERE r.Name=N'Картофельные драники' AND s.StepNumber=4)
  INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText) SELECT Id,4,N'Проверьте готовность, приправьте по вкусу и подавайте тёплым.' FROM dbo.Recipes WHERE Name=N'Картофельные драники';

 COMMIT TRANSACTION;
 SELECT COUNT(*) AS SeededRecipeCount FROM dbo.Recipes WHERE Name IN (N'Омлет с помидорами',N'Омлет с сыром',N'Сырники классические',N'Творожная запеканка',N'Овсяная каша с бананом',N'Рисовая молочная каша',N'Пшённая каша с тыквой',N'Гречневая каша с яйцом',N'Блины на молоке',N'Оладьи на кефире',N'Гренки с сыром',N'Тосты с творожным сыром',N'Яичница с луком',N'Запечённые яблоки с творогом',N'Манная каша',N'Щи из свежей капусты',N'Борщ домашний',N'Куриный суп с вермишелью',N'Гороховый суп',N'Рассольник с перловкой',N'Суп-пюре из тыквы',N'Овощной суп',N'Грибной суп с картофелем',N'Чечевичный суп',N'Суп с фрикадельками',N'Суп с фасолью',N'Уха из белой рыбы',N'Курица запечённая с картофелем',N'Куриные котлеты',N'Тефтели в томатном соусе',N'Говядина тушёная с овощами',N'Свинина с гречкой',N'Плов с курицей',N'Макароны по-флотски',N'Рыба запечённая с лимоном',N'Картофельная запеканка с фаршем',N'Гречка с грибами',N'Рис с овощами',N'Кабачки фаршированные',N'Перец фаршированный',N'Куриное филе в сливочном соусе',N'Свинина тушёная с капустой',N'Овощное рагу',N'Паста с курицей',N'Запечённые рыбные котлеты',N'Картофель по-деревенски',N'Голубцы ленивые',N'Салат из огурцов и помидоров',N'Капустный витаминный салат',N'Салат с редисом и огурцом',N'Салат с жареным баклажаном',N'Свекольный салат с чесноком',N'Морковный салат с яблоком',N'Салат из огурцов со сметаной',N'Салат из помидоров с луком',N'Винегрет домашний',N'Салат с курицей и кукурузой',N'Салат с яйцом и зелёным горошком',N'Салат из моркови с чесноком',N'Салат из редьки',N'Салат картофельный',N'Салат с фасолью и овощами',N'Шарлотка с яблоками',N'Манник на кефире',N'Творожный десерт с ягодами',N'Желе ягодное',N'Банановый десерт с йогуртом',N'Яблочный крамбл',N'Запеканка творожная с изюмом',N'Печёные груши с мёдом',N'Молочный рисовый пудинг',N'Домашний ягодный мусс',N'Пирог с капустой',N'Пирог с картофелем',N'Яблочные маффины',N'Сырные лепёшки',N'Пицца домашняя с курицей',N'Булочки с корицей',N'Печенье овсяное',N'Лаваш с сыром и зеленью',N'Кексы ванильные',N'Пирог с ягодами',N'Компот из сухофруктов',N'Морс клюквенный',N'Лимонад домашний',N'Какао на молоке',N'Ягодный смузи',N'Молочный коктейль с бананом',N'Чай с имбирём и лимоном',N'Кисель ягодный',N'Яйца фаршированные сыром',N'Рулетики из кабачков',N'Бутерброды с сыром и помидором',N'Паштет из куриной печени',N'Хумус домашний',N'Гренки чесночные',N'Запечённые шампиньоны с сыром',N'Овощные палочки с соусом',N'Лаваш с курицей',N'Картофельные драники');
 SELECT COUNT(*) AS TotalRecipeCount FROM dbo.Recipes;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
GO