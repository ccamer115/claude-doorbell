"""EDGECAPS_V68 e2b: variants of the delivered vulture_v68.json (E2) for the lock the PC found at (1.25, 4.0, -10.5) (the slot fill's open
upright corner at (1.25, 4.0..4.908, -10.85)). Fiction: a video game.
usage: python3 -I e2b_variant.py <vulture_v68.json> <corner|trim|trimb|final> <out json>
  corner  + a true cylinder r 0.04 on the slot fill's open upright corner (1.25, 4.0..4.9076, -10.85)
  trim    the slot fill's mouth pulled back 7 cm to z -10.92, flush with the upper console's (t1_29) front face, its top still on the wedge's slope;
          the console corner cylinder (1.25, z -10.92, was y 5.02..5.88 on t1_29's corner) carried down to the floor (y 4.0..5.88) over the fill's corner;
          the wedge's +x edge cylinder carried on to z -10.92
  final   (= final_s28_notch) trim + fills under the 2 long seat blocks on their own outlines + cylinders on their open corners + the ceiling
          notch's lower edges + the upper console's leaning edge (r 0.028); every cylinder centred on the drawn
          (bevelled) edge and none proud of a drawn or filled surface by more than 4 cm (the shipped e2b file)"""
import json, sys, math
src, var, out = sys.argv[1:4]
V = json.load(open(src))
def up_cyl(x, y0, y1, z):
    return {"kind": "cylinder", "r": 0.04, "h": round(y1 - y0, 6), "xf": [0.0, 0.0, -1.0, 0.0, 1.0, 0.0, 1.0, -0.0, 0.0, x, round((y0 + y1) / 2, 6), z]}
SLOPE = (4.9076 - 4.0) / (10.85 - 9.1431)   # the wedge's +x top edge: y 4.0 at z -9.1431 up to 4.9076 at z -10.85
if var == "corner":
    fill = [e for e in V["walk_add"] if e["name"] == "e2_console_slot_fill"][0]
    V["walk_caps"].append({"name": "e2_slotfill_corner", "needs": fill["needs"], "caps": [up_cyl(1.25, 4.0, 4.9076, -10.85)],
                           "why": "e2b: the slot fill's open upright corner held a standing player (PC desert row 34: walk 292.5 deg from (0.3, 4.0, -8.9))"})
elif var in ("trim", "trimb") or var.startswith("final"):
    zt = -10.92; yt = round(4.0 + (-9.1431 - zt) * SLOPE, 4)
    fill = [e for e in V["walk_add"] if e["name"] == "e2_console_slot_fill"][0]
    P = fill["pieces"][0]
    for q in P:
        if abs(q[2] + 10.85) < 1e-6:
            q[2] = zt
            if q[1] > 4.5: q[1] = yt
    fill["why"] += "; e2b: mouth at z -10.92, flush with the upper console's front (its open corner held a standing player on the PC)"
    for e in V["walk_caps"]:
        for c in e["caps"]:
            o = c["xf"][9:]
            if e["name"] == "e2_console_corner" and abs(o[0] - 1.25) < 1e-6 and abs(o[2] + 10.92) < 1e-6:
                c.update(up_cyl(1.25, 4.0, 5.8768, -10.92))
            if e["name"] == "e2_wedge_edge" and abs(o[0] - 0.7) < 1e-6 and o[2] > -10.5:   # the +x wedge edge: (0.7, 4.0, -9.1431) -> (0.7, yt, zt)
                a = (0.7, 4.0, -9.1431); b = (0.7, yt, zt)
                if var.startswith("final") and "wfull" in var.split("_"):   # on to the landing (0.7, 5.2, -11.4) as the -x edge, over the fill's top
                    b = (0.7, 5.2, -9.1431 - 1.2 / SLOPE)
                L = math.dist(a, b); u = [(b[k] - a[k]) / L for k in range(3)]
                c["h"] = round(L, 6)
                c["xf"] = [0.0, -u[2], u[1], 0.0, u[1], u[2], 1.0, 0.0, 0.0] if False else c["xf"][:9]
                c["xf"] = c["xf"] + [0.7, round((a[1] + b[1]) / 2, 6), round((a[2] + b[2]) / 2, 6)]
    V["e2b"] = "trim"
    if var == "trimb":   # (superseded by final) + the seat blocks: fill the 0.41 m slot under each (floor to the seat's underside, flush with its front), true cylinders r 0.04
        # on their open front corners, floor to the seat front's top (the sweep's -x lock: (-2.19, 4.0, -10.23) under t1_8's -z front corner)
        seats = [("t1_7", [2.44, 4.41, -10.01], [3.05, 5.4, -3.25], [(2.44, -10.01), (2.44, -3.25)]),
                 ("t1_8", [-3.05, 4.41, -10.01], [-2.44, 5.4, -3.25], [(-2.44, -10.01)]),
                 ("t1_37", [-2.65, 4.41, -3.5], [-2.05, 5.4, -2.87], [(-2.05, -3.5), (-2.05, -2.87)])]
        for nm, lo, hi, corners in seats:
            pts = []
            for x in (lo[0], hi[0]):
                for y in (3.95, 4.42):
                    for z in (lo[2], hi[2]):
                        pts.append([x, y, z])
            V["walk_add"].append({"name": "e2_seat_slot_fill_" + nm, "needs": [[lo, hi]], "pieces": [pts],
                "why": "e2b: the 0.41 m slot under the seat block %s (lower than any body: nobody can be in it) filled flush with the seat's front; a body's foot sphere caught under its front corner edge" % nm})
            V["walk_caps"].append({"name": "e2_seat_corner_" + nm, "needs": [[lo, hi]], "caps": [up_cyl(c[0], 4.0, 4.49, c[1]) for c in corners],
                "why": "e2b: true cylinders r 0.04 on the seat block's open front corners (upright, floor to the seat front's top 4.49)"})
        V["e2b"] = "trimb"
    flags = var.split("_")[1:] if var.startswith("final") else []
    if var == "final":
        flags = ["s28", "notch"]   # the shipped e2b: the leaning edge's cylinder r 0.028 (no ridge on the console's face), the notch edges capped
    if var.startswith("final"):   # e2b as shipped: trim + seat fills on the seats' own outlines + every cylinder centred on the drawn (bevelled) edge,
        # none proud of a drawn or filled surface by more than 4 cm (tools/capproud.py; Claude1 09:42Z conditions)
        R43 = {"t1_7": ([2.44, 4.41, -10.01], [3.0499, 5.4, -3.25], [(2.44, -9.9901), (2.4599, -10.01), (2.98, -10.01), (3.0, -9.9901), (3.0, -3.2705), (2.98, -3.25), (2.4599, -3.25), (2.44, -3.2705)],
                          [(2.45, -10.0), (2.45, -3.26)]),
               "t1_8": ([-3.05, 4.41, -10.01], [-2.4401, 5.4, -3.25], [(-2.4401, -9.9901), (-2.46, -10.01), (-2.98, -10.01), (-3.0, -9.9901), (-3.0, -3.2705), (-2.98, -3.25), (-2.46, -3.25), (-2.4401, -3.2705)],
                          [(-2.45, -10.0)]),
               }
        # (the 3rd seat block t1_37, x -2.65..-2.05 z -3.5..-2.87, is left as drawn: no lock was found there with or without the fix, and a fill
        # there held bodies 3 cm further from the end troop seat at z -3.55 (the walk test's seat route stopped 0.28 m short, was within 0.25))
        for nm, (lo, hi, ring, corners) in R43.items():
            V["walk_add"].append({"name": "e2_seat_slot_fill_" + nm, "needs": [[lo, hi]], "pieces": [[[x, y, z] for (x, z) in ring for y in (3.95, 4.43)]],
                "why": "e2b: the 0.41 m slot under the seat block %s (floor to the seat's underside; lower than any body, so nobody can be in it) filled on the seat's own bevelled outline; a foot sphere caught under the seat's front corner (sweep lock (-2.19, 4.0, -10.23) under t1_8)" % nm})
            V["walk_caps"].append({"name": "e2_seat_corner_" + nm, "needs": [[lo, hi]], "caps": [up_cyl(c[0], 4.0, 4.49, c[1]) for c in corners],
                "why": "e2b: true cylinders r 0.04 on the seat block's open corners, centred on the 2 cm corner bevel, floor to the seat front's top 4.49"})
        for e in V["walk_caps"]:
            keep = []
            for c in e["caps"]:
                o = c["xf"][9:]
                if e["name"] == "e2_console_corner" and abs(o[0] - 1.3) < 1e-6:          # lower console t1_28: onto its 4 cm corner bevel
                    c.update(up_cyl(1.32, 4.0, 5.1, -11.05))
                if e["name"] == "e2_console_corner" and abs(o[0] - 1.25) < 1e-6:         # upper console t1_29 leans back 14 deg: upright below it, along its edge above
                    c.update(up_cyl(1.25, 4.0, 5.149 if "bridge" in flags else yt, -10.92))                                     # on the fill's mouth corner, floor to the fill's top
                    a = (1.27, 5.144, -10.938); b2 = (1.27, 5.843, -11.112)
                    L = math.dist(a, b2); u = [(b2[k] - a[k]) / L for k in range(3)]
                    rs = [int(f[1:]) / 1000.0 for f in flags if f[:1] == "s" and f[1:].isdigit()]
                    if "noslant" not in flags: keep.append({"kind": "cylinder", "r": rs[0] if rs else 0.04, "h": round(L, 6), "xf": [1.0, 0.0, 0.0, 0.0, round(u[1], 6), round(u[2], 6), 0.0, round(-u[2], 6), round(u[1], 6),
                                 1.27, round((a[1] + b2[1]) / 2, 6), round((a[2] + b2[2]) / 2, 6)]})
                if e["name"] == "e2_door_jamb" and abs(o[2] + 11.74) < 1e-6:           # the cockpit-side jamb edge ends at y 6.5 (the wall above steps back to z -11.6)
                    c.update(up_cyl(o[0], 5.2, 6.5, -11.74))
            e["caps"] += keep
        if "notch" in flags:   # the ceiling notch over the stair wedge: its two lower edges (x +-0.7, y 6.5, z -8.843..-11.6), where a standing head meets the side ceilings
            V["walk_caps"].append({"name": "e2_notch_edge", "needs": [[[0.7, 6.5, -11.6], [3.24, 6.64, -8.843]], [[-3.24, 6.5, -11.6], [-0.7, 6.64, -8.843]]],
                "caps": [{"kind": "cylinder", "r": 0.04, "h": 2.757, "xf": [1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, -1.0, 0.0, x, 6.5, -10.2215]} for x in (0.7, -0.7)],
                "why": "e2b: the ceiling notch's lower edges over the stair wedge (a standing body walking up the wedge at x +-0.35 met them with its head: (0.35, 4.95, -10.84) 7 of 8 dead)"})
        if "lip" in flags:   # the fill mouth's top edge (x 0.7..1.25 at y yt, z -10.92), joining the wedge edge's end and the console corner's top
            V["walk_caps"].append({"name": "e2_slotfill_lip", "needs": fill["needs"], "caps": [{"kind": "cylinder", "r": 0.04, "h": 0.55,
                "xf": [0.0, -1.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.975, yt, -10.92]}], "why": "e2b: the slot fill mouth's top edge"})
        V["e2b"] = var
        V["_doc"] += (" e2b (8 Dec, Claude1 review 6238479681): the slot fill's mouth moved to z -10.92 under the upper console's front; fills under the 2 long seat"
                      " blocks (0.41 m slots, lower than any body) on the seats' own outlines; every cylinder centred on its drawn (bevelled) edge and ending"
                      " where the drawn edge ends (the upper console's leaning edge gets its own leaning cylinder, r 0.028 so it adds no ridge to the console's face;"
                      " the cockpit-side jambs stop at 6.5 m); the ceiling notch's lower edges over the stairs capped (a standing head met them):"
                      " none stands proud of a drawn or filled surface by more than 4 cm (tools/capproud.py). Built by tools/e2b_variant.py final.")
json.dump(V, open(out, "w"), indent=1)
print(var, "->", out)
