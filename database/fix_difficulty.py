import re

path = "database/FamilyRecipes_100_Recipes_Seed.sql"
with open(path, "r", encoding="utf-8") as f:
    content = f.read()

content = content.replace("N'Легко'", "N'Лёгкая'")
content = content.replace("N'Средне'", "N'Средняя'")
content = content.replace("N'Сложно'", "N'Сложная'")

with open(path, "w", encoding="utf-8") as f:
    f.write(content)

print("Fixed difficulty values in FamilyRecipes_100_Recipes_Seed.sql")
