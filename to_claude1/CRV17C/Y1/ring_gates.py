#!/usr/bin/env python3
"""CRV17C Y1 RINGGATES (Claude2, 13 Dec 2026): the two gates the ringshape switch needs before it can go ON.
  1. every wave type still reaches Anvil (ring edge r 2,000 m -> Anvil's pad edge r 300 m; survival table: its own spawn -> goal)
  2. no vehicle gate under 28 m (the vehicle narrows rule)
Cloud gauge, no game run, q1_check style: one PASS/FAIL line per route, RINGGATES RESULT, exit 0 only if every gate passes.

    python -I ring_gates.py --tree <cut tree> --height <real height_2m.r16> [--props P.json] [--add-props X.json ...]
                            [--plant-wall R[:gap_m[@bearing_deg]]] [--json out.json] [--png out.png]

Inputs (all real game data, nothing re-tuned here):
  - props: <tree>/data/v68/ridgefix/props.json (today's rocks + scatter; RIDGEFIX_V68 is on in the cut bats). --props replaces it
    (a ringshape props.json), --add-props adds props (a ring diff's new walls / rocks, same fields: x z yaw dim nav kind).
  - map: <tree>/data/v68/ridgefix/desert_map.json (rim bridges -> deck overlay, exactly as the nav bake does).
  - height: --height (the tree's height file is a gitignored stand-in in the cloud). A sha that differs from the map's is printed as NOTE.
  - nav: the tree's own tools/desert/bake_nav.py is imported: NAV_CLASSES, stamp_props, class_grid, deck_overlay, cell_slope.
    "Reachable" = the start and the goal share a component of the class's REAL walk grid (same slope limit, prop footprints, pad,
    radius clearance and pocket rule the bake writes into nav_<class>.bin).
Wave types -> nav class (fps/v66/desert/hooks.gd VEH_CLASS):
  tanks  = wraith grid (Scorpion, Wraith, Grizzly, Elephant, Rhino, Wolverine, Cobra)
  light  = ghost grid  (Warthog, Ghost, Mongoose, Rover, Gungoose, Siltback)
  foot   = soldier grid (every infantry type)
  hover  = the Shadow / Millipede ride-in, which plans on the wraith grid when AARIDGE is on (hooks.gd vehicle_class) -> same grid as
           tanks; its own line so a ring diff that changes that mapping shows. Ghost/Wraith are hover too and are in light/tanks.
  survival (data/v67/survival_waves.json): infantry = soldier grid from the Cicada landing band (ship.land_r_m, land_slope_max_deg)
           to the Firebase Command siege ring (command.siege_r_m); Titan Beetles = the STRAIGHT lane beetle_drive.gd walks (no nav) from
           their spawn arc (launch(): spire bearing +- spawn_spread_deg x 0.5..1.0 at spawn_r_m) to standoff_m, scarab radius clear of
           18 deg slopes and props taller than BEETLE_STEP_M (a GUESS); Dragonfly bombers = air, not gated.
Gate width ("min gate width" per route) = the widest-bottleneck path: the largest W such that the start and the goal still connect
  through 2 m cells whose free width (2 x distance to the nearest closed cell) is >= W. Closed = steeper than the class's slope limit
  (2 m sampler triangles) or under a nav prop footprint + 0.5 m (the bake's base pad, no cell rounding). Resolution about +-2 m.
  The 28 m rule applies to the vehicle routes (tanks, light, hover). Foot and Beetle widths are reported, not gated on 28 m.
Not modelled: Anvil's own buildings (not props; the routes stop at the pad edge r 300, the infantry goal r 60 ignores them),
  soft slope costs (only the hard limits), dynamic objects (wrecks, vehicles). Fiction: a video game.
Red control: --plant-wall 1000 (a closed ring of 24 x 6 x 8 m nav boxes at r 1,000 m) must FAIL every ground ring route, and
  --plant-wall 400 must FAIL the Beetles (6 m boxes > BEETLE_STEP_M); --plant-wall 1000:20@0 (one 20 m gap) must FAIL tanks/light/hover on width only.
"""
import argparse, hashlib, importlib.util, json, math, os, sys, time
import numpy as np
from scipy import ndimage

RING_R = 2000.0          # the ring's outer edge (Q1/P2 ring: 300 < r <= 2000)
ENTRY_R = 1990.0         # the 16 ring-edge entry points the waves use (P2 / RINGSHAPE narrows.py): r 1,990 m every 22.5 deg
ENTRY_RAD = 42.0         # start = the open cells within 42 m of an entry point (narrows.py: a 21 x 21 cell window at 4 m)
PAD_R = 300.0            # Anvil's pad edge
PAD_BAND = 30.0          # goal cells: r in [PAD_R, PAD_R + PAD_BAND]
BEARINGS = 16            # routes: one per 22.5 deg sector of the ring edge
VEH_GATE_M = 28.0        # the vehicle narrows rule
TUBE_VEH_M = float(os.environ.get("RINGGATES_TUBE_VEH_M", "30"))        # R1 mode: a vehicle route stands for the lane within 30 m of its drawn line (half the 60 m lane cap)
TUBE_FOOT_M = float(os.environ.get("RINGGATES_TUBE_FOOT_M", "20"))       # R1 mode: a foot route, within 20 m of its line (R1 keeps the foot cut 20-60 m off its lane)
FOOT_MIN_M = 3.0         # R1 foot strip rule 3-6 m: the strip never under 3 m
WIN = 2150.0             # analysis window half size (m) for the width map
W_MAX = 120.0            # widths are reported up to this; ">=" above
BEETLE_STEP_M = 4.0      # Titan Beetle legs step over props up to this height (GUESS; cover boulders are 1.4-3 m)
INF_LZ_SHARE = 0.95      # survival infantry: share of landing cells that must reach the command ring (GUESS threshold)
SWITCH_PIECES = [        # ring switches whose pieces sim/v66/desert/loader.gd json("props.json") adds to the props list (data flag; env REACH_<SW>=on|off wins)
    ("ringtor_v70", "data/v70/ringtor.json", "data/v70/ringtor/tors.json", "tors"),
    ("ringshape_v70", "data/v70/ringshape.json", "data/v70/ringshape/pieces.json", "pieces"),
]
ROUTES = [               # (wave type, nav class, vehicle 28 m rule)
    ("tanks", "wraith", True),
    ("light", "ghost", True),
    ("foot", "soldier", False),
    ("hover", "wraith", True),
]


def sha(path):
    return hashlib.sha256(open(path, "rb").read()).hexdigest()


def load_bake(tree):
    p = os.path.join(tree, "tools", "desert", "bake_nav.py")
    spec = importlib.util.spec_from_file_location("bake_nav_tree", p)
    mod = importlib.util.module_from_spec(spec)
    sys.path.insert(0, os.path.dirname(p))     # deck_overlay imports rim_keepout from there
    spec.loader.exec_module(mod)
    return mod


def first(tree, rels):
    for r in rels:
        p = os.path.join(tree, r)
        if os.path.exists(p):
            return p
    raise SystemExit("missing: " + " | ".join(rels))


def planted_wall(spec):
    """R[:gap_m[@bearing_deg]] -> a closed ring of 24 x 6 x 8 m nav boxes (20 m pitch, 4 m overlap) with an optional gap."""
    gap, brg = 0.0, 0.0
    if ":" in spec:
        spec, g = spec.split(":", 1)
        if "@" in g:
            g, b = g.split("@", 1)
            brg = float(b)
        gap = float(g)
    R = float(spec)
    C = 2 * math.pi * R
    # box centres along the arc from the gap's far edge round to its near edge: the opening between the two end boxes is exactly gap_m
    s0, s1 = (gap / 2 + 12.0, C - gap / 2 - 12.0) if gap > 0 else (0.0, C - 20.0)
    n = int(math.ceil((s1 - s0) / 20.0)) + 1
    out = []
    for i in range(n):
        s = s0 + (s1 - s0) * i / (n - 1)
        th = math.radians(brg) + s / R
        x, z = R * math.cos(th), R * math.sin(th)           # game angle: 0 = east (+x), 90 = south (+z)
        out.append({"mesh": "planted_wall", "x": x, "z": z, "y": 0.0, "yaw": -th - math.pi / 2, "dim": [24.0, 6.0, 8.0], "nav": True, "kind": "planted_wall"})
    return out


def grid_xz(n, cell, half):
    c = -half + (np.arange(n) + 0.5) * cell
    X, Z = np.meshgrid(c, c)           # rows = z, cols = x
    return X, Z


def bearing_of(X, Z):
    return (np.degrees(np.arctan2(X, -Z)) + 360.0) % 360.0


def ang_diff(a, b):
    return np.abs((a - b + 180.0) % 360.0 - 180.0)


def reach(lab, src, dst):
    """components of the class grid: does any start cell share a real component with any goal cell (0 closed, 65535 pocket)?"""
    a = set(np.unique(lab[src]).tolist()) - {0, 65535}
    b = set(np.unique(lab[dst]).tolist()) - {0, 65535}
    return len(a & b) > 0, len(a) > 0


def lz_share(lab, src, dst):
    b = np.array(sorted(set(np.unique(lab[dst]).tolist()) - {0, 65535}), dtype=np.int64)
    s = lab[src].astype(np.int64)
    if s.size == 0:
        return 0.0
    return float(np.isin(s, b).sum()) / s.size


def width_map(bake, hn, props, slope, step, half):
    """free width (m) of each 2 m cell inside the window: 2 x distance to the nearest closed cell."""
    n = hn.shape[0] - 1                      # cells
    c0 = int((half - WIN) / step); c1 = int((half + WIN) / step)
    sub = hn[c0:c1 + 1, c0:c1 + 1]
    sl = bake.cell_slope(sub, step)
    blocked = sl > slope
    wh = WIN                                   # the window's own half size for stamp_props' offset
    near = [p for p in props if p["nav"] and abs(p["x"]) < WIN + 60 and abs(p["z"]) < WIN + 60]
    blocked |= bake.stamp_props(near, blocked.shape, step, half - c0 * step, 0.5)
    blocked[:1, :] = True; blocked[-1:, :] = True; blocked[:, :1] = True; blocked[:, -1:] = True
    clr = ndimage.distance_transform_edt(~blocked) * step
    return 2.0 * clr, c0


def maximin(width, srcs, dst):
    """for each start mask: the largest W (2 m steps) where start and goal still connect through cells of width >= W."""
    best = [None] * len(srcs)
    alive = list(range(len(srcs)))
    W = 2.0
    while alive and W <= W_MAX + 1e-6:
        lab, _ = ndimage.label(width >= W, structure=np.ones((3, 3), dtype=int))
        goal = set(np.unique(lab[dst]).tolist()) - {0}
        nxt = []
        for i in alive:
            if goal & (set(np.unique(lab[srcs[i]]).tolist()) - {0}):
                best[i] = W
                nxt.append(i)
        alive = nxt
        W += 2.0
    for i in alive:
        best[i] = W_MAX     # still connected at the cap: report ">= W_MAX"
    return best


def tube_maximin(wmap, okmask, tube, s_m, e_m):
    """largest even W (m) such that start and end connect through tube cells of free width >= W (and okmask); 0 if never."""
    def conn(W):
        lab, _ = ndimage.label((wmap >= W) & tube & okmask, structure=np.ones((3, 3), dtype=int))
        a = set(np.unique(lab[s_m]).tolist()) - {0}
        return bool(a & (set(np.unique(lab[e_m]).tolist()) - {0}))
    if not conn(0.5):
        return 0.0
    lo, hi = 0, int(W_MAX // 2) + 1          # in 2 m steps
    while hi - lo > 1:
        mid = (lo + hi) // 2
        lo, hi = (mid, hi) if conn(2.0 * mid) else (lo, mid)
    return 2.0 * lo if lo > 0 else 0.5


def route_gates(path, grids, widths, half, step, gate, lines, res):
    """R1 mode (Claude1 ruling 20:01Z: path rules on the R1 routes, not the spokes). For each route, a TUBE around its drawn polyline
    (vehicle +-TUBE_VEH_M, foot +-TUBE_FOOT_M: the lane the route stands for, not the exact drawn line, which is on a 4 m grid):
      reach = the route's two ends connect through the class grid's open cells inside the tube (ends = cells within 12 m);
      width = the widest-route bottleneck inside the tube (2 x distance to the nearest closed cell, 2 m cells);
      vehicle routes -> tanks + hover (wraith grid, 22 deg) and light (ghost grid, 28 deg), >= 28 m; foot routes -> soldier grid (38 deg), >= FOOT_MIN_M.
    INFO per route: the narrowest point ON the drawn line and where it is (a builder's pointer), and the named pinch's width."""
    R1 = json.load(open(path))
    res["routes_file"] = {"path": os.path.basename(path), "sha": sha(path)[:12], "n": len(R1["routes"])}
    use = {"vehicle": [("tanks", "wraith", VEH_GATE_M, TUBE_VEH_M), ("light", "ghost", VEH_GATE_M, TUBE_VEH_M)],
           "foot": [("foot", "soldier", FOOT_MIN_M, TUBE_FOOT_M)]}
    fails, worst, out = {}, {}, []
    n = None
    for r in R1["routes"]:
        pl = np.array([[p[0], p[1]] for p in r["polyline_xzy"]], dtype=np.float64)
        seg = []
        for i in range(len(pl) - 1):
            L = max(1, int(math.ceil(np.hypot(*(pl[i + 1] - pl[i])))))
            seg.append(pl[i] + (pl[i + 1] - pl[i]) * np.linspace(0.0, 1.0, L, endpoint=False)[:, None])
        seg.append(pl[-1:])
        pts = np.vstack(seg)
        for wt, cls, need, tub in use.get(r["mode"], []):
            lab, cell = grids[cls]
            wmap, _ = widths[cls]
            n = wmap.shape[0]
            pad = tub + 20.0
            c0 = max(0, int((pts[:, 0].min() - pad + WIN) / step)); c1 = min(n, int((pts[:, 0].max() + pad + WIN) / step) + 1)
            r0 = max(0, int((pts[:, 1].min() - pad + WIN) / step)); r1 = min(n, int((pts[:, 1].max() + pad + WIN) / step) + 1)
            W = wmap[r0:r1, c0:c1]
            line = np.zeros(W.shape, bool)
            ci = np.clip(((pts[:, 0] + WIN) / step).astype(int) - c0, 0, W.shape[1] - 1)
            ri = np.clip(((pts[:, 1] + WIN) / step).astype(int) - r0, 0, W.shape[0] - 1)
            line[ri, ci] = True
            tube = ndimage.distance_transform_edt(~line) * step <= tub
            cx = -WIN + (np.arange(c0, c1) + 0.5) * step; cz = -WIN + (np.arange(r0, r1) + 0.5) * step
            CX, CZ = np.meshgrid(cx, cz)
            gc = np.clip(((CX + half) / cell).astype(int), 0, lab.shape[1] - 1); gr = np.clip(((CZ + half) / cell).astype(int), 0, lab.shape[0] - 1)
            LV = lab[gr, gc]
            gopen = (LV > 0) & (LV < 65535)
            sm = (CX - pts[0, 0]) ** 2 + (CZ - pts[0, 1]) ** 2 <= 12.0 ** 2
            em = (CX - pts[-1, 0]) ** 2 + (CZ - pts[-1, 1]) ** 2 <= 12.0 ** 2
            gl, _ = ndimage.label(gopen & tube, structure=np.ones((3, 3), dtype=int))
            ok_reach = bool((set(np.unique(gl[sm]).tolist()) - {0}) & (set(np.unique(gl[em]).tolist()) - {0}))
            wtube = tube_maximin(W, np.ones(W.shape, bool), tube, sm, em)
            wl = W[ri, ci]; k = int(np.argmin(wl))
            pin = r.get("pinch") or {}
            pw = None
            if "x" in pin:
                pw = float(wmap[min(n - 1, int((pin["z"] + WIN) / step)), min(n - 1, int((pin["x"] + WIN) / step))])
            ok = ok_reach and wtube >= need
            row = {"route": r["id"], "type": wt, "class": cls, "reach": ok_reach, "tube_m": tub, "gate_w_m": wtube,
                   "line_min_w_m": float(wl[k]), "line_min_at_xz": [round(float(pts[k][0])), round(float(pts[k][1]))],
                   "pinch": pin.get("name"), "pinch_w_m": pw, "need_m": need, "pass": ok}
            out.append(row)
            worst[wt] = min(worst.get(wt, 1e9), wtube)
            if not ok:
                fails.setdefault(wt, []).append(f"{r['id']}({'no reach, ' if not ok_reach else ''}{wtube:.0f} m)")
    res["r1_routes"] = out
    for o in out:
        print(f"R1 {o['type']:5s} {o['route']:16s} reach {'ok' if o['reach'] else 'NO'}  gate {o['gate_w_m']:5.1f} m (tube +-{o['tube_m']:.0f})  "
              f"line-min {o['line_min_w_m']:5.1f} m at ({o['line_min_at_xz'][0]},{o['line_min_at_xz'][1]})  pinch {o['pinch'] or '-'} {'' if o['pinch_w_m'] is None else '%.0f m' % o['pinch_w_m']}")
    for wt, need in [("tanks", VEH_GATE_M), ("light", VEH_GATE_M), ("hover", VEH_GATE_M), ("foot", FOOT_MIN_M)]:
        src = "tanks" if wt == "hover" else wt     # hover plans on the wraith grid (hooks.gd): the tanks rows
        rows = [o for o in out if o["type"] == src]
        nf = len(fails.get(src, []))
        gate(f"{wt} R1 routes reach Anvil, gate >= {need:g} m", bool(rows) and nf == 0,
             f"{len(rows) - nf}/{len(rows)} routes; narrowest {worst.get(src, 0):.0f} m" + (f"; FAIL {' '.join(fails[src])}" if nf else ""))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--tree", required=True)
    ap.add_argument("--height", required=True)
    ap.add_argument("--props")
    ap.add_argument("--add-props", action="append", default=[])
    ap.add_argument("--plant-wall", action="append", default=[])
    ap.add_argument("--routes", help="R1 routes.json: check the path rules on these routes instead of the 16 entry-point spokes")
    ap.add_argument("--json")
    ap.add_argument("--png")
    a = ap.parse_args()
    t0 = time.time()
    tree = os.path.abspath(a.tree)
    bake = load_bake(tree)
    mp = first(tree, ["data/v68/ridgefix/desert_map.json", "data/v67/desertrim/desert_map.json", "data/v66/desert/desert_map.json"])
    m = json.load(open(mp))
    n, step, half = m["ground"]["n"], m["ground"]["step_m"], m["ground"]["half_m"]
    hs = sha(a.height)
    want = m.get("sha256", {}).get("height_2m.r16", "")
    notes = []
    if hs != want:
        notes.append(f"NOTE height {hs[:12]} is not the map's {want[:12]} ({os.path.relpath(mp, tree)}): a stand-in height")
    h = np.fromfile(a.height, dtype="<u2").reshape(n, n).astype(np.float64) * m["code_m"] + m["offset_m"]
    pp = a.props or first(tree, ["data/v68/ridgefix/props.json", "data/v67/desertrim/props.json", "data/v66/desert/props.json"])
    pj = json.load(open(pp))
    props = list(pj["props"] if isinstance(pj, dict) else pj)
    src_desc = [f"props {os.path.basename(os.path.dirname(pp))}/{os.path.basename(pp)} sha {sha(pp)[:12]} ({len(props)})"]
    for sw, flagf, piecef, key in SWITCH_PIECES:
        env = os.environ.get("REACH_" + sw.upper(), "").lower()
        fp = os.path.join(tree, flagf)
        on = json.load(open(fp)).get("flags", {}).get(sw, False) if os.path.exists(fp) else False
        if env in ("on", "1", "true"): on = True
        if env in ("off", "0", "false"): on = False
        pf = os.path.join(tree, piecef)
        if not on or not os.path.exists(pf):
            src_desc.append(f"{sw} {'off' if os.path.exists(pf) else 'absent'}")
            continue
        d = json.load(open(pf))
        rows = [q for t in d.get("tors", []) for q in t.get("pieces", [])] if key == "tors" else d.get("pieces", [])
        props += rows
        src_desc.append(f"+ {sw} ON {piecef} sha {sha(pf)[:12]} ({len(rows)} pieces)")
    for x in a.add_props:
        q = json.load(open(x)); q = q["props"] if isinstance(q, dict) else q
        props += q
        src_desc.append(f"+ {os.path.basename(x)} sha {sha(x)[:12]} ({len(q)})")
    for w in a.plant_wall:
        q = planted_wall(w)
        props += q
        src_desc.append(f"+ planted wall {w} ({len(q)} boxes)")
    sv = json.load(open(first(tree, ["data/v67/survival_waves.json"])))["values"]
    deck = bake.deck_overlay(m, h, step, half)
    hn = deck[0]
    print("RINGGATES Y1 inputs: " + "; ".join(src_desc) + f"; height sha {hs[:12]}; map {os.path.relpath(mp, tree)}")
    for s in notes:
        print(s)

    grids = {}
    for cls in sorted({c for _, c, _ in ROUTES} | {"scarab"}):
        cfg = bake.NAV_CLASSES[cls]
        openm, _, lab, _ = bake.class_grid(cls, cfg, h, step, half, props, deck, m)
        grids[cls] = (lab, cfg["cell"])
    widths = {}
    for cls in sorted({c for _, c, _ in ROUTES} | {"scarab"}):
        widths[cls] = width_map(bake, hn, props, bake.NAV_CLASSES[cls]["slope"], step, half)

    res = {"inputs": src_desc, "notes": notes, "routes": {}, "survival": {}, "gates": []}
    lines = []
    ok_all = True

    def gate(label, ok, detail):
        nonlocal ok_all
        ok_all = ok_all and ok
        lines.append(f"{'PASS' if ok else 'FAIL'} {label}: {detail}")
        res["gates"].append({"gate": label, "pass": ok, "detail": detail})

    # ---------------------------------------------------------------- ring routes: ring edge -> pad edge
    if a.routes:
        route_gates(a.routes, grids, widths, half, step, gate, lines, res)
    else:   # the 16 entry-point spokes (no routes file)
        for wt, cls, veh in ROUTES:
            lab, cell = grids[cls]
            X, Z = grid_xz(lab.shape[0], cell, half)
            R = np.hypot(X, Z); B = bearing_of(X, Z)
            dst = (R >= PAD_R) & (R <= PAD_R + PAD_BAND)
            wmap, c0 = widths[cls]
            WX, WZ = grid_xz(wmap.shape[0], step, WIN)
            WR = np.hypot(WX, WZ); WB = bearing_of(WX, WZ)
            wdst = (WR >= PAD_R) & (WR <= PAD_R + PAD_BAND)
            srcs, wsrcs, brgs = [], [], []
            for i in range(BEARINGS):
                b = i * 360.0 / BEARINGS        # game angle: 0 = east (+x), 90 = south (+z), as beetle_drive.gd / P2 / RINGSHAPE
                ex, ez = ENTRY_R * math.cos(math.radians(b)), ENTRY_R * math.sin(math.radians(b))
                srcs.append(((X - ex) ** 2 + (Z - ez) ** 2 <= ENTRY_RAD ** 2) & (lab > 0) & (lab < 65535))
                wsrcs.append((WX - ex) ** 2 + (WZ - ez) ** 2 <= ENTRY_RAD ** 2)
                brgs.append(b)
            mm = maximin(wmap, wsrcs, wdst)
            rows = []
            n_ok = n_open = 0
            worst = None
            for i, b in enumerate(brgs):
                has_open = bool(srcs[i].any())
                r_ok, _ = reach(lab, srcs[i], dst) if has_open else (False, False)
                w = mm[i]
                n_open += has_open; n_ok += r_ok
                rows.append({"bearing": b, "start_open": has_open, "reach": r_ok, "gate_w_m": w})
                if has_open:
                    wv = w if w is not None else 0.0
                    worst = wv if worst is None else min(worst, wv)
            res["routes"][wt] = {"class": cls, "rows": rows}
            tbl = " ".join(f"{int(r['bearing']):03d}:{('-' if not r['start_open'] else ('X' if not r['reach'] else 'ok'))}/"
                           f"{('>=' + str(int(W_MAX))) if r['gate_w_m'] == W_MAX else (str(int(r['gate_w_m'])) if r['gate_w_m'] else '0')}" for r in rows)
            print(f"ROUTES {wt:5s} ({cls}): {tbl}")
            if n_open == 0:
                gate(f"{wt} reaches Anvil", False, "no entry point is open on this grid")
                continue
            gate(f"{wt} reaches Anvil", n_ok == n_open, f"{n_ok}/{n_open} ring-edge entry points reach the pad edge" + (f" ({BEARINGS - n_open} entry points closed on this grid)" if n_open < BEARINGS else ""))
            ws = [r["gate_w_m"] or 0.0 for r in rows if r["start_open"]]
            wmin = min(ws) if ws else 0.0
            wtxt = (">=" if wmin >= W_MAX else "") + f"{wmin:.0f} m"
            if veh:
                gate(f"{wt} min gate width >= {VEH_GATE_M:.0f} m", bool(ws) and wmin >= VEH_GATE_M, f"narrowest route bottleneck {wtxt} (per-sector table above)")
            else:
                lines.append(f"INFO {wt} min gate width: {wtxt} (no 28 m rule on foot)")


    # ---------------------------------------------------------------- survival table
    # infantry: Cicada landing band -> command siege ring
    lab, cell = grids["soldier"]
    X, Z = grid_xz(lab.shape[0], cell, half)
    R = np.hypot(X, Z)
    lr = sv["ship"].get("land_r_m", [300.0, 600.0]); lsm = float(sv["ship"].get("land_slope_max_deg", 12.0))
    sl2 = bake.cell_slope(hn, step)
    lz = (R >= lr[0]) & (R <= lr[1]) & (sl2 <= lsm) & (lab > 0) & (lab < 65535)
    siege = float(sv["command"].get("siege_r_m", 60.0))
    cmd = (R <= siege) & (lab > 0) & (lab < 65535)
    share = lz_share(lab, lz, cmd)
    res["survival"]["infantry"] = {"lz_cells": int(lz.sum()), "share_reaching_command": share}
    wmap, _ = widths["soldier"]
    WX, WZ = grid_xz(wmap.shape[0], step, WIN); WR = np.hypot(WX, WZ)
    wi = maximin(wmap, [(WR >= lr[0]) & (WR <= lr[1])], WR <= siege)[0]
    gate("survival infantry (waves 1-12 + endless ship_load) reach the command",
         lz.sum() > 0 and share >= INF_LZ_SHARE,
         f"{share * 100:.1f} % of {int(lz.sum())} landing cells (r {lr[0]:.0f}-{lr[1]:.0f} m, slope <= {lsm:.0f} deg) reach r <= {siege:.0f} m; widest bottleneck {wi:.0f} m; Anvil buildings not modelled")
    # Titan Beetles: spawn arc -> standoff. beetle_drive.gd steers STRAIGHT at the firebase (driver keys, no nav path), so the gate is the
    # straight lane: no closed cell within the walker's radius (scarab 24 m) of the line spawn -> standoff. Closed for the lane = steeper
    # than the scarab limit (18 deg) or under a prop taller than BEETLE_STEP_M (GUESS: the legs step over cover boulders up to that).
    # The scarab walk grid result is printed as INFO only (that grid closes on every 1.4 m boulder; the Beetle never plans on it).
    bt = sv["endless"]["beetles"]
    rad = float(bake.NAV_CLASSES["scarab"]["radius"])
    S = sv.get("spire", [4240, 4240]); F = sv.get("firebase", [0, 0])
    base = math.atan2(S[1] - F[1], S[0] - F[0])
    spread = math.radians(float(bt.get("spawn_spread_deg", 50.0)))
    sr = float(bt.get("spawn_r_m", 900.0)); so = float(bt.get("standoff_m", 160.0))
    c0 = int((half - WIN) / step); c1 = int((half + WIN) / step)
    blk = bake.cell_slope(hn[c0:c1 + 1, c0:c1 + 1], step) > bake.NAV_CLASSES["scarab"]["slope"]
    tall = [p for p in props if p["nav"] and p["dim"][1] > BEETLE_STEP_M and abs(p["x"]) < WIN + 60 and abs(p["z"]) < WIN + 60]
    blk |= bake.stamp_props(tall, blk.shape, step, half - c0 * step, 0.0)
    clr = ndimage.distance_transform_edt(~blk) * step
    lab, cell = grids["scarab"]
    X, Z = grid_xz(lab.shape[0], cell, half)
    goal = (np.hypot(X, Z) <= so + 10.0) & (lab > 0) & (lab < 65535)
    rows, bad = [], []
    for sgn in (1, -1):
        for f in np.linspace(0.5, 1.0, 6):
            ang = base + sgn * spread * f
            px, pz = F[0] + math.cos(ang) * sr, F[1] + math.sin(ang) * sr
            brg = (math.degrees(math.atan2(pz - F[1], px - F[0])) + 360) % 360   # game angle, 0 = east, 90 = south
            L = sr - so
            ux, uz = (F[0] - px) / sr, (F[1] - pz) / sr
            lane = min(float(clr[int((pz + uz * d + WIN) / step), int((px + ux * d + WIN) / step)]) for d in np.arange(0.0, L + 0.1, 2.0))
            ci = int((px + half) / cell); ri = int((pz + half) / cell)
            pick = np.zeros(lab.shape, bool); pick[max(0, ri - 3):ri + 4, max(0, ci - 3):ci + 4] = True
            pick &= (lab > 0) & (lab < 65535)
            gr = reach(lab, pick, goal)[0] if pick.any() else False
            ok = lane >= rad
            rows.append({"bearing": round(brg, 1), "lane_clear_half_m": lane, "lane_free_w_m": 2 * lane, "ok": ok, "scarab_grid_reach": gr})
            if not ok:
                bad.append(round(brg))
    res["survival"]["beetles"] = rows
    wmin = min(r["lane_free_w_m"] for r in rows)
    print("BEETLES straight lanes: " + " ".join(f"{int(r['bearing']):03d}:{'ok' if r['ok'] else 'X'}/{r['lane_free_w_m']:.0f}" for r in rows))
    gate("survival Titan Beetles (waves 8, 10 + endless) reach the standoff",
         not bad,
         f"{len(rows) - len(bad)}/{len(rows)} straight lanes (r {sr:.0f} -> {so:.0f} m, bearings {min(r['bearing'] for r in rows):.0f}-{max(r['bearing'] for r in rows):.0f}) "
         f"keep {rad:.0f} m clear each side; narrowest lane {wmin:.0f} m free" + (f"; FAIL at {bad}" if bad else ""))
    lines.append(f"INFO Beetles on the scarab walk grid (not used by beetle_drive.gd): {sum(r['scarab_grid_reach'] for r in rows)}/{len(rows)} spawn points connect to the standoff")
    lines.append("N/A survival Dragonfly bombers: air (agl_m %.0f), not gated" % float(sv["endless"]["bombers"].get("agl_m", 220.0)))

    for s in lines:
        print(s)
    nf = sum(1 for g in res["gates"] if not g["pass"])
    print(f"RINGGATES RESULT: {'PASS' if ok_all else 'FAIL'} ({len(res['gates']) - nf}/{len(res['gates'])} gates pass, {time.time() - t0:.0f} s)")
    res["result"] = "PASS" if ok_all else "FAIL"
    if a.json:
        json.dump(res, open(a.json, "w"), indent=1)
    if a.png:
        try:
            from PIL import Image
            wmap, _ = widths["wraith"]
            k = 2
            w = wmap[::k, ::k]
            img = np.zeros(w.shape + (3,), np.uint8)
            img[...] = (235, 222, 196)
            img[w < 0.5] = (70, 60, 50)
            img[(w >= 0.5) & (w < VEH_GATE_M)] = (200, 120, 60)
            WX, WZ = grid_xz(wmap.shape[0], step, WIN); WR = np.hypot(WX, WZ)[::k, ::k]
            img[np.abs(WR - RING_R) < 6] = (40, 120, 40)
            img[np.abs(WR - PAD_R) < 6] = (40, 40, 160)
            Image.fromarray(img).save(a.png)
        except Exception as e:      # the picture is a nice-to-have; the gauge result stands without it
            print("NOTE png not written:", e)
    sys.exit(0 if ok_all else 1)


if __name__ == "__main__":
    main()
