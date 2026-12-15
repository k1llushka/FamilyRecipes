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
        with urllib.request.urlopen(req, timeout=90) as r:
            payload = r.read().decode()
            return r.status, (payload if raw else (json.loads(payload) if payload else None))
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode()

def check(name, ok, detail=""):
    results.append((name, "PASS" if ok else "FAIL", detail))
    print(("PASS " if ok else "FAIL ") + name + (" :: " + str(detail)[:500] if detail else ""))

EMAIL = "smoke20261209125309@test.local"
PASSWORD = "SmokeTest123!"

st, auth = call("POST", "/api/auth/login", {"email": EMAIL, "password": PASSWORD})
check("POST /api/auth/login (existing household)", st == 200 and "accessToken" in auth, (st, auth if st != 200 else f"hh={auth.get('householdId')}"))
token = auth["accessToken"] if isinstance(auth, dict) else None
if not token:
    print("ABORT"); sys.exit(1)

st, dishes = call("GET", "/api/dishes", token=token)
ready = [d for d in dishes if d.get("status") == "Ready"] if isinstance(dishes, list) else []
with_ing = [d for d in ready if d.get("ingredients") and d.get("steps")]
check("GET /api/dishes Ready with ingredients+steps", st == 200 and len(with_ing) > 0,
      (st, f"total={len(dishes) if isinstance(dishes,list) else 0} ready={len(ready)} full={len(with_ing)}"))

start = datetime.date.today() + datetime.timedelta(days=1)
end = start + datetime.timedelta(days=2)
st, gen = call("POST", "/api/menu/generate", {"startDate": start.isoformat(), "endDate": end.isoformat()}, token=token)
entries = gen.get("entries") if isinstance(gen, dict) else None
check("POST /api/menu/generate", st == 200 and entries and len(entries) > 0,
      (st, f"entries={len(entries) if entries else 0}" if st == 200 else str(gen)[:500]))
if st == 200 and entries:
    meals = sorted({e.get("meal") for e in entries})
    check("generated meals include Breakfast/Lunch/Dinner", set(meals) >= {"Завтрак", "Обед", "Ужин"} or len(meals) >= 3, meals)

st, plan = call("POST", "/api/menu-plans", {"name": "Смоук план", "startDate": start.isoformat(), "endDate": end.isoformat()}, token=token)
check("POST /api/menu-plans", st in (200, 201) and isinstance(plan, dict) and plan.get("id"),
      (st, f"id={plan.get('id')} name={plan.get('name')}" if st in (200, 201) else plan))
plan_id = plan.get("id") if isinstance(plan, dict) else None

if plan_id:
    st, plan2 = call("POST", "/api/menu-plans", {"name": "Смоук план", "startDate": start.isoformat(), "endDate": end.isoformat()}, token=token)
    dup = plan2.get("name") if isinstance(plan2, dict) else None
    check("POST /api/menu-plans unique name suffix", st in (200, 201) and dup != "Смоук план", (st, dup))
    if isinstance(plan2, dict) and plan2.get("id"):
        call("DELETE", f"/api/menu-plans/{plan2['id']}", token=token)

    st, detail = call("GET", f"/api/menu-plans/{plan_id}", token=token)
    ents = detail.get("entries") if isinstance(detail, dict) else None
    ok_detail = st == 200 and ents and any(e.get("ingredients") for e in ents)
    check("GET /api/menu-plans/{id} with ingredients", ok_detail,
          (st, f"entries={len(ents) if ents else 0} first_ing={len(ents[0].get('ingredients') or []) if ents else 0}" if st == 200 else str(detail)[:300]))

    st, prev = call("GET", f"/api/planning/shopping-lists/preview?menuPlanId={plan_id}&from={start.isoformat()}&to={end.isoformat()}", token=token)
    items = prev.get("items") if isinstance(prev, dict) else None
    check("GET shopping-lists/preview", st == 200 and items and len(items) > 0,
          (st, f"items={len(items) if items else 0}" if st == 200 else str(prev)[:300]))

    st, lst = call("POST", "/api/planning/shopping-lists", {"name": "Смоук покупки", "startDate": start.isoformat(), "endDate": end.isoformat(), "menuPlanId": plan_id}, token=token)
    check("POST /api/planning/shopping-lists", st in (200, 201) and isinstance(lst, dict) and lst.get("id"),
          (st, f"id={lst.get('id')} items={len(lst.get('items') or [])}" if st in (200, 201) else str(lst)[:300]))
    list_id = lst.get("id") if isinstance(lst, dict) else None

    if list_id:
        st, manual = call("POST", f"/api/planning/shopping-lists/{list_id}/items", {"name": "Молоко", "quantity": 1, "unit": "л"}, token=token)
        check("POST manual shopping item + classifier", st == 200 and manual.get("name") == "Молоко", (st, manual))
        item_id = manual.get("id") if isinstance(manual, dict) else None
        if item_id:
            st, _ = call("PATCH", f"/api/planning/shopping-lists/items/{item_id}",
                         {"availableQuantity": 0, "isAvailable": False, "isPurchased": True, "actualPrice": 89.9, "note": "лактоз-free"}, token=token)
            check("PATCH shopping item with note", st == 204, st)
        st, _ = call("POST", f"/api/planning/shopping-lists/{list_id}/recalculate", token=token)
        check("POST shopping recalculate", st == 204, st)
        st, lst2 = call("GET", "/api/planning/shopping-lists", token=token)
        note_kept = False
        if isinstance(lst2, list):
            for L in lst2:
                if L.get("id") == list_id:
                    note_kept = any((i.get("note") or "").startswith("лактоз") for i in (L.get("items") or []))
        check("recalculate keeps item notes", note_kept, "" if note_kept else "note lost")
        st, text = call("GET", f"/api/planning/shopping-lists/{list_id}/copy-text", token=token, raw=True)
        check("GET shopping copy-text", st == 200 and "СПИСОК ПОКУПОК" in str(text), (st, str(text)[:100]))
        call("DELETE", f"/api/planning/shopping-lists/{list_id}", token=token)

    st, _ = call("POST", f"/api/menu-plans/{plan_id}/regenerate-preview", token=token)
    check("POST /api/menu-plans/{id}/regenerate-preview", st == 200, st)
    call("DELETE", f"/api/menu-plans/{plan_id}", token=token)

# pantry
st, pantry = call("GET", "/api/planning/pantry", token=token)
check("GET /api/planning/pantry", st == 200, st)
st, ing = call("GET", "/api/planning/ingredients", token=token)
check("GET /api/planning/ingredients", st == 200 and isinstance(ing, list) and len(ing) > 0,
      (st, len(ing) if isinstance(ing, list) else ing))

print("\n=== SUMMARY ===")
for n, r, d in results:
    print(f"{r}\t{n}")
fails = [n for n, r, _ in results if r == "FAIL"]
print(f"\nTOTAL={len(results)} PASS={len(results)-len(fails)} FAIL={len(fails)}")
