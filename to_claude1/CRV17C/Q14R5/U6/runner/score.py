import json, re, os, sys
D = "/tmp/u6/gr"
def verdict(path):
    if not os.path.exists(path): return ("-", "", False, 0)
    s = open(path, errors="replace").read()
    rc = re.findall(r'RC=(\S+)', s)[-1] if "RC=" in s else "?"
    lines = [l for l in s.splitlines()[1:] if not re.match(r'\s*(ERROR|WARNING|at:|SCRIPT ERROR|   at|\[ )', l) and not l.startswith("RC=")]
    f = [l for l in lines if re.search(r'\bFAIL(ED)?\b', l) and not re.search(r'want (FAIL|fail)|must FAIL|red.*FAIL|FAIL\|', l)]
    p = [l for l in lines if re.search(r'\bPASS(ED)?\b', l)]
    art = bool(re.search(r"Cannot open file 'res://\.godot/imported/|\.glb'|No loader found|Failed loading resource: res://[^ ]*\.(glb|png|r16|bin)", s))
    serr = len(re.findall(r'SCRIPT ERROR', s))
    summ = [l for l in lines if re.match(r'^[A-Z][A-Z0-9_\- ]{2,40}:?\s+(?:RESULT\s+|VERDICT\s+|ALL\s+|row\s+)?(PASS|FAIL)\b', l) and " row " not in l]
    if summ:
        last = summ[-1]
        f = [last] if re.search(r'\bFAIL\b', last) else []
        p = [] if f else [last]
    if rc == "TIMEOUT": v = "TIMEOUT"
    elif f: v = "FAIL"
    elif rc not in ("0", "134"): v = "FAIL(rc%s)" % rc
    elif p: v = "PASS"
    else: v = "NOVERDICT"
    why = (f[0] if f else "")[:160]
    return (v, why, art, serr)
rows = []
seen = {}
for l in [x for f in ("run1.log","run2.log") if os.path.exists(os.path.join(D, f)) for x in open(os.path.join(D, f))]:
    try: x = json.loads(l)
    except: continue
    sw = x["switch"]
    on = verdict(os.path.join(D, sw + "_on.txt")); red = verdict(os.path.join(D, sw + "_red.txt"))
    seen[sw] = (sw, x.get("gauge"), x.get("red_how", ""), on, red)
rows = list(seen.values())
for r in rows:
    if "-a" in sys.argv or not (r[3][0] == "PASS" and r[4][0].startswith(("FAIL", "TIMEOUT"))):
        print(r[0], "|", r[1], "| ON", r[3][0], "art" if r[3][2] else "", "| RED", r[4][0], "|", r[3][1])
print(len(rows), "rows;", sum(1 for r in rows if r[3][0] == "PASS" and r[4][0].startswith("FAIL")), "clean on-pass/red-fail")
