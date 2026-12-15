"""Strict DTO contract check: only NON-optional stored properties must be present.

A missing optional property decodes to nil (Swift synthesises decodeIfPresent),
so only required properties can break decoding at runtime.
"""
import json
import re
import urllib.error
import urllib.request

BASE = "http://127.0.0.1:5000"
EMAIL = "smoke20261209125309@test.local"
PASSWORD = "SmokeTest123!"
SWIFT = open("ios/FamilyRecipes/Models.swift", encoding="utf-8").read()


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


def dto_fields(name):
    """Return {json_key: is_optional} for stored properties, honouring CodingKeys."""
    m = re.search(r"struct " + name + r"\b[^{]*\{(.*?)\n\}", SWIFT, re.S)
    if not m:
        return {}
    body = m.group(1)

    # CodingKeys mapping: swiftName -> jsonName
    mapping = {}
    ck = re.search(r"enum CodingKeys[^{]*\{(.*?)\}", body, re.S)
    if ck:
        for line in ck.group(1).splitlines():
            line = line.strip().rstrip(",")
            if not line or line.startswith("//"):
                continue
            if "=" in line:
                swift_name, json_name = line.split("=", 1)
                mapping[swift_name.strip()] = json_name.strip().strip('"')
            else:
                mapping[line.strip()] = line.strip()

    fields = {}
    for line in body.splitlines():
        s = line.strip()
        if not s.startswith(("let ", "var ")):
            continue
        if "{" in s:            # computed property -> not decoded
            continue
        decl = s[4:]
        name_part, _, type_part = decl.partition(":")
        swift_name = name_part.split("=")[0].strip()
        type_text = type_part.strip()
        optional = type_text.endswith("?") or "=" in decl
        json_name = mapping.get(swift_name, swift_name)
        fields[json_name] = optional
    return fields


def first(payload):
    if isinstance(payload, list):
        return payload[0] if payload else None
    return payload


issues = []


def check(label, dto_name, payload):
    obj = first(payload)
    if not isinstance(obj, dict):
        print(f"[SKIP] {label} vs {dto_name}: payload empty or not an object")
        return
    fields = dto_fields(dto_name)
    required = {k for k, opt in fields.items() if not opt}
    present = set(obj.keys())
    missing = sorted(required - present)
    extra = sorted(present - set(fields))
    if missing:
        issues.append((label, dto_name, missing))
        print(f"[FAIL] {label} vs {dto_name}: missing required {missing}")
    else:
        print(f"[ OK ] {label} vs {dto_name}  ({len(required)} required fields present)")
    if extra:
        print(f"       extra keys ignored by DTO: {extra}")


st, auth = call("POST", "/api/auth/login", {"email": EMAIL, "password": PASSWORD})
token = auth["accessToken"]

st, me = call("GET", "/api/auth/me", token=token)
check("/api/auth/me", "AccountResponse", me)
check("  households[]", "HouseholdChoice", me.get("households"))

st, fam = call("GET", "/api/family-members", token=token)
check("/api/family-members", "FamilyMember", fam)
if isinstance(fam, list):
    for member in fam:
        if member.get("portions"):
            check("  portions[]", "MemberPortion", member["portions"])
            break

st, dishes = call("GET", "/api/dishes", token=token)
check("/api/dishes", "Dish", dishes)
full = [d for d in dishes if d.get("ingredients") and d.get("steps")] if isinstance(dishes, list) else []
if full:
    check("  ingredients[]", "DishIngredient", full[0]["ingredients"])
    check("  steps[]", "DishStep", full[0]["steps"])

st, cats = call("GET", "/api/dishes/categories", token=token)
check("/api/dishes/categories", "DishCategory", cats)

st, ing = call("GET", "/api/planning/ingredients", token=token)
check("/api/planning/ingredients", "CatalogIngredient", ing)

st, pantry = call("GET", "/api/planning/pantry", token=token)
check("/api/planning/pantry", "PantryItem", pantry)
if isinstance(pantry, list) and pantry:
    check("  ingredient{}", "IngredientRef", pantry[0].get("ingredient"))

st, plans = call("GET", "/api/menu-plans", token=token)
check("/api/menu-plans", "MenuPlanSummary", plans)
if isinstance(plans, list) and plans:
    st, detail = call("GET", f"/api/menu-plans/{plans[0]['id']}", token=token)
    check("/api/menu-plans/{id}", "MenuPlanDetail", detail)
    if isinstance(detail, dict) and detail.get("entries"):
        check("  entries[]", "PlannedDish", detail["entries"])

# Build a shopping list so the payload is non-empty
import datetime
start = datetime.date.today() + datetime.timedelta(days=1)
end = start + datetime.timedelta(days=2)
st, plan = call("POST", "/api/menu-plans",
                {"name": "Контракт-план", "startDate": start.isoformat(), "endDate": end.isoformat()}, token=token)
plan_id = plan.get("id") if isinstance(plan, dict) else None
if plan_id:
    st, prev = call("GET", f"/api/planning/shopping-lists/preview?menuPlanId={plan_id}&from={start.isoformat()}&to={end.isoformat()}", token=token)
    check("shopping-lists/preview", "ShoppingPreview", prev)
    if isinstance(prev, dict) and prev.get("items"):
        check("  items[]", "ShoppingPreviewItem", prev["items"])

    st, lst = call("POST", "/api/planning/shopping-lists",
                   {"name": "Контракт-покупки", "startDate": start.isoformat(), "endDate": end.isoformat(),
                    "menuPlanId": plan_id}, token=token)
    list_id = lst.get("id") if isinstance(lst, dict) else None
    st, lists = call("GET", "/api/planning/shopping-lists", token=token)
    check("/api/planning/shopping-lists", "PlanningList", lists)
    if isinstance(lists, list):
        target = next((x for x in lists if x.get("id") == list_id), lists[0] if lists else None)
        if target and target.get("items"):
            check("  items[]", "PlanningListItem", target["items"])
    if list_id:
        call("DELETE", f"/api/planning/shopping-lists/{list_id}", token=token)
    call("DELETE", f"/api/menu-plans/{plan_id}", token=token)

st, budget = call("GET", "/api/planning/settings/budget", token=token)
check("settings/budget", "PlanningSettings", budget)
st, nutrition = call("GET", "/api/planning/settings/nutrition", token=token)
check("settings/nutrition", "PlanningSettings", nutrition)

st, summary = call("GET", "/api/planning/budget/summary", token=token)
check("/api/planning/budget/summary", "BudgetSummary", summary)
if isinstance(summary, dict) and summary.get("categories"):
    check("  categories[]", "BudgetCategoryRow", summary["categories"])

# Nutrition lives under a plan: /api/menu-plans/{planId}/nutrition
st, plans2 = call("GET", "/api/menu-plans", token=token)
if isinstance(plans2, list) and plans2:
    st, nutrition_sum = call("GET", f"/api/menu-plans/{plans2[0]['id']}/nutrition", token=token)
    check("/api/menu-plans/{id}/nutrition", "NutritionSummary", nutrition_sum)
    if isinstance(nutrition_sum, dict) and nutrition_sum.get("days"):
        check("  days[]", "NutritionDay", nutrition_sum["days"])
        if nutrition_sum["days"][0].get("meals"):
            check("  meals[]", "NutritionMeal", nutrition_sum["days"][0]["meals"])

st, imports = call("GET", "/api/imports", token=token)
check("/api/imports", "ImportHistoryItem", imports)

print("\nRESULT:", "ALL REQUIRED CONTRACTS MATCH" if not issues else f"{len(issues)} BREAKING MISMATCH(ES)")
for label, dto_name, missing in issues:
    print(f"  - {label} ({dto_name}): {missing}")
