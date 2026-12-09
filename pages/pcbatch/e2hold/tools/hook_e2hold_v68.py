#!/usr/bin/env python3
"""E2HOLD_V68 hook tool (Claude2, 9 Dec 2026). Fiction: a video game. Stdlib only; byte-exact; keeps each file's own line ends.
usage: python -I hook_e2hold_v68.py <TREE> --check | --apply | --remove
4 marked lines ("E2HOLD_V68"), placed by text anchors (never line numbers):
  fps/v66/crash/deadstick.gd  static func tick: after `var s: Dictionary = AirDmg.st(c)` -> parked hold (parkhold_v68)
  fps/v66/crash/mgr.gd        func _crush: after `if control_no_crush or game == null:` / `return` -> a held craft crushes nobody (parkhold_v68)
                              after the soldier loop's `riding(sd):` / `continue` -> a soldier aboard is left out (aboardcrush_v68)
                              after `var pp = _player_pos()` -> the player aboard is left out (aboardcrush_v68)
Works with or without CRUSHCOVER_V68's line (also after `var pp = _player_pos()`; ours goes first). Remove in the reverse order of apply.
--apply keeps the originals next to this tool (hook_e2hold_v68.orig/ + .put_back.json); --remove puts them back byte-exact: row E2HOLD-PUTBACK."""
import hashlib, json, os, shutil, sys
E = 'load("res://fps/v68/e2hold/e2hold.gd")'
MARK = "E2HOLD_V68"
PLAN = {
    "fps/v66/crash/deadstick.gd": [
        ("static func tick(c, dt: float, cmd: Dictionary) -> bool:", ["\tvar s: Dictionary = AirDmg.st(c)"],
         "\tif %s.parked_hold(c, s): return true   # E2HOLD_V68 (parkhold_v68): disabled while parked: no dead-stick motion, straight to the parked branch (off: false)" % E),
    ],
    "fps/v66/crash/mgr.gd": [
        ("func _crush(c) -> void:", ["\tif control_no_crush or game == null:", "\t\treturn"],
         "\tif %s.held(c): return   # E2HOLD_V68 (parkhold_v68): a craft held where it was parked did not fall: it crushes nobody (off: false)" % E),
        ("func _crush(c) -> void:", ['\t\t\tif load("res://fps/v58/crew_v58.gd").riding(sd):', "\t\t\t\tcontinue"],
         "\t\t\tif %s.aboard(c, sd): continue   # E2HOLD_V68 (aboardcrush_v68): aboard this craft: carried by it, not crushed by it (off: false)" % E),
        ("func _crush(c) -> void:", ["\tvar pp = _player_pos()"],
         "\tif pp != null and %s.aboard(c, _player()): pp = null   # E2HOLD_V68 (aboardcrush_v68): the player walking inside this craft is not crushed by it (off: false)" % E),
    ],
}
HERE = os.path.dirname(os.path.abspath(__file__))
ORIG = os.path.join(HERE, "hook_e2hold_v68.orig")
PB = os.path.join(HERE, "hook_e2hold_v68.put_back.json")


def sha(b):
    return hashlib.sha256(b).hexdigest()


def plan(rel, b):
    e = "\r\n" if b"\r\n" in b else "\n"
    t = b.decode("utf-8")
    if MARK in t:
        raise ValueError("already hooked")
    ls = t.split(e)
    out = []
    for func, anchor, hook in PLAN[rel]:
        f = [i for i, l in enumerate(ls) if l.rstrip() == func]
        if len(f) != 1:
            raise ValueError("%r found %d times" % (func, len(f)))
        end = next((j for j in range(f[0] + 1, len(ls)) if ls[j].startswith("func ") or ls[j].startswith("static func ")), len(ls))
        hits = [j for j in range(f[0] + 1, end - len(anchor) + 1) if all(ls[j + k].rstrip() == anchor[k] for k in range(len(anchor)))]
        if len(hits) != 1:
            raise ValueError("%r in %s found %d times" % (anchor[0], func, len(hits)))
        at = hits[0] + len(anchor)
        ls.insert(at, hook)
        out.append(at + 1)
    return e.join(ls).encode("utf-8"), out


def main():
    if len(sys.argv) != 3 or sys.argv[2] not in ("--check", "--apply", "--remove"):
        print(__doc__)
        return 2
    tree, mode = sys.argv[1], sys.argv[2]
    if mode == "--remove":
        if not os.path.exists(PB):
            print("E2HOLD-PUTBACK: FAIL (no put-back record next to the tool)")
            return 1
        pb = json.load(open(PB))
        bad = []
        for rel, x in pb.items():
            cur = sha(open(os.path.join(tree, *rel.split("/")), "rb").read())
            if cur != x["after"]:
                bad.append("%s changed since the hook (%s vs %s; remove later hooks first)" % (rel, cur[:16], x["after"][:16]))
        if bad:
            print("E2HOLD-PUTBACK: FAIL (refused, nothing changed: %s)" % "; ".join(bad))
            return 1
        ok = True
        for rel, x in pb.items():
            f = os.path.join(tree, *rel.split("/"))
            open(f, "wb").write(open(os.path.join(ORIG, rel.replace("/", "__")), "rb").read())
            nb = open(f, "rb").read()
            ok = ok and sha(nb) == x["before"] and MARK not in nb.decode("utf-8")
        print("E2HOLD-PUTBACK: %s (%s back to their base sha, hook lines gone %s)" % ("PASS" if ok else "FAIL", ", ".join(pb.keys()), ok))
        if ok:
            shutil.rmtree(ORIG)
            os.remove(PB)
        return 0 if ok else 1
    res = {}
    for rel in PLAN:
        f = os.path.join(tree, *rel.split("/"))
        b = open(f, "rb").read()
        try:
            nb, lines = plan(rel, b)
        except ValueError as ex:
            print("E2HOLD-HOOK %s: FAIL (%s base %s: %s; nothing written)" % (mode[2:].upper(), rel, sha(b)[:16], ex))
            return 1
        res[rel] = (b, nb, lines)
    if mode == "--check":
        print("E2HOLD-HOOK CHECK: PASS (%s)" % "; ".join("%s base %s: lines %s" % (r, sha(v[0])[:16], v[2]) for r, v in res.items()))
        return 0
    os.makedirs(ORIG, exist_ok=True)
    pb = {}
    for rel, (b, nb, lines) in res.items():
        open(os.path.join(ORIG, rel.replace("/", "__")), "wb").write(b)
        open(os.path.join(tree, *rel.split("/")), "wb").write(nb)
        pb[rel] = {"before": sha(b), "after": sha(nb)}
    json.dump(pb, open(PB, "w"), indent=1)
    print("E2HOLD-HOOK APPLY: PASS (%s)" % "; ".join("%s %s -> %s lines %s" % (r, sha(v[0])[:16], sha(v[1])[:16], v[2]) for r, v in res.items()))
    return 0


if __name__ == "__main__":
    sys.exit(main())
