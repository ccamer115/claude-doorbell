#!/usr/bin/env python3
"""CRV17C J7: every craft's stall speed on the stack, generated from the tree's data with the game's own formulas
(fps/v69/stallflight/stallflight.gd travel/own_stall_mps/stall_mps, fps/v66/bfflight/jetstall.gd stall_mps, sim/merge021 floor_mps,
fps/v69/rolltakeoff liftoff_mps). Usage: python3 stall_table.py <tree> [dbstall50 on|off]. Fiction: a video game."""
import json, math, sys, os
T = sys.argv[1]; DB = (sys.argv[2] if len(sys.argv) > 2 else "on") == "on"
J = lambda p: json.load(open(os.path.join(T, p)))
bf = J("data/v66/bfflight.json"); air = bf["values"]["air"]; js = bf["values"]["jetstall"]
sf = J("data/v69/stallflight.json"); sv = sf["values"]; scr = sv.get("craft", {})
ff = J("data/v68/freefall.json"); lift_g = float(ff.get("lift_g", 2.0)); stall_deg = float(ff.get("stall_deg", 18.0))
sl = J("data/merge021/slice_flight_v571.json"); cls_of = sl["class_of"]; ffrac = sl["floor_frac"]
bo = J("data/v69/boost.json")["values"]["craft"]
rt = J("data/v69/rolltakeoff.json")["values"]
db = J("data/v70/dbstall50.json") if os.path.exists(os.path.join(T, "data/v70/dbstall50.json")) else None
NAME = {"pelican": "Drawbridge", "vulture": "Trebuchet", "longsword": "Bombard", "falcon": "Crossbow", "hawk": "Ballista", "banshee": "Moth", "space_banshee": "Moth (space)", "sabre": "Lance", "seraph": "Dragonfly-class fighter (seraph)", "gigas": "gigas", "lich": "Leech (lich)"}
rows = []
for cid, a in air.items():
    if not isinstance(a, dict) or "top" not in a: continue
    top = float(a["top"]); bx = float(a.get("boost_x", 0.0)); boost_top = top * bx if bx > 0 else 0.0
    b = bo.get(cid, {})
    if b and float(b.get("top_frac", -1)) >= 0: boost_top = top * (1 + float(b["top_frac"])) if float(b["top_frac"]) > 0 else 0.0
    hover = "hover_top" in a
    r = scr.get(cid, {}); skip = float(r.get("skip", 0)) > 0.5
    cls = cls_of.get(cid, "fighter")
    if cid.startswith("space_") or skip:
        model = "old model + jetstall" if not hover else "old model"
        stall = float(js["stall_mps_by_craft"].get(cid, 0.4 * top)); src = "jetstall row" if cid in js["stall_mps_by_craft"] else "0.40 x top (jetstall)"
    else:
        model = "STALLFLIGHT (desert)"
        own = float(r.get("stall_mps", 0.0)); src = "stallflight row %.0f" % own if own > 0 else ""
        if own <= 0 and float(sv.get("use_jetstall_craftstall", 1)) > 0 and cid in js["stall_mps_by_craft"]:
            own = float(js["stall_mps_by_craft"][cid]); src = "jetstall row"
        if DB and db and db["flags"].get("dbstall50_v70") and cid in db["values"]["craft_ids"]:
            own = float(db["values"]["stall_mps"]); src = "dbstall50_v70 (Costa 13 Dec)"
        vr = float(sv.get("vref_top_frac", 0.4)) * top
        stall = own if own > 0 else vr / math.sqrt(lift_g)
        if not src: src = "0.4 x top / sqrt(lift_g %.0f)" % lift_g
    kick = float(sv.get("boost_to_stall_frac", 0.8)) * stall if hover and model.startswith("STALL") else 0.0
    liftoff = stall * math.sqrt(max(1.0, stall_deg / min(float(rt["rotate_max_deg"]), stall_deg))) if cid in rt["wheeled"] else 0.0
    oldfloor = float(ffrac.get(cls, 0.4)) * top
    jet_applies = (cls != "dropship") and not hover   # jetstall.applies: not a dropship class, no HOVER mode (CraftW1 hover craft also excluded)
    if jet_applies:
        floor_where = "none (jetstall: jets have no floor)"
    elif cls == "dropship":
        floor_where = "%.1f where stall flight is off (off the desert, or stallflight off); 0 in the bay/approach zone" % oldfloor
    else:
        floor_where = "%.1f where stall flight is off (off the desert, or stallflight off); bay: min(0.2 x floor, 10)" % oldfloor
    ok = stall < top and (boost_top == 0 or stall < boost_top) and (kick == 0 or kick < stall)
    rows.append((cid, NAME.get(cid, cid), cls, model, top, boost_top, stall, src, kick, liftoff, floor_where, ok))
print("| id | name | class | flight model in the desert | top | boost top | STALL m/s | stall from | Shift-kick cap | liftoff (wheels) | old floor | stall < top/boost/kick ok |")
print("|---|---|---|---|---|---|---|---|---|---|---|---|")
for r in rows:
    print("| %s | %s | %s | %s | %.0f | %s | **%.1f** | %s | %s | %s | %s | %s |" % (r[0], r[1], r[2], r[3], r[4], ("%.0f" % r[5]) if r[5] else "no boost", r[6], r[7], ("%.1f" % r[8]) if r[8] else "-", ("%.1f" % r[9]) if r[9] else "-", r[10], "OK" if r[11] else "PROBLEM"))
bad = [r[0] for r in rows if not r[11]]
pel = [r for r in rows if r[0] == "pelican"]
if not pel or abs(pel[0][6] - 50.0) > 0.01:
    bad.append("pelican stall %.2f, Costa ruled 50 (dbstall50_v70)" % (pel[0][6] if pel else -1))
print("\nJ7 verdict=%s (%d craft; problems: %s)" % ("PASS" if not bad else "FAIL", len(rows), bad))
