import re

path = "database/FamilyRecipes_100_Recipes_Seed.sql"
with open(path, "r", encoding="utf-8") as f:
    content = f.read()

# Add default constraints for HouseholdId and CreatedAt at the start of transaction
constraints_sql = """BEGIN TRY
 BEGIN TRANSACTION;

 -- Ensure default constraints for seeding tenant columns and timestamps
 IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_Recipes_HouseholdId')
  ALTER TABLE dbo.Recipes ADD CONSTRAINT DF_Recipes_HouseholdId DEFAULT (1) FOR HouseholdId;
 IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_Recipes_CreatedAt')
  ALTER TABLE dbo.Recipes ADD CONSTRAINT DF_Recipes_CreatedAt DEFAULT (SYSUTCDATETIME()) FOR CreatedAt;
 IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_RecipeIngredients_HouseholdId')
  ALTER TABLE dbo.RecipeIngredients ADD CONSTRAINT DF_RecipeIngredients_HouseholdId DEFAULT (1) FOR HouseholdId;
 IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_RecipeSteps_HouseholdId')
  ALTER TABLE dbo.RecipeSteps ADD CONSTRAINT DF_RecipeSteps_HouseholdId DEFAULT (1) FOR HouseholdId;
"""

# Reset file to clean state or replace constraint block
with open(path, "w", encoding="utf-8") as f:
    # Let's restore git changes first or run regenerate_seed.py then apply
    pass
