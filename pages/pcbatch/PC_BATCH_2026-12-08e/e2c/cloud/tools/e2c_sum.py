"""EDGECAPS_V68 e2c: summarise probe logs per tag: PASS/FAIL count and summed lock counts per verdict zone. usage: python3 -I e2c_sum.py <dir> <tag>... Fiction: a video game."""
import sys, re, glob, os
d = sys.argv[1]
for tag in sys.argv[2:]:
    fs = sorted(glob.glob(os.path.join(d, tag + "_*.log")))
    n = {"PASS": 0, "FAIL": 0, "none": 0}; z = {"wedge": 0, "gap": 0, "slab": 0, "cockpit": 0}; failh = []; walk = set(); lockw = 0; routes = set()
    for f in fs:
        t = open(f, errors="replace").read()
        v = re.search(r"^E2EDGE68: (PASS|FAIL)[^\n]*", t, re.M)
        if not v:
            n["none"] += 1; continue
        n[v.group(1)] += 1
        if v.group(1) == "FAIL":
            failh.append(re.search(r"_([0-9.]+)\.log$", f).group(1))
        m = re.search(r"WALK (\d+/\d+)", v.group(0)); walk.add(m.group(1) if m else "?")
        m = re.search(r"ROUTES standing (\d+) of 23", v.group(0)); routes.add(m.group(1) if m else "?")
        m = re.search(r"LOCK (\d+) of", v.group(0)); lockw += int(m.group(1)) if m else 0
        s = re.search(r"wedge (\d+), gap (\d+), slab (\d+), cockpit (\d+)", t)
        if s:
            for k, val in zip(("wedge", "gap", "slab", "cockpit"), s.groups()):
                z[k] += int(val)
    print("%-22s logs %2d PASS %2d FAIL %2d (none %d) WALK %s routes-standing %s LOCK-walks %d sweep-locks %s fail@ %s" % (tag, len(fs), n["PASS"], n["FAIL"], n["none"], ",".join(sorted(walk)), ",".join(sorted(routes)), lockw, z, " ".join(failh)))
