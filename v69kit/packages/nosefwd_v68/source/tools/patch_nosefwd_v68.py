#!/usr/bin/env python3
"""V68 NOSEFWD (nosefwd_v68): two hooks in fps/v67/survival/ship_pilot.gd. Usage: python tools/patch_nosefwd_v68.py <source root> [--check] [--putback]
--check: report, change nothing. --putback: take the hooks out (byte for byte the file before). Idempotent. Line endings kept. Exit 1 if an anchor is missing."""
import sys, os

NF = 'load("res://fps/v68/nosefwd/nosefwd.gd")'
A1 = '\t\tc.model.rotation.y += deg_to_rad(float(info.get("turn_deg", cfg.get("model_turn_deg", 180.0))))'
A2 = '\tc.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, yaw, roll)), pos) if sd == null else sd\n'
EDITS = [
    ("fps/v67/survival/ship_pilot.gd", None, A1,
     '\t\t%s.remember(self)   # V68 NOSEFWD (nosefwd_v68): note the bow turn (the controller\'s tick wipes model.rotation once the craft is unfrozen)\n' % NF),
    ("fps/v67/survival/ship_pilot.gd", A2, None,
     '\t%s.keep(self)   # V68 NOSEFWD (nosefwd_v68): the bow turn back on the model every pose (a relaunched Cicada flew tail first); off = V68\n' % NF),
]


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    check = "--check" in sys.argv
    putback = "--putback" in sys.argv
    root = args[0] if args else "."
    p = os.path.join(root, "fps/v67/survival/ship_pilot.gd")
    if not os.path.isfile(p):
        print("MISSING FILE fps/v67/survival/ship_pilot.gd"); print("PATCH_NOSEFWD: FAIL (1)"); sys.exit(1)
    with open(p, "r", encoding="utf-8", newline="") as f:
        s = f.read()
    crlf = "\r\n" in s
    t = s.replace("\r\n", "\n")
    bad = 0
    for rel, after_line, line_start, ins in EDITS:
        if putback:
            if ins in t:
                t = t.replace(ins, "", 1); print("PUT BACK hook: %s" % ins.strip()[:60])
            else:
                print("SKIP (hook already out)")
            continue
        if ins in t:
            print("SKIP (already hooked): %s" % ins.strip()[:60]); continue
        if after_line is not None:
            n = t.count(after_line)
            if n != 1:
                print("ANCHOR %s: found %d times (want 1): %s" % (rel, n, after_line.strip()[:70])); bad += 1; continue
            t = t.replace(after_line, after_line + ins, 1)
        else:
            n = t.count(line_start)
            if n != 1:
                print("ANCHOR %s: found %d times (want 1): %s" % (rel, n, line_start.strip()[:70])); bad += 1; continue
            i = t.index(line_start)
            j = t.index("\n", i) + 1
            t = t[:j] + ins + t[j:]
        print("%s %s" % ("WOULD PATCH" if check else "PATCHED", rel))
    if not bad and not check:
        if crlf:
            t = t.replace("\n", "\r\n")
        with open(p, "w", encoding="utf-8", newline="") as f:
            f.write(t)
    print("PATCH_NOSEFWD: %s" % ("FAIL (%d)" % bad if bad else "OK"))
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
