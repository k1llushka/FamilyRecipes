"""Apply migration 012 to the isolated SQL test database.

Migration 012 hard-codes `USE FamilyRecipesDB;` because it ships against the
production database. The xUnit fixtures run against FamilyRecipes_TenantTests_FK,
whose EF model also expects PlanningShoppingListItems.IsManual, so the same DDL has
to reach the test database. This script rewrites only the USE line and runs it.
"""
import io
import os
import re
import subprocess

SOURCE = "database/migrations/012_tenant_ingredient_name_and_manual_items.sql"
TARGET_DB = "FamilyRecipes_TenantTests_FK"
GENERATED = "database/migrations/.012_test_db.generated.sql"

with io.open(SOURCE, encoding="utf-8-sig") as handle:
    sql = handle.read()

patched, count = re.subn(r"^USE\s+FamilyRecipesDB;", f"USE {TARGET_DB};", sql, count=1, flags=re.M)
if count != 1:
    raise SystemExit("could not locate the USE statement")

with io.open(GENERATED, "w", encoding="utf-8-sig", newline="\r\n") as handle:
    handle.write(patched)

result = subprocess.run(
    ["sqlcmd", "-S", "localhost", "-E", "-b", "-i", GENERATED],
    capture_output=True,
    text=True,
    encoding="utf-8",
    errors="replace",
)
print(result.stdout)
print(result.stderr)
print("EXIT", result.returncode)
os.remove(GENERATED)
