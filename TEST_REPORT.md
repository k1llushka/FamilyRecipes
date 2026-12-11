# TEST_REPORT — FamilyRecipes

## Актуальная проверка — 11 декабря 2026

Проверки выполнены на SQL Server в контейнере `sql1`, база `FamilyRecipes_TenantTests_FK`. Рабочая база `FamilyRecipesDB` не использовалась. Контейнер SQL Server и его volumes не пересоздавались. Пароли и токены в отчёт не включены.

### Исправленные первопричины

- Новые `Dish`, `CatalogIngredient` и `PlanningShoppingList` сохраняли tenant ID как теневое свойство EF Core. При добавлении связанных сущностей EF сообщал `The value of '…HouseholdId' is unknown`. Для этих сущностей `HouseholdId` теперь явное свойство; API устанавливает его из текущего tenant. Создание блюда после исправления проверено HTTP `201`.
- Ручное добавление позиции вызывало ошибку SQL Server: таблица `PlanningShoppingLists` содержит trigger, а EF Core 10 отправлял `OUTPUT` без `INTO`. Для этой таблицы выключен SQL `OUTPUT` clause в модели EF. Добавление, редактирование и пересчёт итогов проверены после исправления.
- Добавление/редактирование ручной позиции теперь атомарно: создание продукта и запись списка выполняются в транзакции. У ручных позиций сохраняется необязательная цена за единицу; UI позволяет изменить название, количество, единицу, цену и отметку покупки.
- В iOS исправлена группировка блюд (`items` в типе, map и отображении), показ ошибок больше не меняет `@Published` при чтении binding, декодер ошибок принимает серверные `error`, `detail` и `title`, добавлена обработка HTTP `413`.
- В настройках проекта iOS выставлено `ALWAYS_SEARCH_USER_PATHS = NO`, что убрало предупреждение Traditional headermap style.

### Реальные проверки

| Сценарий | Результат |
|---|---|
| Backend `dotnet build FamilyRecipes.Api/FamilyRecipes.Api.csproj -c Release` | **PASS**, 0 ошибок и предупреждений компилятора. |
| Docker Compose API | **PASS**; API healthy, порт `5050`, SQL Server `sql1:1433`, общая сеть `familyrecipes-net`; Compose передаёт `ConnectionStrings__FamilyRecipes`, база в строке подключения — `FamilyRecipes_TenantTests_FK`, используется SQL authentication. В `Program.cs` API ждёт SQL через `CanConnectAsync` до 30 попыток с паузой 2 секунды. |
| SQL Server контейнер | **PASS**; контейнер `sql1` оставался запущен, volume не удалялся. |
| Swagger `/swagger/index.html` | HTTP **200**. |
| Импорт XLSX | `POST /api/imports/excel` — **201**, batch `1005`, сохранены строки листов. |
| Повтор того же XLSX | **200**, `alreadyImported=true`, ноль новых строк. |
| Пустой, повреждённый и неподдерживаемый файл | Каждый запрос вернул **400** с сообщением о пустой книге или поддерживаемом формате `.xlsx`; HTTP 500 не возник. |
| История / детали импорта | `GET /api/imports` — **200**; `GET /api/imports/1005` — **200**. Анонимная история — **401**. |
| Прямая SQL-проверка | Через `sqlcmd` в `FamilyRecipes_TenantTests_FK`: для проверенного tenant — **8 Dishes, 1 MenuPlan, 2 PlanningShoppingLists, 5 PlanningShoppingListItems**; сработавшая таблица `PlanningShoppingLists` содержит trigger `TR_PlanningShoppingLists_HouseholdImmutable`. |
| Создание готовых блюд и участника семьи | Каждый запрос создания — **201**. |
| Предпросмотр меню | `POST /api/menu/generate` — **200**, ответ содержал реальные блюда, порции и даты. |
| Сохранение / повторное чтение меню | `POST /api/menu-plans` — **201**, план ID `1`; `GET /api/menu-plans/1` — **200**. |
| Список покупок «Из меню» | Создание из сохранённого плана — **201**. |
| Ручной список и позиции | Создание списка — **201**; добавить — **200**; изменить — **204**; отметить купленным — **204**; удалить — **204**. |
| Сохранение после перезапуска API | После `docker compose restart api` список и меню повторно прочитаны с HTTP **200**. |
| Изоляция tenant | Другой tenant получил **404** на редактирование и удаление позиции; позиция осталась видна исходному владельцу. Коллекция списков второго tenant не содержала чужой список. |
| Откат при ошибке | Невалидная цена вернула **400**; продукт, сохранённый до валидации позиции, отсутствовал после отката транзакции. |
| Анонимные защищённые запросы | История импортов и планы меню вернули **401**. |
| iOS `xcodebuild` | **BUILD SUCCEEDED** для симулятора iPhone 17. Ошибок компиляции нет; остаётся предупреждение App Intents metadata extraction (в проекте нет AppIntents framework). |
| iOS UI тесты на симуляторе | Не запускались; проверена сборка, не ручная навигация в приложении. |
| Автотесты .NET | **НЕ ЗАПУЩЕНЫ**: `dotnet test` собрал API и тестовую сборку, но test runner завершился до исполнения с `NullReferenceException` в `DotnetTestHostManager.GetTestHostPath`. Это не результат PASS/FAIL тест-кейсов. |

### Проверка импорта и iOS DTO

Фактический JSON истории и деталей импорта содержит `id`, `sourceFile`, `sourceHash`, `importedAt` и `notes`. В Swift-модели nullable-поля объявлены optional, поэтому `null` допустим; история успешно декодировалась через iOS API contract. Ошибка «данные отсутствуют» не воспроизвелась на текущем JSON.

### Изменённые файлы

- `FamilyRecipes.Api/Entities/PlanningModels.cs`
- `FamilyRecipes.Api/Data/FamilyRecipesContext.cs`
- `FamilyRecipes.Api/Controllers/PlanningController.cs`
- `FamilyRecipes.Api/Controllers/PlanningShoppingController.cs`
- `ios/FamilyRecipes/FamilyRecipesApp.swift`
- `ios/FamilyRecipes/DishesViews.swift`
- `ios/FamilyRecipes/ShoppingViews.swift`
- `ios/FamilyRecipes/APIClient.swift`
- `ios/FamilyRecipes/Models.swift`
- `ios/FamilyRecipes.xcodeproj/project.pbxproj`

### Оставшаяся проверка

Автоматические .NET тесты требуют устранить сбой test host в текущем окружении и запустить их повторно. Ручные HTTP-проверки выше прошли на реальном API и тестовой SQL базе. Пользовательские сценарии iOS не прогонялись в запущенном симуляторе.
