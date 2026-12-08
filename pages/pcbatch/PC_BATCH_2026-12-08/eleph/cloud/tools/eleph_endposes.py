"""EDGECAPS_V68 Elephant: add the track-end spots ("ends") to the probe's pose file, per ride height. Model frame. Fiction: a video game.
Spots: 0.45 m off every open track end (both rows: z -11.381 rear, -2.552 / +2.569 facing the middle recess, +11.398 front), x from 6.9 to
9.65 m out in 0.25 m steps, plus 2 beside the outer face (x 9.45: 0.3 m inside the end and 0.1 m past it); standing (1.9) and crouched (1.15).
usage: python3 -I eleph_endposes.py <eleph_lockposes.json in> <out>"""
import json, sys
P = json.load(open(sys.argv[1]))
ends = [(-11.381, -1), (-2.552, 1), (2.569, -1), (11.398, 1)]
for g, G in P["grounds"].items():
    y = float(g); L = []
    for side in (-1, 1):
        for ze, s in ends:
            for h in (1.9, 1.15):
                for k in range(12):
                    L.append([round(side * (6.9 + 0.25 * k), 3), y, round(ze + s * 0.45, 3), h])
                L.append([round(side * 9.45, 3), y, round(ze - s * 0.3, 3), h])
                L.append([round(side * 9.45, 3), y, round(ze + s * 0.1, 3), h])
    G["ends"] = L
P["_doc"] = P.get("_doc", "") + " ends (EDGECAPS_V68 Elephant v3): %d spots per ride height at the open track ends (tools/eleph_endposes.py)." % len(L)
json.dump(P, open(sys.argv[2], "w"))
print({g: len(G["ends"]) for g, G in P["grounds"].items()})
