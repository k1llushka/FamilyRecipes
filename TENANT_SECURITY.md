# Tenant security model

## Request identity

Protected endpoints require JWT authentication and an active household membership. `TenantContext` uses the validated `household_id` claim, and the active-household filter verifies membership. Request DTOs do not choose the tenant. Refresh may request a household only when the server confirms the user's membership and issues a new token.

## Application and database enforcement

EF Core applies household query filters, stamps tenant ownership from the request context, and rejects changes to existing ownership. SQL Server adds composite keys and composite FKs for tenant-dependent relationships so a direct SQL write cannot connect rows from different households. Global dictionaries (`Ingredients`, categories, meal types and default menu rules) are intentionally shared. `HouseholdMenuGenerationRules`, AppSettings, prices and pantry data are scoped.

In the verified `FamilyRecipes_TenantTests_FK` schema, 007 protects the import subgraph; 008 protects the remaining tenant child relations; 009 scopes application settings and menu rule overrides. Current metadata reports 39 tables and 49 enabled, trusted FKs. See [TENANT_RELATIONSHIP_MATRIX.md](TENANT_RELATIONSHIP_MATRIX.md).

## Import security

Excel writes are accepted only at authenticated `POST /api/imports/excel`. The API computes content hash and obtains household from `TenantContext`; the idempotency key includes household. Import rows and batch are saved in a transaction using an application lock. Tests cover two-household same-file imports, repeat requests, unauthenticated/foreign access, client-supplied tenant values, parallel uploads and rollback. The Python script does not connect to SQL Server. The old direct SQL import is retired and fails closed.

## Legacy and deployment limits

The two `Recipes` rows with `HouseholdId=0` and all related rows are unresolved legacy data. Migration 008 retains them and their recipe children with null child tenant so ordinary tenant filters do not expose them. No owner is inferred. The current test-only 007 script stops when an existing batch has no proven owner; it does not create a quarantine archive. Unknown real legacy batches require a separate preservation design before production conversion.

The final check did not open `FamilyRecipesDB` and did not inspect the legacy recipes in another database. Scripts 007–009 are guarded to the test database and are not production deployment scripts. Production needs a read-only audit, backup/restore rehearsal, separately reviewed migration, monitoring and independent security review. Do not infer production safety from a successful build or test schema.

## Client session storage

Android stores encrypted session data using Android Keystore-backed AES-GCM and attaches bearer tokens. iOS stores credentials in Keychain and uses URLSession with refresh on 401. The iOS source was not compiled in the Windows check, so its runtime/security behavior is not release-verified.
