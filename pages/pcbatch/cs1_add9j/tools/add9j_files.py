#!/usr/bin/env python3
"""CS1_ADD9j files (stdlib only). Row ADD9J-PUTBACK.
  python add9j_files.py <game root> --check | --apply | --remove [--to=9c|9d|9e|9f|9g|9h|9i]
Order: apply = this --apply, then hook_closein_v68.py --apply. remove = hook_closein_v68.py --remove, then this --remove.
ADD9j (PC 01:20Z "put-back pointed at a missing backup"): the 9e-9i tools kept their state INSIDE the unzipped package, so a fresh unzip lost it.
  - --apply accepts a tree at ANY earlier step (ADD9c..ADD9i files, closein files present or absent: no need to put 9f-9i back first) and saves what
    it found BESIDE the tree: <root>_add9j_putback/state.json (outside it, so the tree compares byte-identical). The bytes of every earlier version
    ship in put_back/.
  - --remove restores what --apply found. With no state (an old apply, a lost folder), give --to=<step> and it restores that step's set:
      9c: probe 2049c6f9, underfire ee71961b, no closein files      9d: probe f44308e6, underfire 90c83714, none
      9e: probe 350d945e, underfire 90c83714, none                  9f/9g/9h/9i: that package's probe, underfire, closein.gd, closein_v68.json
Refuses (exit 2) on any unknown sha. No --force."""
import hashlib, json, os, shutil, sys
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PB = os.path.join(HERE, "put_back")
FILES = {"probe": "tests/v68/fortturret/probe_fort.gd", "uf": "fps/v68/underfire/underfire.gd",
         "ci": "fps/v68/underfire/closein.gd", "cj": "data/v68/underfire/closein_v68.json"}
SETS = {
    "9c": {"probe": "probe_fort_ADD9c_orig.gd", "uf": "underfire_ADD9b_orig.gd", "ci": None, "cj": None},
    "9d": {"probe": "probe_fort_ADD9d.gd", "uf": "underfire_ADD9d.gd", "ci": None, "cj": None},
    "9e": {"probe": "probe_fort_ADD9e.gd", "uf": "underfire_ADD9d.gd", "ci": None, "cj": None},
    "9f": {"probe": "probe_fort_ADD9f.gd", "uf": "underfire_ADD9f.gd", "ci": "closein_ADD9f.gd", "cj": "closein_v68_ADD9f.json"},
    "9g": {"probe": "probe_fort_ADD9g.gd", "uf": "underfire_ADD9g.gd", "ci": "closein_ADD9f.gd", "cj": "closein_v68_ADD9f.json"},
    "9h": {"probe": "probe_fort_ADD9h.gd", "uf": "underfire_ADD9g.gd", "ci": "closein_ADD9h.gd", "cj": "closein_v68_ADD9h.json"},
    "9i": {"probe": "probe_fort_ADD9i.gd", "uf": "underfire_ADD9g.gd", "ci": "closein_ADD9i.gd", "cj": "closein_v68_ADD9h.json"},
}
def sha(p): return hashlib.sha256(open(p, "rb").read()).hexdigest() if os.path.isfile(p) else "missing"
def norm(p): return os.path.normcase(os.path.realpath(os.path.abspath(p))).rstrip("\\/")
def known(k):
    out = {}
    for st in SETS.values():
        if st[k]: out[sha(os.path.join(PB, st[k]))] = st[k]
    return out
def main():
    a = sys.argv[1:]
    to = next((x.split("=", 1)[1] for x in a if x.startswith("--to=")), None)
    a = [x for x in a if not x.startswith("--to=")]
    if len(a) != 2 or a[1] not in ("--check", "--apply", "--remove") or (to is not None and to not in SETS):
        print(__doc__); return 1
    root, mode = norm(a[0]), a[1]
    side = root + "_add9j_putback"; sj = os.path.join(side, "state.json")
    tag = "ADD9J-APPLY" if mode == "--apply" else "ADD9J-PUTBACK"
    found, bad, plan = {}, [], []
    for k, rel in FILES.items():
        tgt = os.path.join(root, rel); new = os.path.join(HERE, "game", rel); cur = sha(tgt)
        kn = known(k)
        what = "absent" if cur == "missing" else kn.get(cur)
        same = cur == sha(new)
        print("  %s: %s%s (now %s, ADD9j %s)" % (rel, what or ("ADD9j" if same else "UNKNOWN"), " = ADD9j bytes" if same and what else "", cur[:16], sha(new)[:16]))
        if mode == "--apply":
            # only the probe changes in ADD9j; the others are 9i bytes. A probe already at ADD9j = applied before.
            if what is None or (k == "probe" and same): bad.append(rel + (" (already ADD9j)" if same else " (unknown sha)"))
            else: found[k] = what; plan.append(("copy", new, tgt))
        elif mode == "--remove":
            if not same: bad.append(rel + " (not ADD9j bytes)")
    if mode == "--check":
        return 0
    if mode == "--remove":
        bp = os.path.join(root, "fps/merge02/brain.gd")
        if os.path.isfile(bp) and b"CLOSEIN_V68" in open(bp, "rb").read():
            bad.append("brain.gd still hooked (run hook_closein_v68.py --remove first)")
        if os.path.isfile(sj): target = json.load(open(sj))
        elif to: target = {k: (v if v else "absent") for k, v in SETS[to].items()}
        else:
            print("%s: FAIL (refused: no saved state at %s; give --to=<step>, e.g. --to=9e)" % (tag, sj)); return 2
        for k, rel in FILES.items():
            v = target.get(k, "absent")
            plan.append(("del", None, os.path.join(root, rel)) if v == "absent" else ("copy", os.path.join(PB, v), os.path.join(root, rel)))
    if bad:
        print("%s: FAIL (refused, nothing changed: %s)" % (tag, ", ".join(bad))); return 2
    made = []
    for op, src, tgt in plan:
        if op == "copy":
            d = os.path.dirname(tgt); miss = []
            while not os.path.isdir(d): miss.append(d); d = os.path.dirname(d)
            made += [os.path.relpath(m, root).replace("\\", "/") for m in miss]
            os.makedirs(os.path.dirname(tgt), exist_ok=True); shutil.copyfile(src, tgt)
        else:
            os.remove(tgt)
    if mode == "--remove":
        # folders --apply made (state), else (--to) empty parents of deleted files, deepest first; never the root itself
        dirs = target.get("_made_dirs") if os.path.isfile(sj) else None
        if dirs is None:
            dirs = []
            for op, src, tgt in plan:
                d = os.path.dirname(tgt)
                while norm(d) != root and d.startswith(root): dirs.append(os.path.relpath(d, root)); d = os.path.dirname(d)
        for d in sorted(set(dirs), key=lambda x: -x.count("/") - x.count("\\")):
            dd = os.path.join(root, d)
            if os.path.isdir(dd) and not os.listdir(dd): os.rmdir(dd)
    if mode == "--apply":
        found["_made_dirs"] = made
        os.makedirs(side, exist_ok=True); json.dump(found, open(sj, "w"), indent=1)
    elif os.path.isfile(sj):
        os.remove(sj)
        if not os.listdir(side): os.rmdir(side)
    ok = all((sha(t) == sha(s)) if op == "copy" else not os.path.exists(t) for op, s, t in plan)
    print("%s: %s%s" % (tag, "PASS" if ok else "FAIL", (" (state beside the tree: %s)" % sj) if mode == "--apply" else ""))
    return 0 if ok else 3
if __name__ == "__main__":
    sys.exit(main())
