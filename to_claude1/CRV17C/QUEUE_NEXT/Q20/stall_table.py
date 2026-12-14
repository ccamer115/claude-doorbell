"""Q20 stall / top-speed table (propose only), read from main 3b73c817 data with stallflight.gd's own formulas. Fiction: a video game.
python3 -I stall_table.py <tree>   -> markdown table + rule checks (tier 2: formulas, not flown)."""
import json, math, sys
T = sys.argv[1]
J = lambda p: json.load(open(T + "/" + p))
air = J("data/v66/bfflight.json")["values"]["air"]
js = J("data/v66/bfflight.json")["values"]["jetstall"]["stall_mps_by_craft"]
sf = J("data/v69/stallflight.json")["values"]
ff = J("data/v68/freefall.json"); ffv = ff.get("values", ff)
g19 = J("data/v70/g19fix.json"); db = J("data/v70/dbstall50.json")
lift_g = float(ffv.get("lift_g", 2.0)); vfrac = float(sf["vref_top_frac"]); b2s = float(sf["boost_to_stall_frac"])
NAME = {"sabre": "Lance", "seraph": "Dragonfly (AI)", "longsword": "Bombard", "gigas": "Hawkmoth", "banshee": "Moth", "space_banshee": "Moth (space)",
        "pelican": "Drawbridge", "vulture": "Trebuchet", "falcon": "Crossbow", "hawk": "Ballista", "lich": "Lich (AI)"}
HOVER = set(J("data/v66/bfflight.json")["values"]["hover_aircraft"])
# Option B = the G19 Crossbow rule (Costa G19 note: stall about 40, top down 15-20 m/s; landed for the Crossbow as 50->40, 180->162) on the other player dropships
B = {"hawk": (40.0, 162.0), "vulture": (40.0, 225.0)}
if "--red" in sys.argv:   # red control: a stall too close to top and a near-zero stall must both fail the checks
    B = {"hawk": (80.0, 162.0), "vulture": (8.0, 225.0)}
RULED = {"falcon": "Costa 14 Dec G19 (landed 339bba75)", "pelican": "Costa 13 Dec 17:34Z stall 50 (dbstall50) + G19 top x0.9 (airbrake)",
         "sabre": "Costa 14 Dec 01:28Z lancerow (stall 75)", "banshee": "Moth: old flight model (skip), 44 m/s jetstall row"}
def stall_of(cid, top):
    craft = sf["craft"].get(cid, {})
    own = float(craft.get("stall_mps", 0.0)) or float(js.get(cid, 0.0))
    if cid == "sabre" and g19["flags"].get("lancerow_v70"):
        own = float(craft.get("lancerow_v70", {}).get("stall_mps", own))
    if cid in db["values"]["craft_ids"] and db["flags"].get("dbstall50_v70"):
        own = float(db["values"]["stall_mps"])
    vr = vfrac * top
    if own > 0:
        vr2 = own * math.sqrt(lift_g)
        return own, (vr2 / vr) ** 2, "own"
    return vr / math.sqrt(lift_g), 1.0, "derived 0.4 x top / sqrt(lift_g)"
rows = []
for cid, a in air.items():
    if cid.startswith("_") or cid == "space_banshee":
        continue
    top = float(a["top"]); tx = float(g19["values"]["top_x"].get(cid, 1.0)) if g19["flags"].get("airbrake_v70") else 1.0
    bx = float(a.get("boost_x", 0.0)); ht = a.get("hover_top")
    st, dragx, how = stall_of(cid, top)
    rows.append((cid, top * tx, bx, ht, st, dragx, how))
out = ["| craft | now top m/s | boost top | hover top | now stall m/s | how | top / stall | option B (G19 rule) stall / top | B top / stall | B plain-drag x | checks |", "|---|---|---|---|---|---|---|---|---|---|---|"]
fails = 0
for cid, top, bx, ht, st, dx, how in rows:
    bt = "%.0f" % (top * bx) if bx > 0 else "-"
    ratio = top / st
    if cid in B:
        bs, btop = B[cid]
        vr = vfrac * btop; vr2 = bs * math.sqrt(lift_g); bdx = (vr2 / vr) ** 2
        ok = []
        ok.append("R1 top>=2.5x stall %s" % ("ok" if btop / bs >= 2.5 else "FAIL"))
        ok.append("R2 Shift entry %.0f m/s %s hover top %s" % (b2s * bs, ">" if ht is None or b2s * bs > float(ht) else "<=", ht))
        ok.append("R3 drag x %.2f %s" % (bdx, "ok" if bdx >= 0.3 else "FLOATY"))
        fails += sum(1 for o in ok if "FAIL" in o or "FLOATY" in o)
        bcol = "%.0f / %.0f" % (bs, btop); brat = "%.1f" % (btop / bs); bd = "%.2f" % bdx; chk = "; ".join(ok)
    else:
        bcol = RULED.get(cid, "no change (fighter or AI craft)" if cid not in HOVER else "no change"); brat = bd = "-"; chk = "-"
    out.append("| %s (%s) | %.0f | %s | %s | %.1f | %s | %.1f | %s | %s | %s | %s |" % (NAME.get(cid, cid), cid, top, bt, ht if ht is not None else "-", st, how, ratio, bcol, brat, bd, chk))
print("\n".join(out))
print("\nRULE CHECK FAILS: %d" % fails)
