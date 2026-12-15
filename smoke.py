import json, urllib.request, urllib.error, datetime, sys

BASE = "http://127.0.0.1:5000"
results = []

def call(method, path, body=None, token=None, raw=False):
    url = BASE + path
    data = None
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = "Bearer " + token
    if body is not None:
        data = json.dumps(body).encode()
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            payload = r.read().decode()
            return r.status, (payload if raw else (json.loads(payload) if payload else None))
    except urllib.error.HTTPError as e:
        payload = e.read().decode()
        return e.code, payload

def check(name, ok, detail=""):
    results.append((name, "PASS" if ok else "FAIL", detail))
    print(("PASS " if ok else "FAIL ") + name + (" :: " + str(detail)[:400] if detail else ""))

stamp = datetime.datetime.now().strftime("%Y%m%d%H%M%S")
email = f"smoke{stamp}@test.local"

st, reg = call("POST", "/api/auth/register", {
    "email": email, "password": "SmokeTest123!", "displayName": "Smoke", "householdName": "Smoke HH"
})
check("POST /api/auth/register", st == 200 and isinstance(reg, dict) and "accessToken" in reg, (st, reg if st != 200 else ""))
token = reg["accessToken"] if isinstance(reg, dict) else None
hh = reg.get("householdId") if isinstance(reg, dict) else None
if not token:
    print("ABORT: no token"); sys.exit(1)

st, me = call("GET", "/api/auth/me", token=token)
check("GET /api/auth/me", st == 200 and me.get("email") == email, (st, me))

st, cats = call("GET", "/api/dishes/categories", token=token)
check("GET /api/dishes/categories", st == 200 and len(cats) > 0, (st, len(cats) if isinstance(cats, list) else cats))

st, dishes = call("GET", "/api/dishes", token=token)
ready = [d for d in dishes if d.get("status") == "Ready"] if isinstance(dishes, list) else []
with_ing = [d for d in ready if d.get("ingredients")]
check("GET /api/dishes has Ready dishes with ingredients", st == 200 and len(with_ing) > 0, (st, f"total={len(dishes) if isinstance(dishes,list) else 0} ready={len(ready)} with_ing={len(with_ing)}"))

st, members = call("GET", "/api/family-members", token=token)
check("GET /api/family-members", st == 200, (st, members))

# add a family member so menu generation has portions
if st == 200:
    st2, mem = call("POST", "/api/family-members", {"name": "Smoke Adult", "portions": [{"mealType": "Breakfast", "grams": 250}, {"mealType": "Lunch", "grams": 350}, {"mealType": "Dinner", "grams": 300}]}, token=token)
    check("POST /api/family-members", st2 in (200, 201), (st2, mem))

start = datetime.date.today() + datetime.timedelta(days=1)
end = start + datetime.timedelta(days=2)
st, gen = call("POST", "/api/menu/generate", {"startDate": start.isoformat(), "endDate": end.isoformat()}, token=token)
check("POST /api/menu/generate", st == 200 and isinstance(gen, dict) and len(gen.get("entries") or []) > 0, (st, (gen if st != 200 else f"entries={len(gen.get('entries') or [])}")))

st, plan = call("POST", "/api/menu-plans", {"name": "Смоук план", "startDate": start.isoformat(), "endDate": end.isoformat()}, token=token)
check("POST /api/menu-plans", st in (200, 201) and isinstance(plan, dict) and plan.get("id"), (st, plan if st not in (200, 201) else f"id={plan.get('id')} name={plan.get('name')}"))
plan_id = plan.get("id") if isinstance(plan, dict) else None

# duplicate name should get a suffix
if plan_id:
    st, plan2 = call("POST", "/api/menu-plans", {"name": "Смоук план", "startDate": start.isoformat(), "endDate": end.isoformat()}, token=token)
    dup_name = plan2.get("name") if isinstance(plan2, dict) else None
    check("POST /api/menu-plans unique name", st in (200, 201) and dup_name != "Смоук план", (st, dup_name))
    plan2_id = plan2.get("id") if isinstance(plan2, dict) else None
    if plan2_id:
        call("DELETE", f"/api/menu-plans/{plan2_id}", token=token)

if plan_id:
    st, detail = call("GET", f"/api/menu-plans/{plan_id}", token=token)
    entries = detail.get("entries") if isinstance(detail, dict) else None
    check("GET /api/menu-plans/{id} details", st == 200 and entries and entries[0].get("ingredients") is not None, (st, f"entries={len(entries) if entries else 0}"))

    st, prev = call("GET", f"/api/planning/shopping-lists/preview?menuPlanId={plan_id}&from={start.isoformat()}&to={end.isoformat()}", token=token)
    items = prev.get("items") if isinstance(prev, dict) else None
    check("GET shopping-lists/preview", st == 200 and items and len(items) > 0, (st, f"items={len(items) if items else 0}" + ("" if st == 200 else str(prev)[:300])))

    st, lst = call("POST", "/api/planning/shopping-lists", {"name": "Смоук покупки", "startDate": start.isoformat(), "endDate": end.isoformat(), "menuPlanId": plan_id}, token=token)
    check("POST /api/planning/shopping-lists", st in (200, 201) and isinstance(lst, dict) and lst.get("id"), (st, lst if st not in (200, 201) else f"id={lst.get('id')} items={len(lst.get('items') or [])}"))
    list_id = lst.get("id") if isinstance(lst, dict) else None

    if list_id:
        st, manual = call("POST", f"/api/planning/shopping-lists/{list_id}/items", {"name": "Молоко", "quantity": 1, "unit": "л"}, token=token)
        check("POST shopping item (manual, classifier)", st == 200 and manual.get("name") == "Молоко", (st, manual))
        item_id = manual.get("id") if isinstance(manual, dict) else None
        if item_id:
            st, _ = call("PATCH", f"/api/planning/shopping-lists/items/{item_id}", {"availableQuantity": 0, "isAvailable": False, "isPurchased": True, "actualPrice": 89.9, "note": "лактоз-free"}, token=token)
            check("PATCH shopping item with note", st == 204, st)
        st, _ = call("POST", f"/api/planning/shopping-lists/{list_id}/recalculate", token=token)
        check("POST shopping recalculate", st == 204, st)
        st, text = call("GET", f"/api/planning/shopping-lists/{list_id}/copy-text", token=token, raw=True)
        check("GET shopping copy-text", st == 200 and "СПИСОК ПОКУПОК" in str(text), (st, str(text)[:120]))
        call("DELETE", f"/api/planning/shopping-lists/{list_id}", token=token)
    if plan_id:
        call("DELETE", f"/api/menu-plans/{plan_id}", token=token)

print("\n=== SUMMARY ===")
for n, r, d in results:
    print(f"{r}\t{n}")
fails = [n for n, r, _ in results if r == "FAIL"]
print(f"\nTOTAL={len(results)} PASS={len(results)-len(fails)} FAIL={len(fails)}")
