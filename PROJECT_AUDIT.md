# PROJECT_AUDIT — FamilyRecipes

Аудит состояния проекта на 2026-12-09 (после переработки iOS-клиента и серверных правок).
Проект — система планирования семейного питания: ASP.NET Core API + SQL Server + два
нативных клиента (Android/Compose и iOS/SwiftUI).

## 1. Стек и структура

| Слой | Технологии | Расположение |
|---|---|---|
| API | ASP.NET Core (.NET 10), EF Core 10, JWT + refresh | `FamilyRecipes.Api/` |
| БД | SQL Server, версионированные SQL-миграции | `database/migrations/` (15 скриптов) |
| Тесты | xUnit, SQL Server integration, `WebApplicationFactory` | `FamilyRecipes.Api.Tests/` (11 файлов, 28 тестов) |
| iOS | SwiftUI, async/await, Keychain, iOS 17 | `ios/FamilyRecipes/` (11 файлов, ~4970 строк) |
| Android | Kotlin, Jetpack Compose, Retrofit, MVVM | `android/app/` |
| Хостинг | Docker Compose + многоступенчатый Dockerfile | `docker-compose.yml`, `Dockerfile` |

Объём: 12 контроллеров, 3 файла сущностей, 10 сервисов, 15 SQL-миграций.

## 2. Что было сломано и что исправлено

### 2.1 Backend не компилировался (корень тайм-аутов клиента)

`PlanningShoppingController` содержал **дубль метода `AddManualItem`** (CS0111), из-за
чего `dotnet build` падал, а значит не стартовал сервер на порту 5000. Клиенты получали
тайм-аут, который маскировал реальную причину. Дубль удалён, проект собирается с 0
ошибок.

### 2.2 Дефект контракта: создание списка покупок

`POST /api/planning/shopping-lists` возвращал позиции **без поля `name`**, а iOS-модель
`PlanningListItem` требует его → декодирование ответа падало, «создать список из плана»
не работало. Ответ теперь строится тем же проекционным запросом, что и `GET`
(`name`, `category`, `isManual`, `actualPrice`, `menuPlanId`). Подробности —
`TEST_REPORT.md` §4.

### 2.3 Мультиарендность ингредиентов и ручные позиции (миграция 012)

- `IngredientCatalog` имел глобальный `UNIQUE(Name)` при том, что каталог уже
  tenant-scoped: второе домохозяйство не могло добавить «Молоко» (ошибка 2627 → HTTP
  500). Ключ заменён на `UNIQUE(Name, HouseholdId)`.
- `PlanningShoppingListItems.IsManual` — чтобы пересчёт корзины не удалял введённые
  вручную строки.
- Скрипт: `database/migrations/012_tenant_ingredient_name_and_manual_items.sql`
  (UTF-8 with BOM, `SET QUOTED_IDENTIFIER ON` обязателен). Применён и к рабочей
  `FamilyRecipesDB`, и к изолированной `FamilyRecipes_TenantTests_FK`.

### 2.4 Прочие серверные правки

- `GET /api/menu-plans/{id}` — полные детали (ингредиенты, шаги, КБЖУ).
- `POST /api/menu-plans/{planId}/regenerate-preview`.
- Уникальные имена планов (`UniqueNameAsync` с суффиксом периода).
- Классификация новых ингредиентов (`IngredientClassifier` + `IngredientCategories`) при
  создании/редактировании блюд и при импорте Excel.
- `Create`/`UpdateRecipe` в `PlanningController` классифицируют ингредиенты.
- `ExcelWorkbookImportService` присваивает `CategoryId` новым позициям каталога.

## 3. Данные (рабочая `FamilyRecipesDB`)

| Сущность | Кол-во |
|---|---:|
| Блюда (`Dishes`) | 230 |
| — из них `Ready` | 100 |
| Старые рецепты (`Recipes`) | 100 |
| Каталог ингредиентов | 359 |
| Планы меню | 4 |
| Домохозяйства | 2 |

Миграция 010 бэкфилла перенесла 100 рецептов в `Dishes` со статусом `Ready` (с
ингредиентами и шагами), поэтому генератор меню и списки покупок работают на реальных
данных.

## 4. Состояние клиентов

- **iOS**: полностью переработан (см. `IOS_STATUS.md`). Не компилировался на Windows —
  только статический аудит. Контракты DTO сверены с живым API: 25/25 + 21/21 + 16/16.
- **Android**: остаётся прежним Compose-клиентом; под новый домен планирования покрыт
  частично. Вне рамок текущей задачи (ТЗ — iOS).

## 5. Архитектурные риски и ограничения

1. **Порт/хост в клиенте.** iOS берёт адрес из `Info.plist` `APIBaseURL`. Для устройства
   нужен IP хоста в той же сети; для постоянного доступа — HTTPS-домен (§7).
2. **Секреты.** В `appsettings.json` лежит development-ключ. Вне Development приложение
   отказывается стартовать с дефолтным/коротким ключом — это защита, а не баг.
3. **SQL Server в Docker.** Compose использует `host.docker.internal`; в Linux-хостах
   нужен `extra_hosts` (уже есть).
4. **Open Food Facts** вызывается с устройства напрямую, без серверного прокси и кэша.
5. **Миграции 007–009** ограничены тестовой БД и не являются продакшн-скриптами.
6. **Нет компилятора Swift на Windows** — единственный существенный непроверенный
   участок.

## 6. Качество и проверки

- `dotnet build` — 0 ошибок.
- `dotnet test` — 28/28 PASS на изолированной БД.
- Смоук живого API — 17/17 PASS.
- Контракты iOS ↔ API — 62 проверки PASS (25 + 21 + 16).
- Статический аудит Swift — скобки, дубли типов, ссылки `model.*` и типов: чисто.

Полные результаты и логи — `TEST_REPORT.md`.

## 7. Постоянный HTTPS-хостинг

`Dockerfile` и `docker-compose.yml` готовы к запуску (`docker compose up -d --build`,
Swagger на `:5000/swagger`). Для постоянного HTTPS нужен reverse-proxy с TLS (Caddy или
nginx+certbot) перед контейнером `api:80`, секреты через env/secret-store и доступный
SQL Server. Пошагово — `IOS_STATUS.md` §6.

## 8. Рекомендации

1. Собрать iOS-проект на macOS/Xcode 15+ и устранить мелкие правки типов (ожидаемо).
2. Закрыть `Auth__SigningKey` и строку подключения в secret-store перед публикацией.
3. Поставить reverse-proxy с автоматическим TLS (Caddy) и домен.
4. Довести Android-клиент до новых эндпоинтов планирования (вне текущего ТЗ).
5. Убрать временные проверочные скрипты/логи из корня или перенести в `tools/`
   (см. `IMPLEMENTATION_STATUS.md` §5).
