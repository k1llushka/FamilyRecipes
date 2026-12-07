# Tenant schema migration plan and verified test status

## Scope and safety boundary

This plan is implemented and repeat-checked only on SQL Server `DESKTOP-V3GVIBO\SQLEXPRESS`, database `FamilyRecipes_TenantTests_FK`. Scripts 007–009 contain their own `DB_NAME()` guard and must not be treated as production migration packages. The production database and historical production ownership have not been audited during the final check. No owner is inferred from a filename, date, recipe or current user.

## Migration 007 — import ownership

| Table | Change and verified behavior |
|---|---|
| SourceImportBatches | Add non-null `HouseholdId` only when ownership is known; FK to Households; alternate key `(Id, HouseholdId)`; unique `(HouseholdId, SourceFile, SourceHash)`; owner immutability trigger. Unknown existing owners stop migration before mutation. |
| ImportedMenuSchedule | Add `HouseholdId`, populate only from its already-owned batch, non-null, composite FK `(BatchId, HouseholdId)`. |
| ImportedShoppingReferences | Same batch-derived ownership and composite FK. |
| ImportedWeeklyShoppingItems | Same batch-derived ownership and composite FK. |
| DishSourceCompositions | Batch-derived household; composite FK to same-household batch and dish. |
| IngredientPriceHistory | Batch-derived household; `SourceBatchId` is canonical. Before removing legacy EF shadow `BatchId`, script reports and stops if any value exists; verified test DB had no value. Composite FKs to batch and `IngredientCatalog`. |

007 creates required candidate keys/indexes and keeps the operation transactional. Synthetic checks previously verified repeated execution, independent household file identity, cross-tenant rejection, immutable ownership and rollback. On 2026-12-05, the script was reapplied successfully on the test database.

## Migration 008 — remaining tenant relationships

Columns are added to `DishIngredients`, `DishSteps`, `FamilyMemberPortions`, `FamilyMemberDishPortions`, `MenuEntries`, `MenuEntryMemberPortions`, `PlanningShoppingListItems`, `ShoppingItems`, `RecipeIngredients`, and `RecipeSteps`. For known rows, ownership is inherited only from the referenced tenant parent. Existing links are checked before DDL and cross-household pairs abort the transaction.

Candidate keys are added to tenant parents (`FamilyMembers`, `MenuPlans`, `PlanningShoppingLists`, `Recipes`, `ShoppingLists`, `MenuEntries`). Composite FKs cover every tenant-dependent edge in the matrix, including `DishIngredients → Dishes/IngredientCatalog`, `MenuEntries → MenuPlans/Dishes`, `ShoppingItems → ShoppingLists`, and optional `PlanningShoppingLists → MenuPlans`. Global lookup FKs stay ordinary.

The two `Recipes` rows with `HouseholdId=0` remain unresolved: they are not assigned or modified. Their `RecipeIngredients` and `RecipeSteps` rows keep nullable `HouseholdId` and remain tenant-filtered out. 008 was reapplied successfully on 2026-12-05; its result set reports enabled/trusted composite FKs.

## Migration 009 — per-household settings

Creates `HouseholdMenuGenerationRules` as tenant overrides over global `MenuGenerationRules`, adds `HouseholdId` to `AppSettings`, scopes AppSettings uniqueness by `(HouseholdId, Key)`, and enforces one budget/nutrition row per household. It fails closed on unresolved settings rows rather than assigning an owner. The SQL test fixture reapplies 009 twice and checks its SQL postconditions.

## EF Core alignment

`FamilyRecipesContext` configures composite alternate keys and tenant FKs for the relationships listed in the matrix, tenant query filters, owner immutability checks, and the canonical `IngredientPriceHistory.SourceBatchId`. Per-household AppSettings and menu rule overrides are represented in the EF model. This repository uses versioned SQL scripts as the current schema migration mechanism; no EF migrations project is configured.

## Preconditions before any production migration

1. Take and verify a restorable production backup; rehearse restore to a separate database.
2. Capture the actual server/database identity and read-only table, column, row, FK, index, orphan and cross-tenant reports for every production database.
3. Review all production rows in SourceImportBatches, IngredientPriceHistory and child tables; identify unknown batch owners and non-null `BatchId` values. Never infer or auto-assign ownership.
4. Preserve the two `HouseholdId=0` legacy recipes and all children. Do not use the test-only 007–009 scripts as production artifacts.
5. Prepare a separately reviewed production deployment script with an explicit preservation/quarantine decision for unresolved data, operational rollback plan and maintenance window.
6. Run negative SQL tests and API integration tests against a restored production-like copy, then manually inspect the before/after row counts and trusted FK metadata.

Until those preconditions are met, schema changes on production are not approved by these test results.
