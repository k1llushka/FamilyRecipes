# FamilyRecipes

FamilyRecipes is a shared meal-planning system with an ASP.NET Core API, SQL Server, an Android client and a SwiftUI iOS client. Both clients call the same API; neither connects directly to SQL Server. Household ownership comes from the authenticated server context.

## Project layout

- `FamilyRecipes.Api/` — ASP.NET Core API, EF Core model, JWT/refresh-token auth, Excel import and meal-planning services.
- `FamilyRecipes.Api.Tests/` — unit, SQL Server integration, import and HTTP security tests.
- `android/` — Kotlin, Jetpack Compose, MVVM and Retrofit client.
- `ios/FamilyRecipes.xcodeproj` — SwiftUI and async/await client.
- `database/migrations/` — versioned SQL Server scripts. Scripts 007–009 are restricted to `FamilyRecipes_TenantTests_FK` and are not production deployment scripts.
- `database/import_menu_workbook.py` — read-only workbook analyzer and optional authenticated API uploader. It does not connect to SQL Server or generate SQL.

## Docker Setup

Run the ASP.NET Core API via Docker Compose:

- **Запуск**:
  ```powershell
  docker compose up -d --build
  ```
- **Просмотр логов**:
  ```powershell
  docker compose logs -f api
  ```
- **Остановка**:
  ```powershell
  docker compose down
  ```
- **Перезапуск**:
  ```powershell
  docker compose restart api
  ```

Swagger UI is available at `http://localhost:5000/swagger`.

## Local API setup

Use a disposable/local SQL Server database that has been initialized with the reviewed schema scripts. Do not run test-only scripts against `FamilyRecipesDB`. For a local Development API, set a connection string through an environment variable or user secrets:

```powershell
$env:ConnectionStrings__FamilyRecipes='Server=localhost\SQLEXPRESS;Database=FamilyRecipes_TenantTests_FK;Trusted_Connection=True;TrustServerCertificate=True;'
$env:Auth__SigningKey='development-only-key-at-least-32-bytes-long'
dotnet run --project .\FamilyRecipes.Api\FamilyRecipes.Api.csproj --urls http://0.0.0.0:5000
```

The committed signing key is development-only. Non-Development startup rejects a missing, short, or default key. Production secrets must come from a secret store. Swagger is enabled only in Development.

## Excel import

The old direct SQL workbook import has been retired. Analyze a workbook or upload it through the authenticated API:

```powershell
python -m pip install -r database\requirements.txt
python database\import_menu_workbook.py 'C:\path\menu.xlsx' --output "$env:TEMP\menu-analysis.json"
$env:FAMILYRECIPES_API_URL='https://api.example.invalid'
$env:FAMILYRECIPES_ACCESS_TOKEN='<access-token>'
python database\import_menu_workbook.py 'C:\path\menu.xlsx' --upload
```
```powershell
python database\import_menu_workbook.py --upload
```

`POST /api/imports/excel` accepts multipart form field `file`. The API derives `HouseholdId` from the validated JWT/TenantContext and commits batch plus children transactionally. Import identity is `(HouseholdId, SourceFile, SourceHash)`. Do not put a household id in the workbook or client request. The analyzer's JSON manifest is untrusted source material and does not create recipes, prices, nutrition facts, or ownership.

`database/import_menu_august_2026.sql` is retired and now fails closed with a message directing operators to the API. Do not execute archived/import SQL as an alternative path.

## Test on the isolated SQL Server database

Set the test connection explicitly; the integration fixture refuses a database other than `FamilyRecipes_TenantTests_FK`:

```powershell
$env:FR_TEST_CONNECTION='Server=DESKTOP-V3GVIBO\SQLEXPRESS;Database=FamilyRecipes_TenantTests_FK;Trusted_Connection=True;TrustServerCertificate=True'
dotnet test .\FamilyRecipes.Api.Tests\FamilyRecipes.Api.Tests.csproj --no-restore
```

Never point tests at `FamilyRecipesDB`. Current verified test schema is 39 tables and 49 enabled/trusted foreign keys. Migration 009 is reapplied and postcondition-checked by the test fixture. The 007 and 008 scripts also have an in-script `DB_NAME()` guard. Database test changes are limited to the named isolated test database.

## Build clients

```powershell
dotnet build .\FamilyRecipes.Api\FamilyRecipes.Api.csproj --no-restore
.\gradlew.bat :app:assembleRelease
```

For Android, set `JAVA_HOME` to the JDK bundled with Android Studio if needed. The default API URL is Android Emulator's `http://10.0.2.2:5000/`; a physical device must use an HTTPS address reachable from that device. iOS requires macOS/Xcode; see [IOS_SETUP.md](IOS_SETUP.md). On Windows in this run, Xcode/Swift were unavailable, so iOS was not compiled or simulator-tested.

## Release status

The backend build, SQL Server test suite, Android Release APK build, Python compilation and workbook analysis passed in the current check. The test suite passed 26/26 against `FamilyRecipes_TenantTests_FK`; 007 and 008 were reapplied there successfully, and 009 is applied twice by the suite. This does not establish production database readiness. `FamilyRecipesDB` and the legacy rows with `HouseholdId = 0` were not accessed in this run.

This project is **not yet a verified production Release Candidate**. The iOS binary was not built, neither client was manually exercised against a live deployment, production schema/data history has not been audited for these migrations, and backup/restore and deployment drills remain outstanding. Do not deploy test-only migrations. See [TENANT_SECURITY_TEST_REPORT.md](TENANT_SECURITY_TEST_REPORT.md) and setup guides for exact coverage.
