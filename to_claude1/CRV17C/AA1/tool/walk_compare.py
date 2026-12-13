"""AA1: per walker (mover, bearing), compare an arm's walk.json with the base's. Fiction: a video game.
Usage: python3 -I walk_compare.py <arm walk.json> <base walk.json>   exit 0 = no walker that reached in base fails in the arm.
Also flags a path that got more than 1.5x longer than in base (a long detour a player would see)."""
import json, sys
a = json.load(open(sys.argv[1])); b = json.load(open(sys.argv[2]))
key = lambda r: (r["mover"], r["bearing"])
B = {key(r): r for r in b["walkers"]}
new_fail, fixed, longer = [], [], []
for r in a["walkers"]:
    o = B[key(r)]
    ok_a = r["result"] == "ok"; ok_b = o["result"] == "ok"
    if ok_b and not ok_a: new_fail.append("%s %.1f deg: %s" % (r["mover"], r["bearing"], r["result"]))
    if ok_a and not ok_b: fixed.append("%s %.1f deg (base: %s)" % (r["mover"], r["bearing"], o["result"]))
    if ok_a and ok_b and r["len_m"] > 1.5 * o["len_m"]: longer.append("%s %.1f deg: %.0f m -> %.0f m" % (r["mover"], r["bearing"], o["len_m"], r["len_m"]))
for t, l in (("NEW FAIL", new_fail), ("FIXED", fixed), ("DETOUR x1.5+", longer)):
    for x in l: print("NAVCMP %s %s" % (t, x))
print("NAVCMP RESULT %s: %d new failures vs base, %d fixed, %d detours over 1.5x" % ("PASS" if not new_fail else "FAIL", len(new_fail), len(fixed), len(longer)))
sys.exit(0 if not new_fail else 1)
