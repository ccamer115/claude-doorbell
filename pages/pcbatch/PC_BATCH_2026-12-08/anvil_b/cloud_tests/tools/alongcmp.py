"""EDGECAPS_V68 ANVIL_b: compare deckwalk ALONG runs (alongdbg=1) of a caps arm with the caps-off arm. A run the world blocks with caps off
(a landing face at the ring vertex) is not the walk-up's doing; the walk-up must not block any run that caps off lets through.
python3 alongcmp.py <off.log> <arm.log>"""
import sys
def rd(f):
    d = {}
    for l in open(f):
        if l.startswith("ALONGRUN "):
            q = l[9:].strip().split("|")
            d[tuple(q[:4])] = (int(q[4]), [float(v) for v in q[5].split()] + ([int(q[6])] if len(q) > 6 else []))
    return d
o, b = rd(sys.argv[1]), rd(sys.argv[2])
kinds = {}
for k, (ok, e) in b.items():
    kind = "gap" if " gap " in k[1] else "end"
    r = kinds.setdefault(kind, [0, 0, 0, 0, []])
    r[0] += 1; r[1] += ok; r[2] += o[k][0]
    if o[k][0] and not ok: r[3] += 1; r[4].append((k, e, o[k][1]))
for kind, r in kinds.items():
    print("ALONGCMP %s: %d runs; arm got past %d, caps off got past %d; blocked by the arm where caps off got past: %d" % (kind, r[0], r[1], r[2], r[3]))
    for x in r[4][:6]: print("   ", x)
