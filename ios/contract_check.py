"""Compare real API payloads against the Swift DTO field lists in Models.swift.

Usage: python ios/contract_check.py > ios/contract_check.out
"""
import json
import re
import urllib.error
import urllib.request

BASE = "http://127.0.0.1:5000"
EMAIL = "smoke20261209125309@test.local"
PASSWORD = "SmokeTest123!"


def call(method, path, body=None, token=None):
    data = json.dumps(body).encode() if body is not None else None
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = "Bearer " + token
    req = urllib.request.Request(BASE + path, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=90) as r:
            raw = r.read().decode()
            return r.status, (json.loads(raw) if raw else None)
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode()


# --- DTO key sets parsed from Models.swift -----------------------------------
SWIFT = open("ios/FamilyRecipes/Models.swift", encoding="utf-8").read()


def dto(name):
    m = re.search(r"struct " + name + r"\b[^{]*\{(.*?)\n\}", SWIFT, re.S)
    if not m:
        return set()
    body = m.group(1)
    keys = set()
    for line in body.splitlines():
        line = line.strip()
        if not line.startswith(("let ", "var ")):
            continue
        tok = line.split()[1].split(":")[0].split("=")[0].strip()
        keys.add(tok)
    return keys


def json_keys(obj):
    if isinstance(obj, list):
        obj = obj[0] if obj else {}
    return set(obj.keys()) if isinstance(obj, dict) else set()


def report(label, dto_name, payload):
    expected = dto(dto_name)
    actual = json_keys(payload)
    missing = expected - actual          # DTO wants a field the server never sends
    extra = actual - expected            # server sends a field the DTO ignores
    status = "OK" if not missing else "MISMATCH"
    print(f"[{status}] {label} vs {dto_name}")
    if missing:
        print(f"    DTO-only (would be nil/undecodable): {sorted(missing)}")
    if extra:
        print(f"    server-only (ignored by DTO): {sorted(extra)}")
    return not missing


ok = True
st, auth = call("POST", "/api/auth/login", {"email": EMAIL, "password": PASSWORD})
token = auth["accessToken"]

checks = []

# Account
st, me = call("GET", "/api/auth/me", token=token)
checks.append(report("/api/auth/me", "AccountResponse", me))
if isinstance(me, dict) and me.get("households"):
    checks.append(report("  households[]", "HouseholdChoice", me["households"]))

# Family members
st, fam = call("GET", "/api/family-members", token=token)
checks.append(report("/api/family-members", "FamilyMember", fam))
if isinstance(fam, list) and fam and fam[0].get("portions"):
    checks.append(report("  portions[]", "MemberPortion", fam[0]["portions"]))

# Dishes
st, dishes = call("GET", "/api/dishes", token=token)
checks.append(report("/api/dishes", "Dish", dishes))
ready = [d for d in dishes if d.get("ingredients")] if isinstance(dishes, list) else []
if ready:
    checks.append(report("  ingredients[]", "DishIngredient", ready[0]["ingredients"]))
    if ready[0].get("steps"):
        checks.append(report("  steps[]", "DishStep", ready[0]["steps"]))

# Categories
st, cats = call("GET", "/api/dishes/categories", token=token)
checks.append(report("/api/dishes/categories", "DishCategory", cats))

# Ingredients catalog
st, ing = call("GET", "/api/planning/ingredients", token=token)
checks.append(report("/api/planning/ingredients", "CatalogIngredient", ing))

# Pantry — need a non-empty list, so create one first
st, ing2 = call("GET", "/api/planning/ingredients", token=token)
first_ing = ing2[0] if isinstance(ing2, list) and ing2 else None
if first_ing:
    call("POST", "/api/planning/pantry",
         {"ingredientId": first_ing["id"], "quantity": 2, "unit": first_ing.get("defaultUnit") or "г",
          "expirationDate": None}, token=token)
st, pantry = call("GET", "/api/planning/pantry", token=token)
checks.append(report("/api/planning/pantry", "PantryItem", pantry))
if isinstance(pantry, list) and pantry and pantry[0].get("ingredient"):
    checks.append(report("  ingredient{}", "IngredientRef", pantry[0]["ingredient"]))

# Menu plans
st, plans = call("GET", "/api/menu-plans", token=token)
checks.append(report("/api/menu-plans", "MenuPlanSummary", plans))

# Shopping lists
st, lists = call("GET", "/api/planning/shopping-lists", token=token)
checks.append(report("/api/planning/shopping-lists", "PlanningList", lists))
if isinstance(lists, list) and lists and lists[0].get("items"):
    checks.append(report("  items[]", "PlanningListItem", lists[0]["items"]))

# Settings / budget
st, settings = call("GET", "/api/planning/settings/budget", token=token)
checks.append(report("/api/planning/settings/budget", "PlanningSettings", settings))
st, summary = call("GET", "/api/planning/budget/summary", token=token)
checks.append(report("/api/planning/budget/summary", "BudgetSummary", summary))
if isinstance(summary, dict) and summary.get("categories"):
    checks.append(report("  categories[]", "BudgetCategoryRow", summary["categories"]))

# Imports
st, imports = call("GET", "/api/imports", token=token)
checks.append(report("/api/imports", "ImportHistoryItem", imports))

print("\nRESULT:", "ALL CONTRACTS MATCH" if all(checks) else f"{checks.count(False)} MISMATCH(ES)")
