# Tenant migration notes

All facts in this document apply to the isolated SQL Server database `FamilyRecipes_TenantTests_FK` on `DESKTOP-V3GVIBO\SQLEXPRESS`. Migrations 007–009 include a database-name guard. They must not be run on `FamilyRecipesDB`; they are not reviewed production deployment scripts.

## 007 — import batches

`database/migrations/007_tenant_import_batches.sql` adds ownership and alternate keys to `SourceImportBatches`, household-scoped `(HouseholdId, SourceFile, SourceHash)` uniqueness, and composite FK relationships for imported schedule, imported shopping records, dish source compositions and ingredient price history. Household is copied into child rows only from a verified owned batch. The script uses `IngredientPriceHistory.SourceBatchId`; it reports and stops if the shadow `BatchId` has values, and only removes that column after a zero-value/dependency check.

On 2026-12-05, a `DB_NAME()` precheck returned `FamilyRecipes_TenantTests_FK`, and 007 was reapplied successfully. The script returned enabled/trusted composite FK metadata. No production or legacy recipe database was used.

## 008 — tenant child relationships

`database/migrations/008_tenant_relationships.sql` adds `HouseholdId` to DishIngredients, DishSteps, family portion tables, MenuEntries, MenuEntryMemberPortions, PlanningShoppingListItems, ShoppingItems, RecipeIngredients and RecipeSteps. It creates alternate keys and same-household FKs, including the dish composition, menu plan and shopping list relationships. It also binds PlanningShoppingLists to an optional same-household MenuPlan.

Recipe children of known household recipes are scoped. Recipe children whose parent has `HouseholdId=0` remain nullable and unchanged. On 2026-12-05, 008 was reapplied successfully after an explicit database-name check; emitted FKs were enabled and trusted.

## 009 — household preferences

`database/migrations/009_household_preferences.sql` creates household overrides for menu generation rules, scopes AppSettings by household, and enforces one budget/nutrition settings row per household. It stops if existing settings cannot be safely scoped. The integration-test fixture applies 009 twice and verifies postconditions. Final SQL fixture output observed 39 tables and 49 enabled/trusted FKs.

## Import operation

Excel writes now use protected `POST /api/imports/excel`. The API derives ownership from validated `TenantContext`, uses a transaction and per-import application lock, and scopes idempotency by household. `database/import_menu_workbook.py` only analyzes a workbook or uploads it to this API; it has no SQL connection or SQL output. `database/import_menu_august_2026.sql` has been retired and refuses use.

## Historical data restrictions

007 stops before mutation when a historical batch has no proven household. It does not infer ownership or create a quarantine table. No facts are claimed about production batch rows because production DBs were not inspected in the final check. The two `HouseholdId=0` recipes and their children were not accessed or changed. Unknown historical data must be audited and preserved under a separately reviewed production plan.
