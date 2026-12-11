#!/usr/bin/env python3
"""V69 FLYIN (flyin_v69) patcher: two hook edits in fps/v67/dropin/dropin.gd and the new files copied in.
Usage: python3 patch_flyin_v69.py <tree> [--check]   (idempotent; --check changes nothing and says what it would do)
Fiction: a video game."""
import os, shutil, sys

TAG = "# V69 FLYIN"
EDITS = [
    ("fps/v67/dropin/dropin.gd",
     '\treturn L.flag("dropin_v67") or L.flag("basedrop_v67")\n',
     '\treturn L.flag("dropin_v67") or L.flag("basedrop_v67") or load("res://fps/v69/flyin/loader.gd").flag("flyin_v69")   # V69 FLYIN (flyin_v69): the player-flown drop-in arms through here too\n'),
    ("fps/v67/dropin/dropin.gd",
     '\t\treturn null\n\tvar n = load("res://fps/v67/dropin/dropin.gd").new()\n',
     '\t\treturn null\n\tif load("res://fps/v69/flyin/loader.gd").flag("flyin_v69"):   # V69 FLYIN (flyin_v69, Costa 10 Dec): the player flies the Drawbridge in; replaces the scripted shot (basedrop_v67 still drops the base)\n\t\treturn load("res://fps/v69/flyin/flyin.gd").start(g, desert_node)\n\tvar n = load("res://fps/v67/dropin/dropin.gd").new()\n'),
]
FILES = ["data/v69/flyin.json", "fps/v69/flyin/loader.gd", "fps/v69/flyin/flyin.gd", "tests/v69flyin/ri_flyin.gd", "tests/v69flyin/README.md"]

def main():
    if len(sys.argv) < 2:
        print(__doc__); return 2
    tree = sys.argv[1]; check = "--check" in sys.argv
    here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "files")
    bad = 0
    for rel, old, new in EDITS:
        p = os.path.join(tree, rel)
        s = open(p, encoding="utf-8").read()
        if new in s:
            print("already: %s" % rel); continue
        if s.count(old) != 1:
            print("ANCHOR NOT FOUND (or not unique) in %s: %r" % (rel, old[:60])); bad += 1; continue
        if not check:
            s = s.replace(old, new); open(p, "w", encoding="utf-8", newline="\n").write(s)
        print("%s: %s" % ("would edit" if check else "edited", rel))
    for rel in FILES:
        src = os.path.join(here, rel)
        if not os.path.exists(src):
            print("MISSING in package: %s" % rel); bad += 1; continue
        if not check:
            os.makedirs(os.path.dirname(os.path.join(tree, rel)), exist_ok=True)
            shutil.copyfile(src, os.path.join(tree, rel))
        print("%s: %s" % ("would copy" if check else "copied", rel))
    print("FLYIN patch %s" % ("FAILED" if bad else ("check OK" if check else "applied")))
    return 1 if bad else 0

if __name__ == "__main__":
    sys.exit(main())
