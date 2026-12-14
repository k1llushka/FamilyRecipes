import re

path = "database/FamilyRecipes_100_Recipes_Seed.sql"
with open(path, "r", encoding="utf-8") as f:
    content = f.read()

# 1. Fix Categories lookup: Id -> CategoryID
content = content.replace("(SELECT Id FROM dbo.Categories", "(SELECT CategoryID FROM dbo.Categories")

# 2. Fix Ingredients lookup: i.Id -> i.IngredientID (only when referring to Ingredients table)
# In RecipeIngredients select: SELECT r.Id,i.Id,... -> SELECT r.Id,i.IngredientID,...
content = content.replace("i.Id", "i.IngredientID")

# 3. Fix RecipeSteps insert: [Order] -> StepNumber, Instruction -> StepText, add HouseholdId
content = content.replace(
    "INSERT dbo.RecipeSteps(RecipeId,[Order],Instruction)",
    "INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText,HouseholdId)"
)
content = content.replace("s.[Order]=", "s.StepNumber=")

# Fix RecipeSteps SELECT statements:
# SELECT Id,1,N'...' FROM dbo.Recipes WHERE Name=N'...'
def fix_step(m):
    num = m.group(1)
    text = m.group(2)
    name = m.group(3)
    return f"SELECT Id,{num},N'{text}',1 FROM dbo.Recipes WHERE Name=N'{name}'"

content = re.sub(
    r"SELECT Id,(\d+),N'([^']+)' FROM dbo.Recipes WHERE Name=N'([^']+)'",
    fix_step,
    content
)

# 4. Fix Recipes INSERT: add HouseholdId column and add ,1 to VALUES
content = content.replace(
    "INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)",
    "INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes,HouseholdId)"
)

# Add ,1 before the closing parenthesis of VALUES for Recipes
def fix_recipe_val(m):
    val = m.group(1)
    return f"VALUES({val},1)"

# Match VALUES(...) right before recipes insert check
content = re.sub(
    r"VALUES\(([^)]+)\);\s*\n\s*IF NOT EXISTS",
    lambda m: f"VALUES({m.group(1)},1);\n IF NOT EXISTS",
    content
)

# 5. Fix RecipeIngredients INSERT: add HouseholdId column
content = content.replace(
    "INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)",
    "INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note,HouseholdId)"
)

# Fix RecipeIngredients SELECT statements:
# SELECT r.Id,i.IngredientID,4,N'шт',N'Основной ингредиент' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'...' AND i.Name=N'...'
def fix_ri(m):
    q = m.group(1)
    unit = m.group(2)
    note = m.group(3)
    rname = m.group(4)
    iname = m.group(5)
    return f"SELECT r.Id,i.IngredientID,{q},N'{unit}',N'{note}',1 FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r.Name=N'{rname}' AND i.Name=N'{iname}'"

content = re.sub(
    r"SELECT r\.Id,i\.IngredientID,([0-9.]+),N'([^']*)',N'([^']*)' FROM dbo.Recipes r CROSS JOIN dbo.Ingredients i WHERE r\.Name=N'([^']+)' AND i\.Name=N'([^']+)'",
    fix_ri,
    content
)

with open(path, "w", encoding="utf-8") as f:
    f.write(content)

print("Regenerated FamilyRecipes_100_Recipes_Seed.sql successfully.")
