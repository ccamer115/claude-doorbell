#!/usr/bin/env python3
"""CS1_ADD9d file swap (stdlib only). Row ADD9D-PUTBACK.
  python add9d_files.py <game root> --check | --apply | --remove
--apply : each target must be at its BASE sha (ADD9c probe, ADD9b underfire); copies the ADD9d file in.
--remove: each target must be at its ADD9d sha; copies the base file back from put_back/.
Refuses (exit 2) on any other sha. No --force."""
import hashlib, os, shutil, sys
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FILES = [
    ("tests/v68/fortturret/probe_fort.gd", "put_back/probe_fort_ADD9c_orig.gd"),
    ("fps/v68/underfire/underfire.gd", "put_back/underfire_ADD9b_orig.gd"),
]
def sha(p):
    return hashlib.sha256(open(p, "rb").read()).hexdigest() if os.path.isfile(p) else "missing"
def main():
    if len(sys.argv) != 3 or sys.argv[2] not in ("--check", "--apply", "--remove"):
        print(__doc__); return 1
    root, mode = sys.argv[1], sys.argv[2]
    plan, bad = [], []
    for rel, orig in FILES:
        tgt = os.path.join(root, rel)
        new = os.path.join(HERE, "game", rel)
        base = os.path.join(HERE, orig)
        cur, s_new, s_base = sha(tgt), sha(new), sha(base)
        state = "ADD9d" if cur == s_new else "base" if cur == s_base else "other"
        print("  %s: %s (now %s, base %s, ADD9d %s)" % (rel, state, cur[:16], s_base[:16], s_new[:16]))
        if mode == "--apply":
            if state != "base": bad.append(rel)
            else: plan.append((new, tgt))
        elif mode == "--remove":
            if state != "ADD9d": bad.append(rel)
            else: plan.append((base, tgt))
    if mode == "--check":
        return 0
    if bad:
        print("ADD9D-%s: FAIL (refused, nothing changed: %s)" % ("APPLY" if mode == "--apply" else "PUTBACK", ", ".join(bad))); return 2
    for src, tgt in plan:
        shutil.copyfile(src, tgt)
    ok = all(sha(t) == sha(s) for s, t in plan)
    print("ADD9D-%s: %s" % ("APPLY" if mode == "--apply" else "PUTBACK", "PASS" if ok else "FAIL"))
    return 0 if ok else 3
if __name__ == "__main__":
    sys.exit(main())
