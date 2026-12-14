# IMPLEMENTATION_STATUS — FamilyRecipes

Статус реализации по задачам ТЗ на 2026-12-09. Легенда: **DONE** — сделано и проверено,
**PARTIAL** — сделано, но проверено не полностью, **NOT RUN** — не проверялось,
**OUT** — вне объёма текущей задачи.

## 1. Сводка по ТЗ

| # | Задача ТЗ | Статус | Где |
|---|---|---|---|
| 1 | Устранить тайм-ауты клиента | **DONE** | Дубль `AddManualItem` убран; API стартует; `smoke2.py` 17/17 |
| 2 | Дубли названий планов меню | **DONE** | `UniqueNameAsync` + суффикс периода; проверено смоуком |
| 3 | Генерация меню | **DONE** | `/api/menu/generate`, preview, regenerate, lock; SQL-тесты PASS |
| 4 | Покупки (списки, ручные позиции, пересчёт) | **DONE** | Миграция 012 (`IsManual`), исправлен ответ `Create`; контракты PASS |
| 5 | Кладовая | **DONE** | CRUD + фильтры; контракты PASS |
| 6 | Блюда (CRUD, статусы, КБЖУ) | **DONE** | `PUT .../recipe`, `PUT .../status`; контракты PASS |
| 7 | Open Food Facts | **PARTIAL** | Реализован в iOS; сетевой вызов с устройства не проверялся |
| 8 | Excel-импорт | **DONE (сервер) / PARTIAL (iOS)** | Сервер: `ExcelImportHttpTests` PASS; iOS: маршрут+multipart проверены |
| 9 | Тема и профиль | **DONE (iOS)** | `Theme`, переключатель, профиль, домохозяйства |
| 10 | КБЖУ / питание | **DONE** | `NutritionSummary`, настройки питания; контракты PASS |
| 11 | Постоянный HTTPS-хостинг | **PARTIAL** | Docker готов; домен/TLS не развёрнут (см. §4) |
| 12 | Реальные тесты | **DONE** | `dotnet test` 28/28 PASS; смоук 17/17 |
| 13 | Отчёты со статусами | **DONE** | 4 файла: `PROJECT_AUDIT`, `IMPLEMENTATION_STATUS`, `IOS_STATUS`, `TEST_REPORT` |
| 14 | Не маскировать ошибки таймаутами | **DONE** | Клиент показывает реальные коды/сообщения сервера |

## 2. iOS-переработка (детально)

Все экраны переписаны под реальный API. Перечень и назначение файлов — в
`IOS_STATUS.md` §1.

| Экран | Статус | Проверено |
|---|---|---|
| Вход/регистрация | DONE | контракт `/api/auth/*` PASS |
| Главная | DONE | сборка данных, статический аудит |
| Меню (генерация, preview, план, КБЖУ) | DONE | контракты меню PASS |
| Правила меню | DONE | `PUT /api/menu/rules/{id}` PASS |
| Покупки (список, ручные, пересчёт, copy-text) | DONE | контракты покупок PASS |
| Кладовая | DONE | CRUD PASS |
| Блюда (список, детали, редактор, OFF) | DONE / OFF PARTIAL | контракты блюд PASS; OFF — нет |
| Настройки (профиль, тема, бюджет, питание, импорт) | DONE | контракты настроек/импорта PASS |

Оговорка: **Swift не компилировался** — на Windows нет Xcode. Статический аудит чист
(скобки, дубли типов, разрешимость ссылок). Первая сборка на macOS может потребовать
мелких правок типов/импортов.

## 3. Backend-изменения

- `Entities/PlanningModels.cs` — `IsManual`, `Note`.
- `Controllers/PlanningShoppingController.cs` — ручные позиции, пересчёт с сохранением
  ручных строк и заметок, **исправленный ответ `Create`** (name/category/isManual).
- `Controllers/PlanningController.cs` — детали плана, `UniqueNameAsync`,
  `regenerate-preview`, классификация ингредиентов.
- `Services/ExcelWorkbookImportService.cs` — `CategoryId` новым ингредиентам.
- `Data/FamilyRecipesContext.cs` — уникальный индекс `(Name, HouseholdId)`.
- Миграция 012 (применена к рабочей и тестовой БД).

## 4. Что осталось (честно)

| Пункт | Статус | Что нужно |
|---|---|---|
| Сборка iOS в Xcode | NOT RUN | macOS + Xcode 15+ |
| Запуск iOS на симуляторе/устройстве | NOT RUN | то же |
| Open Food Facts с устройства | NOT RUN | запуск iOS |
| Публичный HTTPS-домен | NOT RUN | reverse-proxy + домен + сертификат |
| Android под новый домен | OUT | вне текущего ТЗ |
| Чистка временных файлов | TODO | см. §5 |

## 5. Временные файлы и инструменты проверки

В корне накопились логи и скрипты. Рекомендация — перенести проверочные скрипты в
`tools/`, а логи удалить или добавить в `.gitignore`.

Полезные инструменты (оставить, перенести в `tools/`):

| Файл | Назначение |
|---|---|
| `smoke.py`, `smoke2.py` | смоук живого API |
| `ios/swift_audit.py` | статический аудит Swift (скобки, дубли, типы) |
| `ios/appmodel_audit.py` | разрешимость `model.*` в `AppModel` |
| `ios/contract_strict.py` | обязательные DTO ↔ ответы API |
| `ios/write_contract.py` | write-маршруты и тела запросов |
| `ios/misc_contract.py` | households, приглашения, кладовая, настройки |
| `ios/apply_migration_to_test_db.py` | миграция 012 в изолированную тестовую БД |
| `ios/patch_create_list.py` | применённый патч ответа `Create` |
| `ios/mojibake_scan.py` | проверка кодировки исходников |

Временные логи (`*.log` в корне, ~50 файлов), `pantry_sample.json`, `tok.json` — можно
удалить. Они не нужны для работы проекта.

## 6. Как воспроизвести проверки

```powershell
# 1) сборка
dotnet build FamilyRecipes.Api/FamilyRecipes.Api.csproj

# 2) тесты (нужна изолированная БД с миграцией 012)
python ios/apply_migration_to_test_db.py
$env:FR_TEST_CONNECTION='Server=localhost;Database=FamilyRecipes_TenantTests_FK;Trusted_Connection=True;TrustServerCertificate=True;'
dotnet test FamilyRecipes.Api.Tests/FamilyRecipes.Api.Tests.csproj

# 3) API + смоук
$env:ASPNETCORE_ENVIRONMENT='Development'
$env:ASPNETCORE_URLS='http://0.0.0.0:5000'
$env:ConnectionStrings__FamilyRecipes='Server=localhost;Database=FamilyRecipesDB;Trusted_Connection=True;TrustServerCertificate=True;'
dotnet run --project FamilyRecipes.Api/FamilyRecipes.Api.csproj --no-build
python smoke2.py

# 4) контракты iOS
python ios/contract_strict.py
python ios/write_contract.py
python ios/misc_contract.py
```
