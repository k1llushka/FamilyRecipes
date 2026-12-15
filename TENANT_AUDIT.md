# Аудит tenant-изоляции (Этап 5.1.1)

Пользовательскими являются `FamilyMembers`, `Dishes`, `IngredientCatalog`, `MenuPlans`, `PantryItems`, `PlanningShoppingLists`, `BudgetSettings`, `NutritionSettings`, `Recipes`, `ShoppingLists` и `AppSettings`. Их `HouseholdId` фильтруется `TenantContext`; записи с `0` или `NULL` не совпадают с JWT-домохозяйством и недоступны обычным пользователям. Составы блюд, позиции меню и покупок следуют за родительской записью и не являются самостоятельными tenant-контекстами.

Справочники `MealTypes`, `DishCategories`, `IngredientCategories` являются глобальными; импортные таблицы и история цен относятся к служебным данным и не выдаются пользовательскими endpoint без родительской проверки.

`0051_legacy_tenant_audit.sql` остаётся read-only и теперь выводит проблемные идентификаторы и orphan-проверки. `0052_transfer_legacy_tenant.sql` требует идентификатор активного Owner, явное подтверждение, preview-режим и журнал операции; перенос автоматически не выполнялся.

`006_tenant_foreign_keys.sql` выполняет полный preflight по root-таблицам и только затем идемпотентно добавляет FK с NO ACTION. При NULL/0/отсутствующем household миграция останавливается до DDL.

Административный перенос не доступен обычным API Owner/Member. До назначения владельца legacy-данные не читаются через tenant-фильтры и не должны использоваться в меню или покупках.
