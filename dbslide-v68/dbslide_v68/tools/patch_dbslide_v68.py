#!/usr/bin/env python3
"""DBSLIDE (dbslide_v68) patcher, 10 Dec 2026. Fiction: a video game.
Usage: python patch_dbslide_v68.py <source root> [--check | --revert]
3 insert-only lines: 2 in fps/actors/dropship/controller.gd, 1 in fps/v66/bfflight/flight.gd. Copy files/ into the source root first (apply), or after (revert removes the lines only)."""
import sys, os
root = sys.argv[1]; mode = sys.argv[2] if len(sys.argv) > 2 else ""
p = os.path.join(root, "fps", "actors", "dropship", "controller.gd")
s = open(p, encoding="utf-8", newline="").read()
nl = "\r\n" if "\r\n" in s else "\n"
A1 = "func cp66_make() -> void:" + nl
L1 = "\tDBSlideV68.pick(self)   # V68 DBSLIDE (dbslide_v68): HOVER near the ground slides a stand-in shaped like the real hull (raised belly and wings, real feet)" + nl
A2 = "const BL2V67 := preload(\"res://fps/v67/bombardlag2/bombardlag2.gd\")"
L2 = "const DBSlideV68 := preload(\"res://fps/v68/dbslide/dbslide.gd\")   # V68 DBSLIDE (dbslide_v68)" + nl
has1 = (A1 + L1) in s; has2 = L2 in s
q = os.path.join(root, "fps", "v66", "bfflight", "flight.gd")
t = open(q, encoding="utf-8", newline="").read()
nl2 = "\r\n" if "\r\n" in t else "\n"
A3 = "\tvar on_gear: bool = int(c.contact_count) >= 3 and float(s.col) <= 0.05" + nl2
L3 = "\ton_gear = load(\"res://fps/v68/dbslide/dbslide.gd\").ground(c, s, dt, on_gear)   # V68 DBSLIDE (dbslide_v68): a foot on the ground and no lift: the hull settles onto its feet, the stick does not lever it over" + nl2
has3 = (A3 + L3) in t
if mode == "--revert":
    s = s.replace(A1 + L1, A1).replace(L2, ""); open(p, "w", encoding="utf-8", newline="").write(s)
    t = t.replace(A3 + L3, A3); open(q, "w", encoding="utf-8", newline="").write(t); print("DBSLIDE revert OK"); sys.exit(0)
if s.count(A1) != 1 or s.count(A2) != 1 or t.count(A3) != 1:
    print("DBSLIDE anchors FAIL (cp66_make %d, BL2V67 %d, heli on_gear %d)" % (s.count(A1), s.count(A2), t.count(A3))); sys.exit(2)
if mode == "--check":
    print("DBSLIDE check OK (applied: %s)" % (has1 and has2 and has3)); sys.exit(0)
if not has1: s = s.replace(A1, A1 + L1)
if not has2:
    i = s.index(A2); j = s.index(nl, i) + len(nl); s = s[:j] + L2 + s[j:]
open(p, "w", encoding="utf-8", newline="").write(s)
if not has3: t = t.replace(A3, A3 + L3)
open(q, "w", encoding="utf-8", newline="").write(t)
for f in ["fps/v68/dbslide/dbslide.gd", "data/v68/dbslide.json"]:
    if not os.path.exists(os.path.join(root, f)): print("DBSLIDE WARNING: %s missing (copy files/ first)" % f)
print("DBSLIDE apply OK")
