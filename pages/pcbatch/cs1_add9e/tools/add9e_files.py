#!/usr/bin/env python3
"""CS1_ADD9e file swap (stdlib only). Row ADD9E-PUTBACK.
  python add9e_files.py <game root> --check | --apply | --remove
--apply : each target must be at a known base: ADD9c probe 2049c6f9 / ADD9b underfire ee71961b, or the ADD9d files (probe f44308e6 / underfire 90c83714).
          The base found is saved next to this tool (add9e_state.json, keyed by the root), and its bytes come from put_back/.
--remove: each target must be at its ADD9e sha; the saved base is copied back. Refuses (exit 2) otherwise. No --force."""
import hashlib, json, os, shutil, sys
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STATE = os.path.join(HERE, "tools", "add9e_state.json")
FILES = {
    "tests/v68/fortturret/probe_fort.gd": ["put_back/probe_fort_ADD9c_orig.gd", "put_back/probe_fort_ADD9d.gd"],
    "fps/v68/underfire/underfire.gd": ["put_back/underfire_ADD9b_orig.gd", "put_back/underfire_ADD9d.gd"],
}
def sha(p):
    return hashlib.sha256(open(p, "rb").read()).hexdigest() if os.path.isfile(p) else "missing"
def main():
    if len(sys.argv) != 3 or sys.argv[2] not in ("--check", "--apply", "--remove"):
        print(__doc__); return 1
    root, mode = os.path.abspath(sys.argv[1]), sys.argv[2]
    st = json.load(open(STATE)) if os.path.isfile(STATE) else {}
    mine = st.get(root, {})
    plan, bad, found = [], [], {}
    for rel, bases in FILES.items():
        tgt = os.path.join(root, rel); new = os.path.join(HERE, "game", rel); cur = sha(tgt)
        which = next((b for b in bases if sha(os.path.join(HERE, b)) == cur), None)
        state = "ADD9e" if cur == sha(new) else ("base " + which) if which else "other"
        print("  %s: %s (now %s, ADD9e %s)" % (rel, state, cur[:16], sha(new)[:16]))
        if mode == "--apply":
            if not which: bad.append(rel)
            else: plan.append((new, tgt)); found[rel] = which
        elif mode == "--remove":
            if state != "ADD9e" or rel not in mine: bad.append(rel)
            else: plan.append((os.path.join(HERE, mine[rel]), tgt))
    if mode == "--check":
        return 0
    tag = "ADD9E-APPLY" if mode == "--apply" else "ADD9E-PUTBACK"
    if bad:
        print("%s: FAIL (refused, nothing changed: %s)" % (tag, ", ".join(bad))); return 2
    for src, tgt in plan:
        shutil.copyfile(src, tgt)
    if mode == "--apply": st[root] = found
    else: st.pop(root, None)
    json.dump(st, open(STATE, "w"), indent=1)
    ok = all(sha(t) == sha(s) for s, t in plan)
    print("%s: %s" % (tag, "PASS" if ok else "FAIL"))
    return 0 if ok else 3
if __name__ == "__main__":
    sys.exit(main())
