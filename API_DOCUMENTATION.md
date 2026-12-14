# FamilyRecipes API

Base URL is configured by each client. JSON uses camelCase and dates use ISO `yyyy-MM-dd`. Except for the account-entry routes, controllers require a valid JWT and an active household membership. `HouseholdId` is taken from the validated token and `TenantContext`; clients must not submit it as an ownership field. Responses for resources outside the active tenant are filtered or returned as not found.

## Authentication and households

- `POST /api/auth/register` — `{email,password,displayName,householdName}`; creates an account and its initial household.
- `POST /api/auth/login` — `{email,password}`.
- `POST /api/auth/refresh` — `{refreshToken,householdId?}`; an optional household is accepted only after server-side membership validation.
- `POST /api/auth/logout` — authenticated `{refreshToken,householdId?}`; revokes the refresh session.
- `GET /api/auth/me` — account and memberships for the authenticated user.
- `GET/POST /api/households`, invite/membership routes — household management, subject to the role checks in `HouseholdsController`.

Login/register/refresh return `{accessToken,refreshToken,expiresAt,householdId,role}`. Access tokens are short-lived; clients refresh and rotate them after `401`. Refresh tokens are stored hashed by the API. Do not log bearer or refresh tokens.

## Excel import

- `POST /api/imports/excel` — authenticated `multipart/form-data`, field name `file`, `.xlsx` only, max 15 MB. Returns `201` on a new batch and `200` for an already-imported file.
- `GET /api/imports` — list batches visible to the current household.
- `GET /api/imports/{id}` — batch and imported rows visible to the current household; another household's batch is not returned.

The API obtains the tenant only from the authenticated `TenantContext`. Batch idempotency is `(HouseholdId, SourceFile, SourceHash)`. Each upload runs in a transaction under an application lock; batch and child rows roll back together. A second household importing identical bytes gets a separate batch. The Python tool may analyze an `.xlsx` or upload it with an access token, but never writes SQL. The August 2026 SQL importer is retired.

## Family and dishes

- `GET/POST /api/family-members`, `PUT/DELETE /api/family-members/{id}`, `PATCH /api/family-members/{id}/active`.
- `PUT/DELETE /api/family-members/{id}/dish-portions/{dishId}` — an individual dish portion.
- `GET /api/dishes/categories`, `GET /api/dishes?categoryId=...`, `POST /api/dishes`, `PUT /api/dishes/{id}/recipe`, `PUT /api/dishes/{id}/status`.
- `GET /api/planning/ingredients` and `GET /api/planning/ingredients/categories`.
- `PUT /api/planning/ingredients/{id}/price` — user-entered price and price unit; unknown current prices remain unknown.

Global legacy `Ingredients` remain distinct from tenant-specific `IngredientCatalog`. Recipe children inherit their Recipe household; the two unresolved `HouseholdId=0` legacy recipe rows and their child data are not assigned or changed by these documents.

## Menu planning

- `GET /api/menu/rules`, `PUT /api/menu/rules/{mealTypeId}` — effective global defaults with household-specific overrides.
- `POST /api/menu/generate` — `{startDate,endDate}`; preview only, no save.
- `GET /api/menu-plans?from=...&to=...`, `POST /api/menu-plans` — save after preview/revalidation.
- `POST /api/menu-plans/{planId}/regenerate` — transactionally regenerate unlocked entries while retaining locked cooking batches.
- `POST /api/menu-plans/{planId}/entries/{entryId}/replace`, `PATCH /api/menu-plans/{planId}/entries/{entryId}/lock`.
- `GET /api/menu-plans/{planId}/nutrition?from=...&to=...`.

Generation excludes incomplete dishes and validates configured batch durations and monthly occurrence limits. Insufficient candidates return `409`; the server does not silently ignore a limit. Nutrition stays incomplete when source values are unknown.

## Pantry, shopping and budget

- `GET/POST /api/planning/pantry`, `PUT/DELETE /api/planning/pantry/{id}`.
- `GET/POST /api/planning/shopping-lists`; create from a confirmed menu.
- `PATCH /api/planning/shopping-lists/items/{id}`, `DELETE /api/planning/shopping-lists/items/{id}`.
- `POST /api/planning/shopping-lists/{id}/recalculate` — recalculate against household pantry.
- `GET /api/planning/shopping-lists/{id}/copy-text?onlyNeeded=true`.
- `GET/PUT /api/planning/settings/budget`, `GET /api/planning/budget/summary?from=...&to=...`.
- `GET/PUT /api/planning/settings/nutrition`.

The purchase amount is `max(0, required - available)` after supported same-dimension conversions. Mass, volume and count are not mixed without an explicit conversion. Prices are household-entered; unknown prices do not become invented estimates.

## Error and documentation behavior

Validation errors use `400`; unauthenticated protected requests use `401`; authorization failures use `403`; missing or tenant-hidden resources may return `404`; menu insufficiency returns `409`. Swagger is available only in Development. Tenant SQL schema details and test results are in `TENANT_RELATIONSHIP_MATRIX.md` and `TENANT_SECURITY_TEST_REPORT.md`.
