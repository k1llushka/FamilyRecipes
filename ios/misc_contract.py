"""Remaining client scenarios: households, invites, pantry CRUD, settings, excel upload."""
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
            return r.status, (raw if raw_text else (json.loads(raw) if raw else None))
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
hid = auth["householdId"]

# households list + members
st, hh = call("GET", "/api/households", token=token)
check("GET /api/households", st == 200 and isinstance(hh, list), (st, len(hh) if isinstance(hh, list) else hh))
if isinstance(hh, list) and hh:
    print("    household keys:", sorted(hh[0].keys()))

st, members = call("GET", f"/api/households/{hid}/members", token=token)
check(f"GET /api/households/{hid}/members", st == 200, st)
if isinstance(members, list) and members:
    print("    member keys:", sorted(members[0].keys()))

# invite create + accept-with-bad-token
st, invite = call("POST", f"/api/households/{hid}/invites", {"email": "contract@test.local"}, token=token)
check("POST /api/households/{id}/invites", st in (200, 201) and isinstance(invite, dict) and invite.get("inviteToken"),
      (st, sorted(invite.keys()) if isinstance(invite, dict) else invite))
st, bad = call("POST", "/api/households/invites/accept", {"refreshToken": "bogus-token", "householdId": None}, token=token)
check("POST /api/households/invites/accept (bogus -> 4xx)", 400 <= st < 500, (st, bad))

# pantry CRUD
st, ing = call("GET", "/api/planning/ingredients", token=token)
target = ing[0]
st, created = call("POST", "/api/planning/pantry",
                   {"ingredientId": target["id"], "quantity": 1.5, "unit": target.get("defaultUnit") or "г",
                    "expirationDate": (datetime.date.today() + datetime.timedelta(days=3)).isoformat()},
                   token=token)
pid = created.get("id") if isinstance(created, dict) else None
check("POST /api/planning/pantry", st in (200, 201) and pid, (st, created))
if pid:
    st, upd = call("PUT", f"/api/planning/pantry/{pid}",
                   {"ingredientId": target["id"], "quantity": 4, "unit": target.get("defaultUnit") or "г",
                    "expirationDate": None}, token=token)
    check("PUT /api/planning/pantry/{id}", st in (200, 204), st)
    st, after = call("GET", "/api/planning/pantry", token=token)
    row = next((x for x in after if x.get("id") == pid), None) if isinstance(after, list) else None
    check("pantry GET reflects PUT (qty=4, no expiry)",
          bool(row) and float(row.get("quantity", 0)) == 4 and not row.get("expirationDate"),
          row)
    st, _ = call("DELETE", f"/api/planning/pantry/{pid}", token=token)
    check("DELETE /api/planning/pantry/{id}", st in (200, 204), st)

# ingredient category assignment
st, cats = call("GET", "/api/planning/ingredients/categories", token=token)
check("GET /api/planning/ingredients/categories", st == 200 and isinstance(cats, list), (st, cats if st != 200 else len(cats)))
if isinstance(cats, list) and cats:
    st, _ = call("PUT", f"/api/planning/ingredients/{target['id']}/category", cats[0]["id"], token=token)
    check("PUT /api/planning/ingredients/{id}/category", st in (200, 204), st)

# settings read-back
st, b = call("GET", "/api/planning/settings/budget", token=token)
check("GET settings/budget has currency", st == 200 and isinstance(b, dict) and b.get("currency"), (st, b))
st, n = call("GET", "/api/planning/settings/nutrition", token=token)
check("GET settings/nutrition has isCaloriesEnabled",
      st == 200 and isinstance(n, dict) and "isCaloriesEnabled" in n, (st, sorted(n.keys()) if isinstance(n, dict) else n))

# menu rules update
st, rules = call("GET", "/api/menu/rules", token=token)
if isinstance(rules, list) and rules:
    r = rules[0]
    st, _ = call("PUT", f"/api/menu/rules/{r['mealTypeId']}",
                 {"preparationDurationDays": r["preparationDurationDays"],
                  "maxMonthlyOccurrences": r["maxMonthlyOccurrences"],
                  "isActive": r["isActive"]}, token=token)
    check("PUT /api/menu/rules/{mealTypeId}", st in (200, 204), st)

# excel import route (multipart, invalid file -> expect 400 not 404/405)
boundary = "----ContractBoundary"
body = (
    f"--{boundary}\r\n"
    'Content-Disposition: form-data; name="file"; filename="empty.xlsx"\r\n'
    "Content-Type: application/vnd.openxmlformats-officedocument.spreadsheetml.sheet\r\n\r\n"
).encode() + b"not-an-xlsx" + f"\r\n--{boundary}--\r\n".encode()
req = urllib.request.Request(BASE + "/api/imports/excel", data=body, method="POST",
                             headers={"Authorization": "Bearer " + token,
                                      "Content-Type": f"multipart/form-data; boundary={boundary}"})
try:
    with urllib.request.urlopen(req, timeout=90) as r:
        st, resp = r.status, r.read().decode()[:200]
except urllib.error.HTTPError as e:
    st, resp = e.code, e.read().decode()[:200]
check("POST /api/imports/excel route exists (invalid file -> 400)", st == 400, (st, resp))

# auth me / refresh
st, me = call("GET", "/api/auth/me", token=token)
check("GET /api/auth/me", st == 200 and me.get("email") == EMAIL, st)
st, refreshed = call("POST", "/api/auth/refresh",
                     {"refreshToken": auth["refreshToken"], "householdId": auth["householdId"]}, token=None)
check("POST /api/auth/refresh", st == 200 and refreshed.get("accessToken"), st)

fails = [n for n, ok in results if not ok]
print(f"\nTOTAL={len(results)} PASS={len(results)-len(fails)} FAIL={len(fails)}")
for n in fails:
    print("  FAILED:", n)
