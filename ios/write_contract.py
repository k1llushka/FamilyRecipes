"""Verify the EXACT write routes/methods the iOS client uses."""
import datetime
import json
import urllib.error
import urllib.request

BASE = "http://127.0.0.1:5000"
EMAIL = "smoke20261209125309@test.local"
PASSWORD = "SmokeTest123!"


def call(method, path, body=None, token=None, raw_text=False):
    data = json.dumps(body).encode() if body is not None else None
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = "Bearer " + token
    req = urllib.request.Request(BASE + path, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=90) as r:
            raw = r.read().decode()
            if raw_text:
                return r.status, raw
            return r.status, (json.loads(raw) if raw else None)
    except urllib.error.HTTPError as e:
        raw = e.read().decode()
        if raw_text:
            return e.code, raw
        try:
            return e.code, json.loads(raw)
        except Exception:
            return e.code, raw


results = []


def check(name, ok, detail=""):
    results.append((name, ok))
    print(("PASS " if ok else "FAIL ") + name + (" :: " + str(detail)[:250] if detail else ""))


st, auth = call("POST", "/api/auth/login", {"email": EMAIL, "password": PASSWORD})
token = auth["accessToken"]

# ---- Family member: POST / PUT / PATCH active (raw bool) / DELETE
meal_types = ["Breakfast", "Lunch", "Dinner"]
body = {"name": "Контракт Тест", "portions": [{"mealType": m, "grams": 250} for m in meal_types]}
st, member = call("POST", "/api/family-members", body, token=token)
check("POST /api/family-members", st in (200, 201), (st, member))
mid = member.get("id") if isinstance(member, dict) else None
if mid:
    st, _ = call("PUT", f"/api/family-members/{mid}", body, token=token)
    check("PUT /api/family-members/{id}", st in (200, 204), st)
    st, _ = call("PATCH", f"/api/family-members/{mid}/active", False, token=token)  # raw bool, as iOS sends
    check("PATCH /api/family-members/{id}/active (raw bool body)", st in (200, 204), st)
    st, _ = call("DELETE", f"/api/family-members/{mid}", token=token)
    check("DELETE /api/family-members/{id}", st in (200, 204), st)

# ---- Dish: POST / PUT {id}/recipe / PUT {id}/status (raw string) / DELETE
st, cats = call("GET", "/api/dishes/categories", token=token)
cat_id = cats[0]["id"]
body = {
    "name": "Контрактное блюдо", "categoryId": cat_id, "description": "тест",
    "cookingTime": 20, "defaultPortionGrams": 200, "source": "manual",
    "ingredients": [{"name": "Молоко", "quantity": 100, "unit": "мл"},
                    {"name": "Мука", "quantity": 50, "unit": "г"}],
    "steps": ["Смешать", "Приготовить"], "status": "Ready",
    "caloriesPer100Grams": 120, "proteinPer100Grams": 5,
    "fatPer100Grams": 3, "carbohydratesPer100Grams": 15,
}
st, dish = call("POST", "/api/dishes", body, token=token)
check("POST /api/dishes", st in (200, 201), (st, dish))
did = dish.get("id") if isinstance(dish, dict) else None
if did:
    st, _ = call("PUT", f"/api/dishes/{did}/recipe", body, token=token)
    check("PUT /api/dishes/{id}/recipe", st in (200, 204), st)
    st, _ = call("PUT", f"/api/dishes/{did}/status", "NeedsCompletion", token=token)  # raw string
    check("PUT /api/dishes/{id}/status (raw string body)", st in (200, 204), st)
    st, _ = call("PUT", f"/api/dishes/{did}/status", "Ready", token=token)
    check("PUT /api/dishes/{id}/status -> Ready", st in (200, 204), st)
    st, _ = call("DELETE", f"/api/dishes/{did}", token=token)
    check("DELETE /api/dishes/{id}", st in (200, 204), st)

# ---- Menu entries: PATCH lock (raw bool), POST replace
start = datetime.date.today() + datetime.timedelta(days=1)
end = start + datetime.timedelta(days=2)
st, plan = call("POST", "/api/menu-plans",
                {"name": "Контракт-план 3", "startDate": start.isoformat(), "endDate": end.isoformat()}, token=token)
pid = plan.get("id") if isinstance(plan, dict) else None
if pid:
    st, detail = call("GET", f"/api/menu-plans/{pid}", token=token)
    entries = detail.get("entries") if isinstance(detail, dict) else []
    if entries:
        eid = entries[0]["id"]
        st, _ = call("PATCH", f"/api/menu-plans/{pid}/entries/{eid}/lock", True, token=token)
        check("PATCH /api/menu-plans/{planId}/entries/{id}/lock (raw bool)", st in (200, 204), st)
        other = next((e["dishId"] for e in entries if e["dishId"] != entries[0]["dishId"]), None)
        if other:
            st, resp = call("POST", f"/api/menu-plans/{pid}/entries/{eid}/replace",
                            {"dishId": other}, token=token)
            check("POST /api/menu-plans/{planId}/entries/{id}/replace", st in (200, 204, 409, 400), (st, resp))
    st, _ = call("GET", f"/api/menu-plans/{pid}/nutrition", token=token)
    check("GET /api/menu-plans/{id}/nutrition", st == 200, st)
    call("DELETE", f"/api/menu-plans/{pid}", token=token)

# ---- Shopping list: preview, create, manual item, patch item, recalculate, copy-text, delete
st, prev = call("GET", f"/api/planning/shopping-lists/preview?menuPlanId={pid}&from={start.isoformat()}&to={end.isoformat()}", token=token) if pid else (0, None)

st, plan2 = call("POST", "/api/menu-plans",
                 {"name": "Контракт-план 4", "startDate": start.isoformat(), "endDate": end.isoformat()}, token=token)
pid2 = plan2.get("id") if isinstance(plan2, dict) else None
if pid2:
    st, lst = call("POST", "/api/planning/shopping-lists",
                   {"name": "Контракт-список", "startDate": start.isoformat(), "endDate": end.isoformat(),
                    "menuPlanId": pid2}, token=token)
    lid = lst.get("id") if isinstance(lst, dict) else None
    check("POST /api/planning/shopping-lists", st in (200, 201) and lid, (st, lid))
    if lid:
        st, item = call("POST", f"/api/planning/shopping-lists/{lid}/items",
                        {"name": "Сметана", "quantity": 1, "unit": "шт"}, token=token)
        check("POST manual item", st == 200 and isinstance(item, dict), (st, item))
        iid = item.get("id") if isinstance(item, dict) else None
        if iid:
            st, _ = call("PATCH", f"/api/planning/shopping-lists/items/{iid}",
                         {"availableQuantity": 0, "isAvailable": False, "isPurchased": True,
                          "actualPrice": 99.9, "note": "контракт"}, token=token)
            check("PATCH shopping item", st in (200, 204), st)
        st, _ = call("POST", f"/api/planning/shopping-lists/{lid}/recalculate", token=token)
        check("POST recalculate", st in (200, 204), st)
        st, text = call("GET", f"/api/planning/shopping-lists/{lid}/copy-text", token=token, raw_text=True)
        check("GET copy-text", st == 200 and "СПИСОК" in str(text), (st, str(text)[:80]))
        st, _ = call("DELETE", f"/api/planning/shopping-lists/{lid}", token=token)
        check("DELETE shopping list", st in (200, 204), st)
    call("DELETE", f"/api/menu-plans/{pid2}", token=token)

# ---- Imports history + excel route existence
st, imports = call("GET", "/api/imports", token=token)
check("GET /api/imports", st == 200, st)

# ---- Households
st, hh = call("GET", "/api/households", token=token)
check("GET /api/households", st == 200, st)

# ---- Menu rules
st, rules = call("GET", "/api/menu/rules", token=token)
check("GET /api/menu/rules", st == 200 and isinstance(rules, list), (st, len(rules) if isinstance(rules, list) else rules))

fails = [n for n, ok in results if not ok]
print(f"\nTOTAL={len(results)} PASS={len(results)-len(fails)} FAIL={len(fails)}")
for n in fails:
    print("  FAILED:", n)
