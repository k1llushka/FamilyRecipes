import re

path = "database/FamilyRecipes_100_Recipes_Seed.sql"
with open(path, "r", encoding="utf-8") as f:
    content = f.read()

def fix_recipes(m):
    insert_cols = m.group(1)
    values_body = m.group(2)
    if not values_body.strip().endswith(",1") and not values_body.strip().endswith(", 1"):
        return f"INSERT dbo.Recipes({insert_cols})\n  VALUES({values_body},1);"
    return m.group(0)

content = re.sub(
    r"INSERT dbo\.Recipes\(([^)]+)\)\s*\n\s*VALUES\(([^)]+)\);",
    fix_recipes,
    content
)

with open(path, "w", encoding="utf-8") as f:
    f.write(content)

print("fix_recipes_seed executed successfully.")
