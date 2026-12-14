import re

path = "database/FamilyRecipes_100_Recipes_Seed.sql"
with open(path, "r", encoding="utf-8") as f:
    content = f.read()

# Fix Categories: remove extra values so it's just INSERT dbo.Categories(Name) VALUES(N'...')
content = re.sub(
    r"INSERT dbo\.Categories\(Name\) VALUES\([^)]+\);",
    lambda m: m.group(0).split(',')[0] + ");",
    content
)

# Fix Ingredients: remove extra values so it's just INSERT dbo.Ingredients(Name) VALUES(N'...')
content = re.sub(
    r"INSERT dbo\.Ingredients\(Name\) VALUES\([^)]+\);",
    lambda m: m.group(0).split(',')[0] + ");",
    content
)

with open(path, "w", encoding="utf-8") as f:
    f.write(content)

print("rebuild_seed executed successfully.")
