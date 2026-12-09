#!/usr/bin/env python3
"""CS1_ADD9i files (stdlib only). Row ADD9I-PUTBACK. If ADD9f, ADD9g or ADD9h is applied, remove it first with its own tools (closein.gd present = refused). Order:
  apply : add9i_files.py --apply, then hook_closein_v68.py --apply
  remove: hook_closein_v68.py --remove, then add9i_files.py --remove
  python add9i_files.py <game root> --check | --apply | --remove
Swapped files must be at a known base (probe: ADD9c 2049c6f9 / ADD9d f44308e6 / ADD9e 350d945e; underfire.gd: ADD9b ee71961b / ADD9d+e 90c83714).
New files (closein.gd, closein_v68.json) must not exist at --apply; --remove deletes them only if unchanged. The base found is saved in
add9i_state.json next to this tool (keyed by the root); --remove writes it back byte-exact. Refuses (exit 2) otherwise. No --force."""
import hashlib, json, os, shutil, sys
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STATE = os.path.join(HERE, "tools", "add9i_state.json")
SWAP = {
    "tests/v68/fortturret/probe_fort.gd": ["put_back/probe_fort_ADD9c_orig.gd", "put_back/probe_fort_ADD9d.gd", "put_back/probe_fort_ADD9e.gd"],
    "fps/v68/underfire/underfire.gd": ["put_back/underfire_ADD9b_orig.gd", "put_back/underfire_ADD9d.gd"],
}
NEW = ["fps/v68/underfire/closein.gd", "data/v68/underfire/closein_v68.json"]
def sha(p):
    return hashlib.sha256(open(p, "rb").read()).hexdigest() if os.path.isfile(p) else "missing"
def main():
    if len(sys.argv) != 3 or sys.argv[2] not in ("--check", "--apply", "--remove"):
        print(__doc__); return 1
    root, mode = os.path.abspath(sys.argv[1]), sys.argv[2]
    st = json.load(open(STATE)) if os.path.isfile(STATE) else {}
    mine = st.get(root, {})
    tag = "ADD9I-APPLY" if mode == "--apply" else "ADD9I-PUTBACK"
    plan, dels, bad, found = [], [], [], {}
    for rel, bases in SWAP.items():
        tgt = os.path.join(root, rel); new = os.path.join(HERE, "game", rel); cur = sha(tgt)
        which = next((b for b in bases if sha(os.path.join(HERE, b)) == cur), None)
        state = "ADD9i" if cur == sha(new) else ("base " + which) if which else "other"
        print("  %s: %s (now %s, ADD9i %s)" % (rel, state, cur[:16], sha(new)[:16]))
        if mode == "--apply":
            if not which: bad.append(rel)
            else: plan.append((new, tgt)); found[rel] = which
        elif mode == "--remove":
            if state != "ADD9i" or rel not in mine: bad.append(rel)
            else: plan.append((os.path.join(HERE, mine[rel]), tgt))
    for rel in NEW:
        tgt = os.path.join(root, rel); new = os.path.join(HERE, "game", rel); cur = sha(tgt)
        print("  %s: %s" % (rel, "absent" if cur == "missing" else "ADD9i" if cur == sha(new) else "other " + cur[:16]))
        if mode == "--apply":
            if cur != "missing": bad.append(rel)
            else: plan.append((new, tgt))
        elif mode == "--remove":
            if cur != sha(new): bad.append(rel)
            else: dels.append(tgt)
    if mode == "--check":
        return 0
    if mode == "--remove" and os.path.isfile(os.path.join(root, "fps/merge02/brain.gd")):
        if b"CLOSEIN_V68" in open(os.path.join(root, "fps/merge02/brain.gd"), "rb").read():
            bad.append("fps/merge02/brain.gd still hooked (run hook_closein_v68.py --remove first)")
    if bad:
        print("%s: FAIL (refused, nothing changed: %s)" % (tag, ", ".join(bad))); return 2
    for src, tgt in plan:
        os.makedirs(os.path.dirname(tgt), exist_ok=True)
        shutil.copyfile(src, tgt)
    for tgt in dels:
        os.remove(tgt)
        dd = os.path.dirname(tgt)
        if os.path.isdir(dd) and not os.listdir(dd): os.rmdir(dd)
    if mode == "--apply": st[root] = found
    else: st.pop(root, None)
    json.dump(st, open(STATE, "w"), indent=1)
    ok = all(sha(t) == sha(s) for s, t in plan) and not any(os.path.exists(t) for t in dels)
    print("%s: %s" % (tag, "PASS" if ok else "FAIL"))
    return 0 if ok else 3
if __name__ == "__main__":
    sys.exit(main())
