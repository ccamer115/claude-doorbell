#!/usr/bin/env python3
"""check_names.py (CRV17C P1): every REACH_* switch named in the given docs must exist in the cut tree.
Fiction: a video game. Tooling only, read-only.

  python3 -I check_names.py --tree <cut tree> <doc.md> [<doc.md> ...]

A name exists when it is REACH_<flag upper> for a flag in data/v70/*.json, or the literal string appears in a .gd under fps/ sim/
client/ (env-only switches such as REACH_N18_V70 if its data has no flags block). For data flags the default (ON/OFF) is printed,
so a doc that says "ON in this build" can be checked by eye. Prints CHECKNAMES RESULT PASS|RED; exit 1 on any UNKNOWN name.
"""
import argparse, json, os, re, sys

# names that only exist on the PC's own trees (not in v3 + main 895bbfae): reported OK, marked PC-only, when the tree lacks them.
# On the PC cut tree they are found the normal way. Add more with --pc-only NAME.
PC_ONLY = {"REACH_N18_V70": "PC main be98dcaf (N18 storm fix)", "REACH_WRECKDIG_V70": "STACK_CHECK/wreckdig_v70, landed by the PC"}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--tree", required=True)
    ap.add_argument("--pc-only", action="append", default=[], help="extra PC-only switch name")
    ap.add_argument("docs", nargs="+")
    a = ap.parse_args()
    tree = os.path.abspath(a.tree)
    flags = {}
    ddir = os.path.join(tree, "data", "v70")
    for f in sorted(os.listdir(ddir)):
        if f.endswith(".json"):
            try:
                d = json.load(open(os.path.join(ddir, f), encoding="utf-8"))
            except Exception:
                continue
            for k, v in ((d.get("flags") or {}) if isinstance(d, dict) else {}).items():
                flags["REACH_" + k.upper()] = v
    code = []
    for dd in ("fps", "sim", "client"):
        for root, _, files in os.walk(os.path.join(tree, dd)):
            for f in files:
                if f.endswith(".gd"):
                    code.append(open(os.path.join(root, f), encoding="utf-8", errors="replace").read())
    code = "\n".join(code)
    bad = n = 0
    for doc in a.docs:
        names = sorted(set(re.findall(r"REACH_[A-Z0-9_]+", open(doc, encoding="utf-8", errors="replace").read())))
        print("CHECKNAMES %s: %d switch name(s)" % (os.path.basename(doc), len(names)))
        for nm in names:
            n += 1
            if nm in flags:
                v = "OK data default %s" % ("ON" if flags[nm] is True else "OFF" if flags[nm] is False else flags[nm])
            elif nm in code:
                v = "OK (env read in code, no data flag)"
            elif nm in PC_ONLY or nm in a.pc_only:
                v = "OK PC-only, not in this tree (%s)" % PC_ONLY.get(nm, "--pc-only")
            else:
                v = "UNKNOWN (not in this tree)"
                bad += 1
            print("CHECKNAMES   %-34s %s" % (nm, v))
    print("CHECKNAMES RESULT %s: %d name(s), %d unknown" % ("PASS" if bad == 0 else "RED", n, bad))
    return 0 if bad == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
