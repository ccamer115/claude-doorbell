#!/usr/bin/env python3
"""Q14R4 T8: compare an ERRSWEEP groups json (R2D classify.py output) with the R2D baseline groups json.
Key = (kind, message, function + script path) with the line number dropped (the stack moved lines). Prints NEW / GONE / KEPT groups.
Usage: compare_r2d.py <baseline.groups.json> <run.groups.json>. Fiction: a video game."""
import json, re, sys
def load(p):
    d = json.load(open(p)); out = {}
    for cls in ("code", "asset"):
        for row in d[cls]:
            n, kind, msg, fr = row
            k = (kind, msg, re.sub(r':\d+$', '', fr))
            out[k] = out.get(k, [0, cls]); out[k][0] += n
    return out
b, r = load(sys.argv[1]), load(sys.argv[2])
new = sorted([(v[0], v[1], k) for k, v in r.items() if k not in b], key=lambda x: -x[0])
gone = sorted([(v[0], v[1], k) for k, v in b.items() if k not in r], key=lambda x: -x[0])
print("COMPARE baseline groups %d, run groups %d: NEW %d (code %d), GONE %d (code %d), KEPT %d" % (len(b), len(r), len(new), sum(1 for x in new if x[1] == "code"), len(gone), sum(1 for x in gone if x[1] == "code"), len(set(b) & set(r))))
for n, cls, k in new:
    if cls == "code":
        print("NEW  %-5s %6d  %-12s %s  @ %s" % (cls, n, k[0], k[1][:150], k[2]))
for n, cls, k in new:
    if cls == "asset":
        print("NEW  %-5s %6d  %-12s %s  @ %s" % (cls, n, k[0], k[1][:150], k[2]))
for n, cls, k in gone:
    if cls == "code":
        print("GONE %-5s %6d  %-12s %s  @ %s" % (cls, n, k[0], k[1][:150], k[2]))
