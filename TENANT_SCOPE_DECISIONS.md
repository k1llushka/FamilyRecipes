# Tenant scope decisions

## Approved data model

| Data | Scope | Rule |
|---|---|---|
| `Ingredients` | Global catalog | Legacy recipe API resolves/reuses ingredient rows by name across recipes. Do not add a household column to this shared lookup. |
| `IngredientCatalog` | Household-owned | Planning ingredient, category, price and pantry associations are household-specific. Composite tenant FKs prevent another household's ingredient from being referenced. |
| `Recipes` | Household-owned, with unresolved legacy exception | Normal CRUD rows use the authenticated tenant. Existing rows with `HouseholdId=0` are hidden from ordinary tenant filters. Do not assign, alter or delete them without documented ownership resolution. |
| `RecipeIngredients`, `RecipeSteps` | Child of Recipe | Same-household composite FK. `HouseholdId` is nullable only to preserve children of `Recipes.HouseholdId=0`; those rows are not exposed by tenant filters. Global `Ingredients` relation remains a normal FK. |
| `Dishes`, `MenuPlans`, `FamilyMembers`, `ShoppingLists`, `PlanningShoppingLists`, `IngredientCatalog`, budget/nutrition/settings | Household-owned | Household value is derived by server code from `TenantContext`, not accepted from request bodies. |
| Other tenant children | Child of their tenant parent(s) | Store `HouseholdId` and use composite `(Id, HouseholdId)` FKs for every tenant parent. See the full matrix. |
| Global lookups | Global | `Categories`, `DishCategories`, `IngredientCategories`, `MealTypes`, and base `MenuGenerationRules` remain shared. Per-household rule edits are stored in `HouseholdMenuGenerationRules`. |
| Identity and membership | Account / household access data | `AppUsers` and refresh sessions are account-level. A user can access tenant data only through an active verified membership and token household claim. |

## Import batch semantics

One `SourceImportBatch` belongs to exactly one household. If two households upload the same file, each receives a separate batch. The idempotency key is `(HouseholdId, SourceFile, SourceHash)`. Within one household, repeated uploads resolve to the same batch and do not create duplicate children. Shared file identity can be recorded separately, but batches and their imported rows are never shared across tenants.

The authenticated API is the write path. `HouseholdId` is read from the validated `TenantContext`; it is not accepted from Excel, filename, request body or an untrusted SQL parameter. The Python utility only analyzes the workbook or submits it to the protected endpoint. The legacy direct SQL importer is retired.

Import batch and child data is tenant-owned: `ImportedMenuSchedule`, `ImportedShoppingReferences`, `ImportedWeeklyShoppingItems`, `DishSourceCompositions`, and `IngredientPriceHistory`. The latter's canonical batch link is `SourceBatchId`; `BatchId` was a shadow FK. Composite SQL FKs bind batch, household, and the dish/ingredient where applicable.

## Unknown historical ownership

Unknown batches are not quarantined by 007. The script emits diagnostics and stops before DDL if existing ownership cannot be established. It never uses `0`, current user, file name or recipe names as a placeholder. Child records are not moved or edited. A separate, reviewed archive/quarantine design and a documented operator approval process are still needed if a real database contains unresolved batches; do not implement that by mutating rows in place without a tested preservation path.

The original 007 test database had no historical batches when first migrated, so the unknown-owner preservation scenario has not been exercised against real historical data. Test DB success cannot establish what is present in `FamilyRecipesDB` or any other database.

## Evidence and scope

SQL schema evidence in the current test database is documented in [TENANT_RELATIONSHIP_MATRIX.md](TENANT_RELATIONSHIP_MATRIX.md). The complete matrix lists all 39 current tables, their scope, and the actual tenant constraints. This decision does not authorize a production migration or ownership resolution.
