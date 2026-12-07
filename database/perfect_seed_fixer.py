import re

path = "database/FamilyRecipes_100_Recipes_Seed.sql"

# Let's read the git version or clean version of FamilyRecipes_100_Recipes_Seed.sql
# Since we don't have git repo, let's write a python script that fixes the file from scratch or apply precise string replacements.
with open(path, "r", encoding="utf-8") as f:
    content = f.read()

# Clean up any previous accidental insertions of ,1,1 or HouseholdId
content = re.sub(r"VALUES\(N'([^']+)',\s*\d+\s*,\s*\d+\s*\);", r"VALUES(N'\1');", content)
content = content.replace("INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes,HouseholdId)", "INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)")
content = content.replace("INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note,HouseholdId)", "INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)")
content = content.replace("INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText,HouseholdId)", "INSERT dbo.RecipeSteps(RecipeId,[Order],Instruction)")

# 1. Categories Id -> CategoryID
content = content.replace("(SELECT Id FROM dbo.Categories", "(SELECT CategoryID FROM dbo.Categories")

# 2. Ingredients i.Id -> i.IngredientID
content = content.replace("i.Id", "i.IngredientID")

# 3. RecipeSteps Order -> StepNumber, Instruction -> StepText
content = content.replace("INSERT dbo.RecipeSteps(RecipeId,[Order],Instruction)", "INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText)")
content = content.replace("s.[Order]=", "s.StepNumber=")

# Fix RecipeSteps SELECT statements
def fix_step(m):
    num = m.group(1)
    text = m.group(2)
    name = m.group(3)
    return f"SELECT Id,{num},N'{text}' FROM dbo.Recipes WHERE Name=N'{name}'"

content = re.sub(
    r"SELECT Id,(\d+),N'([^']+)',1 FROM dbo.Recipes WHERE Name=N'([^']+)'",
    fix_step,
    content
)
content = re.sub(
    r"SELECT Id,(\d+),N'([^']+)' FROM dbo.Recipes WHERE Name=N'([^']+)'",
    fix_step,
    content
)

# Fix RecipeIngredients SELECT statements
def fix_ri(m):
    q = m.group(1)
    unit = m.group(2)
    note = m.group(3)
    rname = m.group(4)
    iname = m.group(5)
    return f"SELECT r.Id,i.IngredientID,{q},N'{unit}',N'{note}' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'{rname}' AND i.Name=N'{iname}'"

content = re.sub(
    r"SELECT r\.Id,i\.IngredientID,([0-9.]+),N'([^']*)',N'([^']*)',1 FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r\.Name=N'([^']+)' AND i\.Name=N'([^']+)'",
    fix_ri,
    content
)
content = re.sub(
    r"SELECT r\.Id,i\.IngredientID,([0-9.]+),N'([^']*)',N'([^']*)' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r\.Name=N'([^']+)' AND i\.Name=N'([^']+)'",
    fix_ri,
    content
)

# 4. Add default constraints at the start of transaction for HouseholdId and CreatedAt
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

content = content.replace("BEGIN TRY\n BEGIN TRANSACTION;", constraints_sql)

with open(path, "w", encoding="utf-8") as f:
    f.write(content)

print("perfect_seed_fixer executed successfully.")
