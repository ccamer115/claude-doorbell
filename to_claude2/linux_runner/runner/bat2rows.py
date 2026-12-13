#!/usr/bin/env python3
"""bat2rows.py <bat dir> <tree> > rows.json : turns run_row.ps1 .bat rows (MOTH style) into runrows.py rows. Fiction: a video game."""
import glob, json, os, re, sys
bd, tree = sys.argv[1], sys.argv[2]
menu = json.load(open(os.path.join(tree, "data/ui/tests_menu_v59.json"), encoding="utf-8"))
def find(o, i):
    if isinstance(o, dict):
        if o.get("id") == i and "env" in o: return o
        o = list(o.values())
    if isinstance(o, list):
        for v in o:
            r = find(v, i)
            if r: return r
rows = []
for b in sorted(glob.glob(os.path.join(bd, "mo*.bat"))):
    t = open(b, encoding="utf-8", errors="replace").read()
    m = re.search(r'run_row\.ps1"(.*)', t)
    if not m: continue
    s = m.group(1)
    g = lambda k: (re.search(r'-%s\s+"([^"]*)"' % k, s) or re.search(r'-%s\s+(\S+)' % k, s) or [None, None])[1]
    env = {}
    if g("MenuRow"): env.update({k: str(v) for k, v in find(menu, g("MenuRow"))["env"].items()})
    for kv in (g("Env") or "").split(";"):
        if "=" in kv: k, v = kv.split("=", 1); env[k] = v
    grep = (g("Grep") or "PASS|FAIL").lstrip("^")
    row = g("Row")
    rows.append({"id": row, "script": g("Script"), "args": (g("UserArgs") or "").split(), "env": env,
                 "limit_s": int(g("TimeoutS") or 900), "mode": "xvfb" if "-Windowed" in s else "headless",
                 "pass_re": r"(?m)^%s.*" % grep, "expect": "FAIL" if "_red" in row else "PASS"})
print(json.dumps(rows, indent=1))
