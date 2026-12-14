import re

path = "database/FamilyRecipes_100_Recipes_Seed.sql"
with open(path, "r", encoding="utf-8") as f:
    content = f.read()

# Fix Categories and Ingredients INSERTs that got messed up with ,1,1
content = re.sub(r"VALUES\(N'([^']+)',1,1\);", r"VALUES(N'\1');", content)

# Ensure Categories lookup uses CategoryID
content = content.replace("(SELECT Id FROM dbo.Categories", "(SELECT CategoryID FROM dbo.Categories")

# Ensure Ingredients lookup uses IngredientID
content = content.replace("i.Id", "i.IngredientID")

# Ensure RecipeSteps columns
content = content.replace("INSERT dbo.RecipeSteps(RecipeId,[Order],Instruction)", "INSERT dbo.RecipeSteps(RecipeId,StepNumber,StepText,HouseholdId)")
content = content.replace("s.[Order]=", "s.StepNumber=")

# Fix RecipeSteps SELECT statements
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

# Fix Recipes INSERT columns
content = content.replace(
    "INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes)",
    "INSERT dbo.Recipes(Name,Description,CategoryId,CookMinutes,Servings,Difficulty,Notes,HouseholdId)"
)

# Fix Recipes VALUES: ensure they end with ,1) before semicolon
def fix_recipe_values(m):
    val_body = m.group(1)
    if not val_body.strip().endswith(",1"):
        return f"VALUES({val_body},1);"
    return m.group(0)

content = re.sub(r"VALUES\(([^)]+)\);", fix_recipe_values, content)

# Fix RecipeIngredients INSERT columns
content = content.replace(
    "INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note)",
    "INSERT dbo.RecipeIngredients(RecipeId,IngredientId,Quantity,Unit,Note,HouseholdId)"
)

# Fix RecipeIngredients SELECT statements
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

print("fix_seed_v2 executed successfully.")
