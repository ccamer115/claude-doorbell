"""EDGECAPS_V68 ANVIL_b (Claude1 review 6235104045): firing steps (deck top 0.38 m) get walk-only walk-ups so players step on without jumping.
Fiction (a video game). Reads the c6 caps json, writes the b caps json:
  - drops the 32 walkway / firing-step RAIL end posts: they closed every 0.76 m rail gap to 0.645 m (< the 0.70 m body), and the walk-in test
    found no rail-end lock to fix (gate-guide posts and box corners kept);
  - keeps the dropped posts' lock poses under "railend_probes" (no cap) for the PC probe;
  - adds 5 walk-up ramps per firing step (piece frame: deck along x, open edge at z = -1.125, top 0.38): one in each of the 3 rail gaps
    (its top edge exactly the gap's width) and one on each railless end stretch (x 5.62..7.2: endtrim=0.3 keeps its round corner 0.4 m clear of the
    ring corner's walkway bearer). Convex, layer 512 (walk-only, shots pass): a hipped
    ramp, its top edge on the deck edge (+3 mm, 2 cm over the deck), the front AND both sides sloping 26 deg down to a foot 0.10 m below grade (no
    lip on a small dip), round corners; so a body walking along the deck on the ground rides over it instead of meeting an upright face.
   python3 -I anvil_walkups.py <c6 json> <out json> [posts=keep (red: keep the rail posts)] [slope=26] [sides=box (compare: upright sides)] [endtrim=0.3]"""
import sys, json, math
src, outp = sys.argv[1], sys.argv[2]
opt = dict(a.split("=", 1) for a in sys.argv[3:])
C = json.load(open(src))
FS, WW = "unsc_firing_step_R4.glb", "unsc_walkway_R4.glb"
caps = []
railend = []
dropped = 0
for c in C["caps"]:
    if c.get("piece") in (FS, WW) and str(c.get("name", "")).startswith("end ") and opt.get("posts") != "keep":
        dropped += 1
        if "probe" in c:   # keep the pose so the PC probe still walks into that rail end (no cap now: it must walk away)
            railend.append({"piece": c["piece"], "name": c["name"], "xf": c["xf"], "probe": c["probe"]})
        continue
    caps.append(c)
TOP, EDGE, OVER, FOOT = 0.38 + 0.003, -1.125, 0.02, -0.10
sl = math.radians(float(opt.get("slope", "26")))
zf = EDGE - (TOP - FOOT) / math.tan(sl)
et = float(opt.get("endtrim", "0.3"))   # end walk-ups stop this far short of the tip (x 7.5), where the ring vertex's walkway bearer stands
spans = [("gap", -3.38, -2.62), ("gap", -0.38, 0.38), ("gap", 2.62, 3.38), ("end", 5.62, 7.5 - et), ("end", -7.5 + et, -5.62)]
d = EDGE - zf   # horizontal run of every slope (front, sides and the round corners alike)
for kind, x0, x1 in spans:
    pts = [x0, TOP, EDGE + OVER, x1, TOP, EDGE + OVER, x0, TOP, EDGE, x1, TOP, EDGE]
    if opt.get("sides") == "box":   # RED/compare: upright sides (a 0.1-0.38 m face a body walking along the deck runs into)
        pts += [x0, FOOT, zf, x1, FOOT, zf, x0, FOOT, EDGE + OVER, x1, FOOT, EDGE + OVER]
    else:   # hipped: the sides slope like the front, the corners are quarter cones (base on a quarter circle of radius d)
        for k in range(7):
            t = math.radians(15.0 * k)
            pts += [x0 - d * math.cos(t), FOOT, EDGE - d * math.sin(t), x1 + d * math.cos(t), FOOT, EDGE - d * math.sin(t)]
        pts += [x0 - d, FOOT, EDGE + OVER, x1 + d, FOOT, EDGE + OVER]
    caps.append({"piece": FS, "kind": "convex", "layer": 512, "name": "walkup %s %.2f..%.2f" % (kind, x0, x1),
                 "points": [round(v, 4) for v in pts], "walkup": {"x": round((x0 + x1) / 2, 3), "w": round(x1 - x0, 3), "top": 0.38, "edge_z": EDGE}})
C["caps"] = caps
C["railend_probes"] = railend   # not caps (the loader reads only "stamp" and "caps"): rail-end poses probe_anvil68.gd walks into
C["job"] = "EDGECAPS_V68 Anvil b (Claude2, 8 Dec 2026): c6 - %d rail end posts%s + 5 firing-step walk-ups" % (dropped, "" if opt.get("posts") != "keep" else " (RED: posts kept)")
json.dump(C, open(outp, "w"), indent=0)
print("caps", len(caps), "dropped rail posts", dropped, "walk-ups 5 per firing step; foot z %.3f" % zf)
