# TEST_REPORT — FamilyRecipes

Дата прогона: 2026-12-09. Окружение: Windows 10/11, .NET 10 SDK, SQL Server на `localhost`,
API запущен на `http://127.0.0.1:5000` (`ASPNETCORE_ENVIRONMENT=Development`).

Все результаты ниже получены фактическим запуском, а не предположением. Логи лежат рядом
с отчётом (`smoke2.log`, `test1.log`, `test2.log`, `ios/*.out`).

## 1. Сборка

| Что | Команда | Результат |
|---|---|---|
| API | `dotnet build FamilyRecipes.Api/FamilyRecipes.Api.csproj` | **PASS** — 0 ошибок, 0 предупреждений |
| Тесты | `dotnet build FamilyRecipes.Api.Tests/...` | **PASS** (в составе `dotnet test`) |
| iOS | — | **NOT RUN** — на Windows нет `xcodebuild`/Swift-компилятора |

Сборка SwiftUI-кода не проверялась компилятором. Проведён только статический аудит:
баланс скобок, отсутствие дублирующихся типов, разрешимость всех `model.*`-обращений к
членам `AppModel` и всех Capitalised-идентификаторов. Скрипты аудита: `ios/swift_audit.py`,
`ios/appmodel_audit.py`, вывод — `ios/audit_out.txt`, `ios/appmodel_out.txt`.

## 2. `dotnet test` — 28/28 PASS

Команда:

```powershell
$env:FR_TEST_CONNECTION='Server=localhost;Database=FamilyRecipes_TenantTests_FK;Trusted_Connection=True;TrustServerCertificate=True;'
dotnet test FamilyRecipes.Api.Tests/FamilyRecipes.Api.Tests.csproj
```

Результат: `Пройдено 28, провалено 0, пропущено 0` (TRX: `FamilyRecipes.Api.Tests/TestResults/results.trx`).

| Набор | Тесты | Результат |
|---|---|---|
| `UnitConversionTests` | 7 (теории: 1→1000, 250→0.25, 500→0.5, 2.5→2500, несовместимые, отрицательные, агрегация корзины) | PASS |
| `MenuGenerationSqlTests` | 4 | PASS |
| `MenuRegenerationSqlTests` | 5 | PASS |
| `TenantCrudHttpTests` | 1 | PASS |
| `TenantFkSqlTests` | 1 | PASS |
| `TenantImportModelTests` | 5 | PASS |
| `ExcelImportHttpTests` | 5 | PASS |

Перед прогоном миграция 012 применена и к изолированной тестовой БД
(`ios/apply_migration_to_test_db.py`, вывод `ios/mig_test_db.out`): EF-модель ожидает
`PlanningShoppingListItems.IsManual`, без миграции SQL-тесты падали бы на схеме.

## 3. Смоук живого API — 17/17 PASS

`python smoke2.py` (лог `smoke2.log`), пользователь `smoke20261209125309@test.local`
(household 1). Покрыто: login, `/api/dishes` (100 `Ready` с ингредиентами и шагами),
`/api/menu/generate` (3 приёма), создание плана + уникальный суффикс имени,
`GET /api/menu-plans/{id}` с ингредиентами, preview списка покупок, создание списка,
ручная позиция с классификатором, PATCH с заметкой, пересчёт с сохранением заметки,
copy-text, regenerate-preview, кладовая, каталог ингредиентов (306 позиций).

## 4. Контракт DTO ↔ реальные ответы API

Три скрипта сверяют `ios/FamilyRecipes/Models.swift` с живыми ответами:

| Скрипт | Проверок | Результат | Лог |
|---|---|---|---|
| `ios/contract_strict.py` | 25 | **25/25 OK** — все обязательные (не-опциональные) поля присутствуют, включая `NutritionSummary`/`NutritionDay`/`NutritionMeal` | `ios/contract_strict.out` |
| `ios/write_contract.py` | 21 | **21/21 PASS** — write-маршруты и тела запросов, ровно как их шлёт клиент | `ios/write_contract.out` |
| `ios/misc_contract.py` | 16 | **16/16 PASS** — households, приглашения, кладовая CRUD, настройки, правила, Excel-маршрут, refresh | `ios/misc_contract.out` |

### Найденный и исправленный дефект

`POST /api/planning/shopping-lists` возвращал позиции **без поля `name`** (и без
`category`/`isManual`/`actualPrice`/`menuPlanId`). Клиент декодирует этот ответ в
`PlanningListItem`, где `name` — обязательное поле, поэтому «создать список покупок из
плана» на устройстве падало бы на декодировании. Исправлено в
`PlanningShoppingController.Create`: ответ строится из сохранённых строк тем же
проекционным запросом, что и `GET`. Проверено: `status 201`, `missing required: []`,
item-ключи содержат `name`, `category`, `isManual`.

Дополнительно `ShoppingPreviewItem.id` в Swift был `ingredientId`; при разных единицах
одного ингредиента (`г` и `шт`) это дало бы дубли `Identifiable`-ключей в `ForEach`.
Ключ изменён на `"\(ingredientId)-\(unit)"`.

## 5. Что НЕ проверено (честно)

| Пункт | Статус | Причина |
|---|---|---|
| Компиляция Swift / сборка Xcode | NOT RUN | Нет macOS/Xcode |
| Запуск приложения на симуляторе/устройстве | NOT RUN | Нет macOS/Xcode |
| Open Food Facts запросы с устройства | NOT RUN | Внешний сервис, требует запуска iOS |
| Excel-импорт реального `.xlsx` через iOS | PARTIAL | Маршрут и multipart-форма проверены (400 на мусорный файл); полный импорт книги проверен на сервере в `ExcelImportHttpTests` |
| HTTPS-хостинг | NOT RUN | Нужен внешний хост/домен, см. `IOS_STATUS.md` §5 |

## 6. Ограничения среды, влияющие на чтение логов

- Вывод `sqlcmd`/консоли в Windows с CP866 искажает кириллицу в терминале; сами файлы
  исходников — корректный UTF-8 (проверено побайтово, `ios/mojibake_scan.py` → 0 файлов
  с mojibake). Искажения в консольном выводе не означают порчу данных.
- `sqlcmd -i` требует UTF-8 with BOM для кириллицы в комментариях/литералах.
