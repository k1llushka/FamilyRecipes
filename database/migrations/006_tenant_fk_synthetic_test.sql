-- Run only in FamilyRecipes_TenantTests_FK after independently verifying DB_NAME().
IF DB_NAME()<>N'FamilyRecipes_TenantTests_FK' THROW 52030,'Wrong database: synthetic FK test only.',1;
SET XACT_ABORT ON;
IF OBJECT_ID(N'dbo.Households',N'U') IS NULL THROW 52031,'Households schema is missing.',1;
-- This script is a fixture helper, not the production migration. It expects schema from 001-005.
IF EXISTS(SELECT 1 FROM dbo.Recipes WHERE HouseholdId=0) THROW 52032,'Fixture DB contains unresolved legacy rows.',1;
