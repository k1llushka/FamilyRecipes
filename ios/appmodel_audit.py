"""Cross-check: every `app.<member>` call must resolve to a member of AppModel."""
import glob
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "FamilyRecipes")

api = open(os.path.join(SRC, "APIClient.swift"), encoding="utf-8").read()

# Locate AppModel body
start = api.index("class AppModel")
depth = 0
end = start
for i, ch in enumerate(api[start:], start):
    if ch == "{":
        depth += 1
    elif ch == "}":
        depth -= 1
        if depth == 0:
            end = i + 1
            break
body = api[start:end]

members = set()
for m in re.finditer(r"^\s*(?:@\w+(?:\([^)]*\))?\s+)*(?:private\s+|public\s+|fileprivate\s+)?(?:static\s+)?(?:let|var|func)\s+([A-Za-z_]\w*)", body, re.M):
    members.add(m.group(1))
# stored properties declared as `@Published var x` etc. already matched
print("AppModel members:", len(members))

calls = {}
for path in glob.glob(os.path.join(SRC, "*.swift")):
    if os.path.basename(path) == "APIClient.swift":
        continue
    text = open(path, encoding="utf-8").read()
    text = re.sub(r"//[^\n]*", "", text)
    text = re.sub(r'"(?:[^"\\\n]|\\.)*"', '""', text)
    for m in re.finditer(r"\bapp\.([A-Za-z_]\w*)", text):
        calls.setdefault(m.group(1), set()).add(os.path.basename(path))

missing = {k: v for k, v in calls.items() if k not in members}
print(f"distinct app.* members used: {len(calls)}")
for k in sorted(missing):
    print(f"MISSING app.{k}  <- {', '.join(sorted(missing[k]))}")
if not missing:
    print("OK: all app.* references resolve")
