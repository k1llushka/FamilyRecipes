# Tenant security and release verification report

**Check date:** 2026-12-05 (Europe/Moscow)  
**SQL Server used:** `DESKTOP-V3GVIBO\SQLEXPRESS`  
**Database used for every database-changing verification:** `FamilyRecipes_TenantTests_FK`

## Environment boundary

- `FamilyRecipesDB`: **Not accessed or changed** in this verification.
- `FamilyRecipes_TenantTests`: **Not accessed or changed** in this verification.
- The two legacy recipes “Сырники” and “Овощной салат” and their child rows: **Not accessed or changed** in this verification. Their preservation in other databases is not newly verified here.
- Before reapplying 007 and 008, a separate `DB_NAME()` query returned `FamilyRecipes_TenantTests_FK`; both scripts also contain in-script guards. The 009 integration fixture checks the database name and schema postconditions.

## Results

| Check | Status | Evidence / limitation |
|---|---|---|
| API `dotnet build` | **Passed** | `FamilyRecipes.Api.csproj --no-restore`; 0 warnings, 0 errors. |
| API unit + SQL Server integration tests | **Passed** | 26/26 passed with explicit `FR_TEST_CONNECTION` to `FamilyRecipes_TenantTests_FK`. |
| Observed SQL test schema | **Passed** | Test output: 39 tables, 49 enabled/trusted FKs. Read-only metadata query confirmed all 49 have `is_disabled=0`, `is_not_trusted=0`. |
| Migration 007 reapplication | **Passed** | Explicit precheck, then `007_tenant_import_batches.sql` completed on the named test database. Output enumerated batch composite FKs as enabled and trusted; `IngredientPriceHistory.BatchId` postcondition passed. |
| Migration 008 reapplication | **Passed** | Explicit precheck, then `008_tenant_relationships.sql` completed on the named test database. Emitted tenant relationship FKs were enabled and trusted. |
| Migration 009 idempotency | **Passed** | Integration fixture applied 009 twice and verified household settings schema postconditions. |
| API import authentication and tenant isolation | **Passed** | HTTP integration tests cover authorized import, two-household same-file isolation, repeat idempotency, unauthenticated access, tenant/household tampering and foreign batch visibility. |
| Concurrent duplicate import | **Passed** | HTTP integration test confirms simultaneous duplicate uploads create one batch. |
| Import rollback | **Passed** | HTTP integration test forces a database error and verifies no partial batch/child state remains. |
| Household settings isolation | **Passed** | HTTP integration test changes A's setting/rule and verifies B still sees its own values/default. |
| Menu generation and regeneration | **Passed** | SQL Server tests cover monthly limits, batch reheating, different member portions, month boundary, locked batches and insufficient choices without overwriting a plan. |
| EF Core tenant model | **Passed** | Model tests verify composite relationships, household filters/settings, canonical `SourceBatchId`, absence of shadow `BatchId`, and immutable batch ownership. |
| Android Release build | **Passed** | `:app:assembleRelease`, including Kotlin compilation, lint vital and APK packaging; 47 actionable Gradle tasks. |
| Android live UI/API session | **Not run** | No manual emulator sign-in, screen navigation or live server session was performed during this final check. |
| iOS Release build / simulator suite | **Blocked** | This Windows environment has no `xcodebuild`, Swift compiler or iOS SDK. |
| Python importer compilation | **Passed** | `python -m py_compile database/import_menu_workbook.py`. |
| Workbook analyzer smoke test | **Passed** | Analyzed the provided workbook read-only and wrote a temp JSON manifest; four worksheets contained 31, 13, 55 and 127 nonempty rows. No upload was sent. |
| Authenticated Excel upload from Python | **Not run** | No real access token/API target was available for a user-session upload; server-side HTTP import is covered by integration tests. |
| Direct SQL negative inserts for every one of 008's composite FKs | **Not run in this final pass** | All FKs were enabled/trusted and SQL scripts reapplied. This report does not claim a fresh manual violating insert for each constraint. |
| Production DB/schema/data audit | **Not run** | No production database was opened; test schema evidence cannot establish production state. |
| Backup/restore rehearsal | **Not run** | No backup or restore operation was performed. |

## Test suite composition

The 26 passing cases include conversion/shopping arithmetic, SQL menu generation/regeneration, HTTP Excel import/auth/isolation, household preference isolation, and EF model/tenant ownership tests. Test commands used:

```powershell
$env:FR_TEST_CONNECTION='Server=DESKTOP-V3GVIBO\SQLEXPRESS;Database=FamilyRecipes_TenantTests_FK;Trusted_Connection=True;TrustServerCertificate=True'
dotnet test .\FamilyRecipes.Api.Tests\FamilyRecipes.Api.Tests.csproj --no-restore --logger 'console;verbosity=normal'
```

## Current schema notes

007 enforces `SourceImportBatches` household ownership, `(HouseholdId, SourceFile, SourceHash)` uniqueness, and composite batch FKs. `IngredientPriceHistory.SourceBatchId` is canonical. The old shadow `BatchId` was removed only after a zero-value check in the test DB. 008 covers the remaining tenant-dependent menu, recipe, dish, portion and shopping child relationships, including `DishIngredients → Dishes`, `MenuEntries → MenuPlans`, `ShoppingItems → ShoppingLists`. 009 stores menu-rule overrides and AppSettings per household. Full table/relationship inventory is in [TENANT_RELATIONSHIP_MATRIX.md](TENANT_RELATIONSHIP_MATRIX.md).

Unknown historical import ownership is fail-closed by 007; it is **not** automatically assigned or moved to quarantine. The original test DB had no unresolved batch at the time of first migration. No claim is made about unknown records in uninspected databases.

## Release assessment

**Not ready to declare a production Release Candidate.** API build/tests and Android Release build passed, but iOS could not be compiled or exercised, Android was not manually tested against the live API, the production database has not been audited, production-specific migration scripts have not been prepared/reviewed, and backup/restore has not been rehearsed. The current 007–009 scripts are test-database-guarded. Keep `FamilyRecipesDB` untouched until a separate production plan and approval.
