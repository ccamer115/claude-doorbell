#!/usr/bin/env python3
"""CC2 selftest helper: find each switch's real reader in the tree (playsafe_gate.reader_for) and write tests/_cc2/readers.json. Fiction: a video game.
usage: readers.py <tree> <playsafe_gate.py dir> <switches.tsv>"""
import json, os, sys
tree, gdir, tsv = sys.argv[1:4]
sys.path.insert(0, gdir)
import playsafe_gate as pg
names = [l.split("\t")[0] for l in open(tsv) if l.strip() and not l.startswith("#")]
sw = {f: j for f, j, *_ in pg.switches(tree, "393f73b8")}
cache = {f: open(f, encoding="utf-8", errors="replace").read() for f in pg.gd_files(tree)}
out, miss = [], []
for n in names:
    j = sw.get(n)
    if j is None:
        miss.append(n + " (no data flag)")
        continue
    rf, fn, arg, how = pg.reader_for(tree, n, j, cache)
    if not fn:
        miss.append("%s (%s)" % (n, how))
        continue
    out.append({"name": n, "reader": "res://" + rf, "fn": fn, "arg": n if arg else ""})
os.makedirs(os.path.join(tree, "tests", "_cc2"), exist_ok=True)
json.dump(out, open(os.path.join(tree, "tests", "_cc2", "readers.json"), "w"), indent=1)
print("READERS %d found, %d missing: %s" % (len(out), len(miss), "; ".join(miss) or "-"))
