#!/usr/bin/env python3
"""CRUSHCOVER_V68 hook tool (Claude2, 9 Dec 2026). Fiction: a video game. Stdlib only; byte-exact; keeps the file's own line ends.
usage: python -I hook_crushcover_v68.py <TREE> --check | --apply | --remove
One line in fps/v66/crash/mgr.gd, func _crush, right after `var pp = _player_pos()`:
    if pp != null and load("res://fps/v68/crushcover/crushcover.gd").spared(game, c, box, _player()): pp = null   # CRUSHCOVER_V68 ...
--apply keeps the original next to this tool (hook_crushcover_v68.orig.gd + .put_back.json: sha256 before/after); --remove puts it back byte-exact
and prints the put-back row CRUSHCOVER-PUTBACK: PASS/FAIL."""
import hashlib, json, os, sys
REL = "fps/v66/crash/mgr.gd"
FUNC = "func _crush(c) -> void:"
ANCHOR = "\tvar pp = _player_pos()"
HOOK = '\tif pp != null and load("res://fps/v68/crushcover/crushcover.gd").spared(game, c, box, _player()): pp = null   # CRUSHCOVER_V68 (crushcover_v68): no crush through an intact hull (off: false, as before)'
MARK = "crushcover.gd\").spared("
HERE = os.path.dirname(os.path.abspath(__file__))
ORIG = os.path.join(HERE, "hook_crushcover_v68.orig.gd")
PB = os.path.join(HERE, "hook_crushcover_v68.put_back.json")
KNOWN = {"28 Nov main 4a44dd4": None}


def sha(b):
    return hashlib.sha256(b).hexdigest()


def plan(b):
    e = "\r\n" if b"\r\n" in b else "\n"
    t = b.decode("utf-8")
    if MARK in t:
        raise ValueError("already hooked")
    ls = t.split(e)
    f = [i for i, l in enumerate(ls) if l.rstrip() == FUNC]
    if len(f) != 1:
        raise ValueError("%r found %d times" % (FUNC, len(f)))
    end = next((j for j in range(f[0] + 1, len(ls)) if ls[j].startswith("func ") or ls[j].startswith("static func ")), len(ls))
    hits = [j for j in range(f[0] + 1, end) if ls[j].rstrip() == ANCHOR]
    if len(hits) != 1:
        raise ValueError("%r in _crush found %d times" % (ANCHOR, len(hits)))
    for need in ("var box: AABB = _local_box(c)", "func _player():"):
        if need not in t:
            raise ValueError("%r not in the file (the hook line uses it)" % need)
    ls.insert(hits[0] + 1, HOOK)
    return e.join(ls).encode("utf-8"), hits[0] + 2


def main():
    if len(sys.argv) != 3 or sys.argv[2] not in ("--check", "--apply", "--remove"):
        print(__doc__)
        return 2
    f = os.path.join(sys.argv[1], *REL.split("/"))
    b = open(f, "rb").read()
    mode = sys.argv[2]
    if mode == "--remove":
        if not os.path.exists(PB):
            print("CRUSHCOVER-PUTBACK: FAIL (no put-back record next to the tool)")
            return 1
        pb = json.load(open(PB))
        if sha(b) != pb["after"]:
            print("CRUSHCOVER-PUTBACK: FAIL (refused: %s changed since the hook, %s vs %s)" % (REL, sha(b)[:16], pb["after"][:16]))
            return 1
        o = open(ORIG, "rb").read()
        open(f, "wb").write(o)
        now = sha(open(f, "rb").read())
        ok = now == pb["before"] and MARK not in open(f, "rb").read().decode("utf-8")
        print("CRUSHCOVER-PUTBACK: %s (%s back to %s, hook line gone %s)" % ("PASS" if ok else "FAIL", REL, now[:16], ok))
        if ok:
            os.remove(ORIG)
            os.remove(PB)
        return 0 if ok else 1
    try:
        nb, line = plan(b)
    except ValueError as ex:
        print("CRUSHCOVER-HOOK %s: FAIL (%s base %s: %s)" % (mode[2:].upper(), REL, sha(b)[:16], ex))
        return 1
    if mode == "--check":
        print("CRUSHCOVER-HOOK CHECK: PASS (%s base %s: the hook goes at line %d; after %s)" % (REL, sha(b)[:16], line, sha(nb)[:16]))
        return 0
    open(ORIG, "wb").write(b)
    json.dump({"file": REL, "before": sha(b), "after": sha(nb)}, open(PB, "w"))
    open(f, "wb").write(nb)
    print("CRUSHCOVER-HOOK APPLY: PASS (%s %s -> %s, line %d)" % (REL, sha(b)[:16], sha(open(f, "rb").read())[:16], line))
    return 0


if __name__ == "__main__":
    sys.exit(main())
