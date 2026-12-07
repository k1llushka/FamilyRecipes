# Tenant relationship matrix

## Evidence and current database snapshot

Read-only metadata query and migration reapplication were performed against SQL Server `DESKTOP-V3GVIBO\SQLEXPRESS`, database `FamilyRecipes_TenantTests_FK`, on 2026-12-05. The query verified the current DB name before reading metadata. It returned **39 user tables and 49 enabled, trusted foreign keys**. All 49 rows reported `is_disabled=0` and `is_not_trusted=0`. The original schema had 38 tables; migration 009 added `HouseholdMenuGenerationRules`.

This is evidence about the named test database only. `FamilyRecipesDB`, `FamilyRecipes_TenantTests`, and the legacy rows “Сырники” / “Овощной салат” were not accessed during this release check.

## All tables in the verified test schema

| Table | Scope | Household relationship / decision |
|---|---|---|
| AppSettings | Tenant settings | `HouseholdId`; composite primary key `(HouseholdId, Key)`; household FK. |
| AppUsers | Global identity | Account rows; household access is mediated by memberships. |
| BudgetSettings | Tenant settings | One row per household enforced by unique index; household FK. |
| Categories | Global lookup | Shared legacy recipe category. |
| DishCategories | Global lookup | Shared planning dish category. |
| Dishes | Tenant root | `HouseholdId`; household FK and composite keys for child relationships. |
| DishIngredients | Tenant child | Inherits dish household; composite FK to dish and `IngredientCatalog`. |
| DishSourceCompositions | Tenant child | Must match both dish and import batch household (007). |
| DishSteps | Tenant child | Inherits dish household (008). |
| FamilyMemberDishPortions | Tenant child | Composite FKs to family member and dish (008). |
| FamilyMemberPortions | Tenant child | Composite FK to family member; meal type remains global (008). |
| FamilyMembers | Tenant root | Household FK and composite key. |
| HouseholdInvites | Tenant access data | Household FK; creator is an identity reference. |
| HouseholdMemberships | Tenant access data | Membership joins a user and household; unique membership key and FKs. |
| HouseholdMenuGenerationRules | Tenant settings | Per-household override for a global meal-type default (009). |
| Households | Tenant root | Root household and owner user FK. |
| ImportedMenuSchedule | Tenant child | Composite FK to one household's import batch (007). |
| ImportedShoppingReferences | Tenant child | Composite FK to one household's import batch (007). |
| ImportedWeeklyShoppingItems | Tenant child | Composite FK to one household's import batch (007). |
| IngredientCatalog | Tenant root/catalog | Household-specific ingredients, categories and prices; separate from global `Ingredients`. |
| IngredientCategories | Global lookup | Shared category names for the planning ingredient catalog. |
| IngredientPriceHistory | Tenant child | Composite FKs to household ingredient and canonical `SourceImportBatchId` (007). |
| Ingredients | Global lookup | Legacy shared ingredient dictionary; deliberately no `HouseholdId`. |
| MealTypes | Global lookup | Shared meal-type dictionary. |
| MenuEntries | Tenant child | Composite FKs to menu plan and dish; meal type remains global (008). |
| MenuEntryMemberPortions | Tenant child | Composite FKs to menu entry and family member (008). |
| MenuGenerationRules | Global defaults | Defaults by global meal type; edits are stored as household overrides. |
| MenuPlans | Tenant root | Household FK and composite key. |
| NutritionSettings | Tenant settings | One row per household enforced by unique index; household FK. |
| PantryItems | Tenant data | Household FK and composite FK to same-household ingredient. |
| PlanningShoppingListItems | Tenant child | Composite FKs to list and same-household ingredient (008). |
| PlanningShoppingLists | Tenant root | Household FK; optional menu plan uses composite FK to same household (008). |
| RecipeIngredients | Tenant child | Composite FK to recipe; global `Ingredients` FK remains ordinary. Nullable tenant value is reserved for unresolved legacy recipe children (008). |
| Recipes | Tenant root / legacy exception | Tenant filter applies to normal tenants. `HouseholdId=0` legacy rows are retained and not linked to a household FK. |
| RecipeSteps | Tenant child | Composite FK to recipe; nullable tenant value is reserved for unresolved legacy recipe children (008). |
| RefreshSessions | Global identity data | User FK; token values are stored hashed by the backend. |
| ShoppingItems | Tenant child | Composite FK to same-household `ShoppingLists` (008). |
| ShoppingLists | Tenant root | Household FK and composite key. |
| SourceImportBatches | Tenant root | Household FK, immutable owner trigger, unique `(HouseholdId, SourceFile, SourceHash)` (007). |

## Tenant-dependent relationships and SQL constraints

| Child → parent | Tenant constraint | Status in `FamilyRecipes_TenantTests_FK` |
|---|---|---|
| DishIngredients → Dishes | `(DishId, HouseholdId)` | Implemented by 008; tested as composite FK. |
| DishIngredients → IngredientCatalog | `(IngredientId, HouseholdId)` | Implemented by 008. |
| DishSteps → Dishes | `(DishId, HouseholdId)` | Implemented by 008. |
| FamilyMemberPortions → FamilyMembers | `(FamilyMemberId, HouseholdId)` | Implemented by 008. |
| FamilyMemberDishPortions → FamilyMembers / Dishes | Both `(Id, HouseholdId)` references | Implemented by 008. |
| MenuEntries → MenuPlans / Dishes | Both `(Id, HouseholdId)` references | Implemented by 008. |
| MenuEntryMemberPortions → MenuEntries / FamilyMembers | Both `(Id, HouseholdId)` references | Implemented by 008. |
| PantryItems → IngredientCatalog | `(IngredientId, HouseholdId)` | Implemented by 008. |
| PlanningShoppingListItems → PlanningShoppingLists / IngredientCatalog | Both `(Id, HouseholdId)` references | Implemented by 008. |
| PlanningShoppingLists → MenuPlans | `(MenuPlanId, HouseholdId)`; nullable menu id semantics retained | Implemented by 008. |
| ShoppingItems → ShoppingLists | `(ListID, HouseholdId)` | Implemented by 008. |
| RecipeIngredients / RecipeSteps → Recipes | `(RecipeId, HouseholdId)` | Implemented by 008; tenant remains nullable only for parent recipe `HouseholdId=0`. |
| Imported schedule/shopping rows → SourceImportBatches | `(BatchId, HouseholdId)` | Implemented by 007. |
| DishSourceCompositions → SourceImportBatches / Dishes | Both `(Id, HouseholdId)` references | Implemented by 007. |
| IngredientPriceHistory → SourceImportBatches / IngredientCatalog | `(SourceBatchId, HouseholdId)` and `(IngredientId, HouseholdId)` | Implemented by 007; erroneous shadow `BatchId` removed after zero-value check. |
| Tenant roots/settings → Households | `HouseholdId → Households.Id` | Implemented for roots except `Recipes`, which must retain the two unresolved `HouseholdId=0` legacy rows. |
| HouseholdMenuGenerationRules → Households / MealTypes | Household FK plus global meal type FK | Implemented by 009. |

## Import and legacy data decisions

`Ingredients` is global because legacy recipe creation resolves names against a shared catalog. `IngredientCatalog`, its prices, pantry entries, dishes, and recipes are tenant data. Excel import has a separate batch for each household, even for identical workbook bytes. The API computes the hash, derives household from the authenticated `TenantContext`, and enforces idempotency per household.

The scripts do not infer ownership for historical batches. 007 reports and stops if existing batches have no confirmed household; it does not create a quarantine archive. The test database had no unresolved historical batch when 007 was first applied, so no quarantine behavior was exercised. A production conversion remains blocked until each production database is independently audited and unknown records can be preserved safely.

## Test status

On 2026-12-05, 007 and 008 were reapplied successfully to `FamilyRecipes_TenantTests_FK`; all emitted tenant FKs were enabled/trusted. The final test suite separately reported 39 tables / 49 enabled, trusted FKs. 009 is reapplied twice by the test fixture. See [TENANT_SECURITY_TEST_REPORT.md](TENANT_SECURITY_TEST_REPORT.md). No test-database metadata is a statement about production databases.
