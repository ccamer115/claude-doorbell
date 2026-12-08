# FULL ADDENDUM 1: vehicles_v68.json for the Elephant = the shipped v3 file (cfd203d5) less SideEdge4/3, plus
#  AftJambClip+x/-x (replace: the jamb collider piece by its copy clipped at y 2.30, the drawn plate underside) and
#  PillarRear+x/-x, PlateRear+x/-x, PostRear+x/-x (walk-only convex copies of the drawn rear pillars, their back plates and posts).
# usage: make_veh.py <v3 json> <add1_geom.json> <out> [drop=clip,pillar,post] (drop = for reds)
import json, sys
src, geo, out = sys.argv[1:4]
drop = set(sys.argv[4].split("=", 1)[1].split(",")) if len(sys.argv) > 4 else set()
d = json.load(open(src)); g = json.load(open(geo))
E = d["vehicles"]["elephant"]
side = {e["name"]: e for e in E if e["name"] in ("SideEdge4", "SideEdge3")}
assert len(side) == 2
box = {"-x": side["SideEdge4"]["needs"][0], "+x": side["SideEdge3"]["needs"][0]}
# the clip tool read the same pieces: check the boxes agree (1 mm)
for t in ("+x", "-x"):
    ob = g[t]["orig_box"]
    assert all(abs(a - b) <= 0.0015 for u, v in zip(ob, box[t]) for a, b in zip(u, v)), (t, ob, box[t])
E2 = [e for e in E if e["name"] not in side]
flat = lambda P: [round(float(c), 5) for p in P for c in p]
add = []
for t, nm in (("-x", "Starboard"), ("+x", "Port")):
    if "clip" not in drop:
        add.append({"name": "AftJambClip%s" % t, "needs": [box[t]], "caps": [],
                    "replace": {"box": box[t], "points": flat(g[t]["points"])},
                    "why": "the %s aft jamb collider piece (COLLISION_AftJamb%sCombined) reaches down to %.2f m at its rear inner corner (x %s, z -13.0..-12.4), "
                           "0.63 m below the drawn plate underside (2.30 m) behind the rear track end: a standing body walking there was pushed head-first under it "
                           "(set-downs, and locks at its low inner edge). Swapped for the same piece clipped at y 2.30 (nothing drawn is below it; above it the piece is unchanged)"
                           % (t, nm, g[t]["orig_box"][0][1], "6.6..7.1" if t == "+x" else "-7.1..-6.6")})
    if "pillar" not in drop:
        pl = g["draw"][t + "pillar_only"]
        # v2: the 5 cm bevel under the pillar's foot (y 0.99..1.04) is filled down to the sand (y -0.35): the 0.99 m slot under the pillar is lower than a
        # crouched body (1.15 m) at every ride height, but at -0.15 a crouched head tucked under the foot and locked (8 of 8)
        pts = [p for p in pl["points"] if abs(p[1] - 0.99) > 1e-3 and abs(p[1] - 1.04) > 1e-3]   # no points inside a face (a clean hull)
        pts += [[p[0], -0.35, p[2]] for p in pl["points"] if abs(p[1] - 1.04) < 1e-3]
        sg = 1 if t == "+x" else -1
        cyl = [{"kind": "cylinder", "r": 0.05, "h": 8.80, "xf": [1, 0, 0, 0, 1, 0, 0, 0, 1, round(sg * cx, 3), 4.05, cz]}
               for cx, cz in ((6.80, -12.85), (6.13, -12.85), (6.13, -13.45), (6.80, -13.45))]
        if "pillarv1" in drop:   # red: the first form (the mesh's own hull from its 0.99 m foot, no cylinders)
            pts, cyl = pl["points"], []
        add.append({"name": "PillarRear%s" % t, "needs": [box[t]], "caps": [{"kind": "convex", "points": flat(pts)}] + cyl,
                    "why": "the drawn %s rear pillar (a box with 5 cm bevelled edges, |x| 6.08..6.85, y 0.99..8.50, z -13.50..-12.80) has no collider: bodies "
                           "walked through it. Its own convex hull (on the drawn faces, 0.0 mm off) taken down to the sand (the slot under its foot, 0.99 m, is "
                           "lower than a crouched body; a crouched head tucked under it at ride -0.15 and locked), and true cylinders r 0.05 on its 4 upright "
                           "bevels (they round the bevel, 1.5 cm proud of it, on the faces 0 mm; a standing body locked against the convex bevel's edge, 6-8 of 8), walk-only" % t})
        # the back plate: a separate box (merged into the pillar hull it would stand 5.2 cm proud)
        if "pillarv1" in drop:
            plc = [{"kind": "convex", "points": flat(g["draw"][t + "plate"]["points"])}]
        else:   # v4: down to the sand, its square outer ends rounded: the box stops at |x| 6.13 / 6.80 and true cylinders r 0.05 at (|x| 6.13 / 6.80, z -13.48) close it,
            # tangent to the plate's back face and the pillar's side faces (a standing body locked 7 of 8 on the square corner at ride +0.03)
            plc = [{"kind": "convex", "points": flat([[sg * x, y, z] for x in (6.13, 6.80) for y in (-0.35, 2.79) for z in (-13.53, -13.50)])}]
            plc += [{"kind": "cylinder", "r": 0.05, "h": 3.14, "xf": [1, 0, 0, 0, 1, 0, 0, 0, 1, round(sg * cx, 3), 1.22, -13.48]} for cx in (6.80, 6.13)]
        add.append({"name": "PlateRear%s" % t, "needs": [box[t]], "caps": plc,
                    "why": "the 3 cm back plate on the %s rear pillar (drawn y 1.59..2.79, z -13.53..-13.50): its own box (merged into the pillar's hull it would be "
                           "5.2 cm proud), taken down to the sand: the 3 cm recess under it, behind the pillar's back face, is narrower than a body, and its 1.59 m "
                           "underside met a standing head (a set-down behind the pillar at ride 0); its square outer ends rounded r 0.05 (true cylinders, inside the "
                           "drawn corner by up to 2 cm; a standing body locked on the square corner), walk-only" % t})
    if "walledge" not in drop:
        wb = [[-6.57, 0.96, -11.97], [-6.25, 3.3, 11.97]] if t == "-x" else [[6.25, 0.96, -11.97], [6.57, 3.3, 11.97]]
        add.append({"name": "WallEdgeRear%s" % t, "needs": [wb], "caps": [{"kind": "cylinder", "r": 0.04, "h": 1.34, "xf": [1, 0, 0, 0, 1, 0, 0, 0, 1, 6.57 if t == "+x" else -6.57, 1.63, -11.97]}],
                    "why": "the %s hull wall's outer rear upright edge (x %s, z -11.97, y 0.96 up): with the jamb clipped, standing bodies reach it under the plate and "
                           "were pushed 2-4 cm into it (set-downs). A true cylinder r 0.04 centred on the edge (as WallEdge48 on the -x wall's inner edge), "
                           "y 0.96..2.30 (the plate underside), walk-only" % (t, "6.57" if t == "+x" else "-6.57")})
    if "post" not in drop:
        po = g["draw"][t + "post"]
        pb = None if ("postexact" in drop or any(x.startswith("postround") for x in drop)) else 1.30   # 'postexact' red: the drawn post's own box, bottom 1.49
        if pb is not None:
            po = dict(po); po["points"] = [[p[0], pb if p[1] < 1.6 else p[1], p[2]] for p in po["points"]]
        pcaps = [{"kind": "convex", "points": flat(po["points"])}]
        pr = [x for x in drop if x.startswith("postround")]
        if pr:   # postround<r>: the drawn box (bottom 1.49) + true cylinders r centred on its 4 bottom edges, each run r past the corners
            r = float(pr[0][9:] or 0.04)
            x0, x1, z0, z1, yb = 6.16 * sg, 6.25 * sg, -12.29, -12.11, 1.49
            for xe in (x0, x1):   # along z
                pcaps.append({"kind": "cylinder", "r": r, "h": round(0.18 + 2 * r, 4), "xf": [1, 0, 0, 0, 0, 1, 0, -1, 0, round(xe, 4), yb, -12.20]})
            for ze in (z0, z1):   # along x
                pcaps.append({"kind": "cylinder", "r": r, "h": round(0.09 + 2 * r, 4), "xf": [0, 1, 0, 1, 0, 0, 0, 0, -1, round(6.205 * sg, 4), yb, ze]})
        pwhy = None
        if pr:
            pwhy = ("the drawn %s rear post (|x| 6.16..6.25, y 1.49..8.50, z -12.29..-12.11) has no collider: bodies walked through it. Its own box on the drawn "
                    "faces (bottom 1.49, as drawn) and true cylinders r %.2f centred on its 4 bottom edges (each run %.2f m past the corners; %.0f cm proud at most): "
                    "at ride -0.15 the drawn bottom is 1.64 m over the sand and a standing head meeting the square bottom edge was pressed down (4 set-downs in "
                    "2,285 walk-ins); on the rounded edge it slides off (0). A crouched body still passes under (Claude1 17:18Z), walk-only" % (t, r, r, r * 100))
        add.append({"name": "PostRear%s" % t, "needs": [box[t]], "caps": pcaps,
                    "why": ("the drawn %s rear post (|x| 6.16..6.25, y 1.49..8.50, z -12.29..-12.11) has no collider: bodies walked through it. Its own box (on the "
                           "drawn faces) with the bottom at 1.30, 0.19 m below the drawn 1.49: at ride -0.15 the drawn bottom is 1.64 m over the sand and a "
                           "standing head (1.9 m) meeting its edge was pressed down (set-downs, 4 of 2,285 walk-ins); at 1.30 a standing body meets its side. "
                           "A crouched body (1.15 m) still passes under at every ride height (1.27-1.45 m clear), walk-only" % t) if pwhy is None else pwhy})
d["vehicles"]["elephant"] = E2 + add
d["_doc"] = d["_doc"] + " FULL ADDENDUM 1 (8 Dec, Claude1 15:28Z): SideEdge4/3 removed (the edge they rounded is gone); AftJambClip+-x replace the aft jamb pieces by copies clipped at y 2.30 (\"replace\": the piece found by \"box\" gets \"points\", glTF frame; edgecaps.gd vehicle_caps); PillarRear/PlateRear/PostRear+-x = walk-only colliders on the drawn rear pillars, their back plates and the posts."
json.dump(d, open(out, "w"), indent=1)
n = sum(len(e.get("caps", [])) for e in d["vehicles"]["elephant"]); r = sum(1 for e in d["vehicles"]["elephant"] if "replace" in e)
print(out, "entries", len(d["vehicles"]["elephant"]), "caps", n, "replace", r, "drop", sorted(drop))
