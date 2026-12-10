"""DESERTMAP (S-2026-11-26-DFBMAP): props on the desert and the walk grids every mover type paths on. Fiction: a video game.

  python -I tools/desert/bake_nav.py            bake data/v66/desert/props.json + nav_<class>.bin + nav_index.json
  python -I tools/desert/bake_nav.py --check    DESNAV-FRESH: every nav file was baked from today's height map and props (sha stamps)

Per class (data: nav_classes in this file, mirrored to nav_index.json; TUNING, UNRATIFIED):
  cell grid over the 12 km ground (soldier 2 m = the height map's cells; vehicles 4 m), a cell is open when its steepest
  triangle is under the class's slope limit, no prop footprint covers it, and (vehicles) the distance to the nearest closed
  cell is at least the class's radius (true clearance: a Scarab never plans through a 27 m canyon a soldier walks).
  Component labels (uint16, 0 = closed, 65535 = a pocket too small to matter) refuse an unreachable goal at once.
  64 m sectors; portals = runs of open cell pairs across each sector edge (one portal per run); edges inside a sector =
  the cheapest 8-neighbour path between its portals (Dijkstra over the sector's own cells), costs in decimetres x terrain.
Sampler mirror: heights are node codes; a cell's slope is the steeper of its two triangles with the sampler's diagonal
((c+1,r)-(c,r+1)), the same triangles as sim/v66/desert/terrain.gd and the collider.
"""
import hashlib, json, math, os, struct, sys, time
import numpy as np
from scipy import ndimage
from scipy.sparse import csr_matrix
from scipy.sparse.csgraph import dijkstra

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.normpath(os.path.join(HERE, "..", ".."))
D = os.environ.get("DESERT_DATA_DIR") or os.path.join(SRC, "data", "v66", "desert")   # x_desert_rim v3: DESERT_DATA_DIR bakes / reads a side folder (v3 baked while Godot still reads v2)
ROCKS = os.path.join(SRC, "assets", "candidates", "astra", "dfb01_r1")
SECTOR_M = 64.0
MAX_RUN = 10 ** 6                        # one portal per open run along a sector edge (fewer nodes for the runtime A*)
NAV_CLASSES = {
    # radius m, slope deg, cell m, extra cost per degree of slope (soft), uses
    "soldier": {"radius": 0.4, "slope": 38.0, "cell": 2.0, "slope_cost": 0.4, "who": "Marines, ODST, Spartans, Elites, Grunts, Jackals, Brutes on foot"},
    "ghost":   {"radius": 2.2, "slope": 28.0, "cell": 4.0, "slope_cost": 0.8, "who": "Ghost, Mongoose, Warthog class"},
    "wraith":  {"radius": 4.5, "slope": 22.0, "cell": 4.0, "slope_cost": 1.2, "who": "Wraith, Scorpion, Elephant class"},
    "locust":  {"radius": 6.0, "slope": 30.0, "cell": 4.0, "slope_cost": 0.6, "who": "Locust walker"},
    "scarab":  {"radius": 24.0, "slope": 18.0, "cell": 4.0, "slope_cost": 1.0, "who": "Scarab walker"},
}
SEED = 26112026
# x_desert_rim round 3 (Costa picked 28 m narrows "everything up to the Locust fits"): on the crest trail only (cells within TRAIL_PAD_M of
# rim_info trail.pts) the Locust's clearance pad is TRAIL_LOCUST_PAD cells instead of 1.5; every other class and cell keeps 1.5 (UNRATIFIED)
TRAIL_PAD_M = 20.0
TRAIL_LOCUST_PAD = float(os.environ.get("DESNAV_TRAIL_LOCUST_PAD", "1.25"))   # the least that joins both narrows (1.375 did not: tools/desert/rim_reach.py, 28 Nov)


def sha(b):
    return hashlib.sha256(b).hexdigest()


def load_heights():
    m = json.load(open(os.path.join(D, "desert_map.json")))
    n = m["ground"]["n"]
    codes = np.fromfile(os.path.join(D, "height_2m.r16"), dtype="<u2").reshape(n, n)
    h = codes.astype(np.float64) * m["code_m"] + m["offset_m"]
    return m, h


def cell_slope(h, step):
    """Steepest triangle slope (deg) of each cell, sampler diagonal: T1 = (c,r)(c+1,r)(c,r+1), T2 = (c+1,r)(c+1,r+1)(c,r+1)."""
    h00 = h[:-1, :-1]; h10 = h[:-1, 1:]; h01 = h[1:, :-1]; h11 = h[1:, 1:]
    g1 = np.hypot((h10 - h00) / step, (h01 - h00) / step)
    g2 = np.hypot((h11 - h01) / step, (h11 - h10) / step)
    return np.degrees(np.arctan(np.maximum(g1, g2))).astype(np.float32)


# ------------------------------------------------------------------ props
def place_props(m, h):
    rk = json.load(open(os.path.join(ROCKS, "dfb_rock_R1_manifest.json")))
    dims = {p["mesh"]: p["dimensions_game_XYZ"] for p in rk["pieces"]}
    sc = json.load(open(os.path.join(ROCKS, "dfb_scatter_R1_manifest.json")))
    sdims = {}
    for p in sc["pieces"]:
        nm = p.get("mesh") or p.get("id") or p.get("name")
        sdims[nm] = p.get("dimensions_game_XYZ") or p.get("dimensions_m") or [1.0, 0.5, 1.0]
    rng = np.random.default_rng(SEED + 11)
    half = m["ground"]["half_m"]; step = m["ground"]["step_m"]; n = m["ground"]["n"]
    pois = m["pois"]

    def hat(x, z):
        gx = (x + half) / step; gz = (z + half) / step
        c = min(int(gx), n - 2); r = min(int(gz), n - 2); u = gx - c; v = gz - r
        a, b, cc, d = h[r, c], h[r, c + 1], h[r + 1, c], h[r + 1, c + 1]
        return a + u * (b - a) + v * (cc - a) if u + v <= 1 else d + (1 - u) * (cc - d) + (1 - v) * (b - d)

    srng = np.random.default_rng(SEED + 77)   # x_desert_rim v2: the soft keep-out draws (own stream, so the placement stream is unchanged)
    sys.path.insert(0, HERE)
    from rim_keepout import soft_extra

    def clear_of_pois(x, z, extra):
        # v2: soft pad edge: the hard radius is 20 m inside today's, then a 20-40 m linear falloff (rejects dropped, never moved)
        ex = extra - 20.0 + soft_extra(x, z, float(srng.random()))
        for p in pois.values():
            if math.hypot(x - p["x"], z - p["z"]) < max(p["pad_m"], 60) + ex:
                return False
        return True

    gash = m["features"]["gash"]

    def near_gash(x, z, d):
        for (ax, az), (bx, bz) in zip(gash[:-1], gash[1:]):
            dx, dz = bx - ax, bz - az
            t = max(0.0, min(1.0, ((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz)))
            if math.hypot(x - ax - t * dx, z - az - t * dz) < d:
                return True
        return False

    props = []

    plats = [p for p in (m.get("hills") or {}).get("plateaus", []) if m["hills"].get("fix")]
    if plats:
        sys.path.insert(0, HERE)
        from hills_layer import on_way_up
    rim = m["features"].get("rim")
    ko = None
    gone = set()
    if rim:   # x_desert_rim: no rock or prop on a ramp, the crest trail, a bridge deck, an abutment or a rich pad; buttes under the rim are gone
        sys.path.insert(0, HERE)
        from rim_keepout import Keepout
        from rim_layer import RIM, segdist
        ko = Keepout(rim)
        for i, b in enumerate(m["features"]["buttes"]):
            if float(segdist(RIM, np.array([b[0]]), np.array([b[1]]))[0]) < 400.0:
                gone.add(i)   # butte 8 (1759, 1452) sits under P2: the rim layer overrides it, so its boulder skirt goes too

    def add(mesh, x, z, yaw, nav=True, kind="rock"):
        dm = dims.get(mesh) or sdims.get(mesh) or [1, 1, 1]
        u = 1.0 if kind == "cover_boulder" else float(srng.random())   # cover_plan already thinned its boulders softly; v2: one soft draw per prop for both keep-outs (density falls off over 20-40 m; a reject is dropped)
        if nav and plats and on_way_up(plats, x, z, 6.0 + 0.5 * max(dm[0], dm[2]) + soft_extra(x, z, u)):   # x_desert_hills FIX-CLEAR: no rock on a way up
            return
        if ko is not None and not ko.clear(x, z, 0.5 * max(dm[0], dm[2]) + soft_extra(x, z, u)):   # x_desert_rim keep-out (v2: soft)
            return
        y = hat(x, z) - 0.15 * dm[1]
        props.append({"mesh": mesh, "x": round(x, 2), "z": round(z, 2), "y": round(float(y), 3), "yaw": round(yaw, 4),
                      "dim": [round(float(v), 2) for v in dm], "nav": nav, "kind": kind})

    small = ["dfb_rock_boulder_cleat_R1", "dfb_rock_boulder_sail_R1", "dfb_rock_boulder_table_R1"]
    mid = ["dfb_rock_outcrop_keel_R1", "dfb_rock_outcrop_saddle_R1", "dfb_rock_outcrop_stair_R1"]
    big = ["dfb_rock_cliff_brow_R1", "dfb_rock_cliff_flute_R1", "dfb_rock_cliff_ramp_R1"]
    # boulder skirts round every butte
    rb = {bt["i"]: bt for bt in (rim or {}).get("buttes", [])} if rim and int(rim.get("version", 2)) >= 4 else None
    for bi, (bx, bz, R, H, ang, asp) in enumerate(m["features"]["buttes"]):
        if bi in gone:
            continue
        if rb is not None:   # x_desert_rim v4: the stepped buttes are rebuilt as natural mesas (moved / resized) or removed under the Rim
            if bi not in rb:
                continue
            bx, bz, R = float(rb[bi]["x"]), float(rb[bi]["z"]), float(rb[bi]["r"])
        for i in range(int(18 + R / 12)):
            a = rng.uniform(0, 2 * math.pi); d = R * rng.uniform(0.85, 1.05) + rng.uniform(5, 110)
            x = bx + math.cos(a) * d; z = bz + math.sin(a) * d
            if clear_of_pois(x, z, 120):
                pick = big if rng.random() < 0.12 else (mid if rng.random() < 0.35 else small)
                add(pick[int(rng.integers(len(pick)))], x, z, float(rng.uniform(0, 2 * math.pi)))
    # outcrops scattered on the open desert (never on a pad, never on the Gash floor)
    tries = 0
    while sum(1 for p in props if p["kind"] == "rock") < 900 and tries < 20000:
        tries += 1
        x, z = rng.uniform(-5500, 5500, 2)
        if not clear_of_pois(x, z, 180) or near_gash(x, z, 90):
            continue
        cl = int(rng.integers(3, 9))
        for k in range(cl):
            xx = x + rng.normal(0, 18); zz = z + rng.normal(0, 18)
            pick = mid if k == 0 else small
            add(pick[int(rng.integers(len(pick)))], xx, zz, float(rng.uniform(0, 2 * math.pi)))
    # x_desert_rim v3: talus boulder fields at the foot of each cliff band (a 20-35 deg cell with a > 45 deg face within 16 m above it) and a
    # few fallen blocks on the bench (gentle cells 52-68 m over g0 near the Rim). Its own rng stream; the soft road keep-out in add() applies.
    if rim and int(rim.get("version", 2)) >= 3:
        trng = np.random.default_rng(SEED + 333)
        c0, c1 = int((-1100 + half) / step), int((5100 + half) / step); r0, r1 = int((-1100 + half) / step), int((4700 + half) / step)
        H4 = h[r0:r1:2, c0:c1:2].astype(np.float32)
        gz4, gx4 = np.gradient(H4, 2 * step); sl4 = np.degrees(np.arctan(np.hypot(gx4, gz4)))
        steep = sl4 > 45.0
        k = 4   # 16 m at 4 m cells
        above = ndimage.maximum_filter(np.where(steep, H4, -1e9), size=2 * k + 1)   # the highest steep cell within 16 m
        cand = (sl4 >= 20.0) & (sl4 <= 35.0) & (above > H4 + 3.0)
        rr, cc = np.nonzero(cand)
        n_t = 0
        if len(rr):
            pick = trng.choice(len(rr), size=min(len(rr), 700), replace=False)
            for i in pick:
                x = -half + (c0 + 2 * cc[i]) * step + trng.uniform(-2, 2); z = -half + (r0 + 2 * rr[i]) * step + trng.uniform(-2, 2)
                for j in range(int(trng.integers(1, 4))):
                    xx_ = x + trng.normal(0, 4); zz_ = z + trng.normal(0, 4)
                    pk = small if trng.random() < 0.8 else mid
                    before = len(props)
                    add(pk[int(trng.integers(len(pk)))], xx_, zz_, float(trng.uniform(0, 2 * math.pi)), nav=True, kind="talus")
                    n_t += len(props) - before
        g0 = float(rim["g0"])
        bench = (sl4 < 10.0) & (H4 > g0 + 52.0) & (H4 < g0 + 68.0)
        br, bc = np.nonzero(bench)
        n_b = 0
        if len(br):
            for i in trng.choice(len(br), size=min(len(br), 40), replace=False):
                x = -half + (c0 + 2 * bc[i]) * step; z = -half + (r0 + 2 * br[i]) * step
                before = len(props)
                add(big[int(trng.integers(len(big)))] if trng.random() < 0.4 else mid[int(trng.integers(len(mid)))], x, z, float(trng.uniform(0, 2 * math.pi)), nav=True, kind="fallen_block")
                n_b += len(props) - before
        print(f"v3 talus: {int(cand.sum())} candidate cells, {n_t} talus rocks, {n_b} fallen blocks on the bench")
    # x_desert_rim v4: the neck spires close their rock footprint on the walk grids (the mesh is solid); the tunnel bore (plus its 1.5 m liner)
    # stays open, so the trail runs through. Two boxes either side of the bore, local x across, z along (yaw = atan2(dir.x, dir.z)).
    for sp in (rim or {}).get("spires", []):
        yaw = math.atan2(sp["dir"][0], sp["dir"][1]); ax_, az_ = math.cos(yaw), -math.sin(yaw)   # local +x in world (x, z)
        inner = sp["tunnel_w"] / 2.0 + 1.5; outer = sp["footprint"][1] / 2.0; w = outer - inner
        for sgn in (-1, 1):
            off = sgn * (inner + w / 2.0)
            props.append({"mesh": "", "x": round(sp["x"] + ax_ * off, 2), "z": round(sp["z"] + az_ * off, 2), "y": sp["floor_y"], "yaw": round(yaw, 5),
                          "dim": [round(w, 2), 95.0, float(sp["footprint"][0])], "nav": True, "kind": "footprint_spire", "body": False})
    # scatter (Costa: keep as it is): small, no walk-grid effect
    snames = [k for k in sdims.keys()]
    for i in range(6000):
        x, z = rng.uniform(-5600, 5600, 2)
        if not clear_of_pois(x, z, 30):
            continue
        add(snames[int(rng.integers(len(snames)))], x, z, float(rng.uniform(0, 2 * math.pi)), nav=False, kind="scatter")
    # Costa's cover plan (data/v66/desert/cover_plan.json, tools/desert/cover_plan.py) goes into the game: its boulder clusters become DFB-01
    # boulders (drawn, collide near the player, closed on the walk grids); its buildings, wrecks and oasis ponds close their footprints on the
    # walk grids (they bring their own collision); kind tells them apart
    cp_path = os.path.join(D, "cover_plan.json")
    if os.path.exists(cp_path):
        cp = json.load(open(cp_path))
        L = cp["layers"]
        for cl in L.get("boulders", []):
            for bx, bz, sz in cl:
                piece = small[0] if sz < 2.0 else (small[1] if sz < 3.0 else small[2])
                add(piece, float(bx), float(bz), float(rng.uniform(0, 2 * math.pi)), nav=True, kind="cover_boulder")
        for c in L.get("glass_city", []):
            for b in c["buildings"]:
                props.append({"mesh": "", "x": b["x"], "z": b["z"], "y": b["y"], "yaw": b["yaw"], "dim": [b["w"], max(3.0, b["standing"] * 3.5), b["d"]],
                              "nav": True, "kind": "footprint_building", "body": False})
        for hk in L.get("hulk", []):
            props.append({"mesh": "", "x": hk["x"], "z": hk["z"], "y": hk["y"], "yaw": hk["yaw"], "dim": [hk["len"], hk["h"], hk["w"]],
                          "nav": True, "kind": "footprint_hulk", "body": False})
        for o in L.get("oasis", []):
            r2 = o["pond_r"] * 1.6
            props.append({"mesh": "", "x": o["x"], "z": o["z"], "y": o["y"], "yaw": 0.0, "dim": [r2, 1.0, r2], "nav": True, "kind": "footprint_pond", "body": False})
    return props


def stamp_props(props, shape_cells, cell, half, pad):
    """Closed cells under every nav prop's rotated footprint (inflated by pad m)."""
    mask = np.zeros(shape_cells, dtype=bool)
    nr, nc = shape_cells
    for p in props:
        if not p["nav"]:
            continue
        hx = p["dim"][0] * 0.5 + pad; hz = p["dim"][2] * 0.5 + pad
        rad = math.hypot(hx, hz)
        c0 = max(0, int((p["x"] - rad + half) / cell)); c1 = min(nc - 1, int((p["x"] + rad + half) / cell))
        r0 = max(0, int((p["z"] - rad + half) / cell)); r1 = min(nr - 1, int((p["z"] + rad + half) / cell))
        if c1 < c0 or r1 < r0:
            continue
        cs = np.arange(c0, c1 + 1); rs = np.arange(r0, r1 + 1)
        X, Z = np.meshgrid(-half + (cs + 0.5) * cell - p["x"], -half + (rs + 0.5) * cell - p["z"])
        ca, sa = math.cos(p["yaw"]), math.sin(p["yaw"])
        u = X * ca - Z * sa; v = X * sa + Z * ca          # Godot yaw about +Y: local x = (cos, 0, -sin)
        inside = (np.abs(u) <= hx) & (np.abs(v) <= hz)
        mask[r0:r1 + 1, c0:c1 + 1] |= inside
    return mask


# ------------------------------------------------------------------ classes
def deck_overlay(m, h, step, half):
    """x_desert_rim bridges: the walk grids see each deck as ground (deck top, abutment to abutment) so the cells across the Gash open
    for every class that fits between the rails; the rails close a strip along both sides, so the deck is entered only at its ends and the
    canyon floor under it is cut off. Returns (h_nav, rail_props, deck_lat) or (h, [], None) with no rim / bridges switched off."""
    rim = m["features"].get("rim")
    if not rim or not rim.get("bridges_enabled", True):
        return h, [], None
    sys.path.insert(0, HERE)
    from rim_keepout import deck_lines, deck_frac, DECK_W, RAIL_W
    hn = h.copy()
    n = h.shape[0]
    lat = np.full(h.shape, np.inf, dtype=np.float32)      # |lateral| m from the nearest deck's centre line, inside its length only
    rails = []
    for a, b in deck_lines(rim):
        dx, dz = b[0] - a[0], b[2] - a[2]; L = math.hypot(dx, dz); ux, uz = dx / L, dz / L
        x0 = min(a[0], b[0]) - DECK_W; x1 = max(a[0], b[0]) + DECK_W; z0 = min(a[2], b[2]) - DECK_W; z1 = max(a[2], b[2]) + DECK_W
        c0, c1 = max(0, int((x0 + half) / step)), min(n, int((x1 + half) / step) + 2)
        r0, r1 = max(0, int((z0 + half) / step)), min(n, int((z1 + half) / step) + 2)
        X, Z = np.meshgrid(-half + np.arange(c0, c1) * step, -half + np.arange(r0, r1) * step)
        t = ((X - a[0]) * ux + (Z - a[2]) * uz) / L
        lt = np.abs(-(X - a[0]) * uz + (Z - a[2]) * ux)
        on = (t >= 0) & (t <= 1) & (lt <= DECK_W / 2)
        dy = a[1] + (b[1] - a[1]) * deck_frac(t * L, L)   # flat over each abutment pad, straight between
        sub = hn[r0:r1, c0:c1]
        hn[r0:r1, c0:c1] = np.where(on, np.maximum(sub, dy), sub)
        ls = lat[r0:r1, c0:c1]
        # the open strip runs 16 m past each deck end onto the pad: the rails' planner pad closes the cells just beyond their ends, which
        # cut the deck off from its pads for the Wraith and Locust classes (rim_reach, first pass)
        on_s = (t >= -16.0 / L) & (t <= 1 + 16.0 / L) & (lt <= DECK_W / 2)
        lat[r0:r1, c0:c1] = np.where(on_s, np.minimum(ls, lt), ls)
        yaw = math.atan2(-dz, dx)
        for side in (-1, 1):
            off = side * (DECK_W / 2 + RAIL_W / 2)   # v2: rails outside the 24 m lane (Claude2 J38 refit)
            rails.append({"mesh": "", "x": (a[0] + b[0]) / 2 - uz * off, "z": (a[2] + b[2]) / 2 + ux * off, "y": 0.0, "yaw": yaw,
                          "dim": [L, 1.1, RAIL_W], "nav": True, "kind": "bridge_rail"})
    return hn, rails, lat


def trail_mask(m, n_cells, cell, half):
    """Cells whose centre is within TRAIL_PAD_M of the crest trail polyline (rim_info trail.pts), or None with no rim."""
    rim = m["features"].get("rim") if m else None
    if not rim:
        return None
    pts = rim["trail"]["pts"]
    segs = list(zip(pts[:-1], pts[1:]))
    if int(rim.get("version", 2)) >= 3:   # x_desert_rim v3+: the ledge roads are 32 m shelves (cut wall above, cliff below): the Locust needs the
        for p in rim["plateaus"]:          # same lane as on the trail, or its 12 m planner margin closes every road (rim_reach: Locust 0/3)
            rp = [q[:2] for q in p.get("ramp_path", [])]
            segs += list(zip(rp[:-1], rp[1:]))
        for bt in rim.get("buttes", []):   # v4: the rebuilt buttes' ledge roads (32 m) too
            rp = [q[:2] for q in bt["road_path"]]
            segs += list(zip(rp[:-1], rp[1:]))
        for rd in (rim.get("ridgefix_v68") or {}).get("roads", []):   # RIDGEFIX_V68: the Spire-side ledge roads (same Locust lane)
            rp = [q[:2] for q in rd["road_path"]]
            segs += list(zip(rp[:-1], rp[1:]))
    mask = np.zeros((n_cells, n_cells), dtype=bool)
    for (ax, az), (bx, bz) in segs:
        x0, x1 = min(ax, bx) - TRAIL_PAD_M, max(ax, bx) + TRAIL_PAD_M; z0, z1 = min(az, bz) - TRAIL_PAD_M, max(az, bz) + TRAIL_PAD_M
        c0, c1 = max(0, int((x0 + half) / cell)), min(n_cells, int((x1 + half) / cell) + 1)
        r0, r1 = max(0, int((z0 + half) / cell)), min(n_cells, int((z1 + half) / cell) + 1)
        X, Z = np.meshgrid(-half + (np.arange(c0, c1) + 0.5) * cell, -half + (np.arange(r0, r1) + 0.5) * cell)
        dx, dz = bx - ax, bz - az; L2 = max(dx * dx + dz * dz, 1e-9)
        t = np.clip(((X - ax) * dx + (Z - az) * dz) / L2, 0, 1)
        mask[r0:r1, c0:c1] |= np.hypot(X - ax - t * dx, Z - az - t * dz) <= TRAIL_PAD_M
    return mask


def class_grid(name, cfg, h, step, half, props, deck=None, m=None):
    cell = cfg["cell"]
    k = int(round(cell / step))
    deck_lat = None
    if deck is not None and deck[2] is not None:   # x_desert_rim: decks as ground, rails as props (walk grids only; props.json never sees them)
        h = deck[0]
        props = list(props) + deck[1]
        deck_lat = deck[2]
    sl = cell_slope(h, step)                        # 6000 x 6000 at 2 m
    if k > 1:
        n2 = sl.shape[0] // k
        sl = sl[:n2 * k, :n2 * k].reshape(n2, k, n2, k).max(axis=(1, 3))
    blocked = sl > cfg["slope"]
    # a cell is closed when the footprint reaches any part of it: the centre test is padded by half the cell diagonal (DESNAV-REACH found
    # Locust and Scarab legs grazing boulders that covered no cell centre)
    blocked |= stamp_props(props, blocked.shape, cell, half, (0.3 if name == "soldier" else 0.5) + cell * 0.7072)
    # the outer 2 cells are closed (the world ends at 6 km)
    blocked[:2, :] = True; blocked[-2:, :] = True; blocked[:, :2] = True; blocked[:, -2:] = True
    if cfg["radius"] > cell * 0.5:
        clr = ndimage.distance_transform_edt(~blocked) * cell
        openm = clr >= cfg["radius"] + cell * 1.5   # a point anywhere in an open cell keeps the radius (DESNAV-REACH: a Scarab leg grazed boulders at + 0.5 cell)
        if name == "locust":   # x_desert_rim round 3: the Locust's lane through the 28 m narrows (crest-trail cells only)
            tm = trail_mask(m, openm.shape[0], cell, half)
            if tm is not None:
                openm |= tm & (clr >= cfg["radius"] + cell * TRAIL_LOCUST_PAD)
    else:
        openm = ~blocked
    if deck_lat is not None:   # the deck's centre strip stays open for every class that fits between the rails (the clearance pad above is planner margin)
        from rim_keepout import DECK_W, RAIL_W
        room = DECK_W / 2 - cfg["radius"] - 0.5          # v2: rails outside the lane, so the whole 24 m is the deck; how far the mover's centre may stray from the deck centre line
        if room > 0:
            lt = deck_lat[:-1, :-1]                                 # node (c, r) = the cell's corner at 2 m
            if k > 1:
                n2 = sl.shape[0]
                lt = lt[:n2 * k, :n2 * k].reshape(n2, k, n2, k)[:, k // 2, :, k // 2]   # the cell centre's node
            strip = (lt <= room) & (sl <= cfg["slope"])
            openm |= strip
    cost = np.clip(10 + sl * cfg["slope_cost"], 10, 250).astype(np.uint8)
    cost[~openm] = 255
    lab, nlab = ndimage.label(openm, structure=np.ones((3, 3), dtype=int))
    sizes = np.bincount(lab.ravel())
    sizes[0] = 0
    order = np.argsort(-sizes[1:], kind="stable") + 1          # biggest component = label 1
    remap = np.zeros(nlab + 1, dtype=np.int64)
    remap[order] = np.arange(1, nlab + 1)
    lab = remap[lab]
    min_cells = max(4, int(400.0 / (cell * cell)))            # a pocket under 400 m2 is not worth a path
    small = np.isin(lab, np.where(np.bincount(lab.ravel()) < min_cells)[0]) & (lab > 0)
    lab = np.where(lab > 65534, 65535, lab)
    lab[small] = 65535
    return openm, cost, lab.astype(np.uint16), sl


def build_graph(openm, cost, cell):
    """Portal graph: nodes = cells on sector edges, edges = cheapest in-sector paths + the hop across the edge."""
    n = openm.shape[0]
    S = int(round(SECTOR_M / cell))
    ns = (n + S - 1) // S
    node_of = {}
    nodes = []
    cross = []

    def nid(cidx):
        if cidx not in node_of:
            node_of[cidx] = len(nodes)
            nodes.append(cidx)
        return node_of[cidx]

    def runs(ok):
        out = []; i = 0
        while i < len(ok):
            if ok[i]:
                j = i
                while j < len(ok) and ok[j] and j - i < MAX_RUN:
                    j += 1
                out.append((i, j)); i = j
            else:
                i += 1
        return out

    for sy in range(ns):
        for sx in range(ns):
            x1 = min((sx + 1) * S, n) - 1; y1 = min((sy + 1) * S, n) - 1
            ys = np.arange(sy * S, y1 + 1); xs = np.arange(sx * S, x1 + 1)
            if x1 + 1 < n:      # east edge
                ok = openm[ys, x1] & openm[ys, x1 + 1]
                for a, b in runs(ok):
                    r = ys[(a + b - 1) // 2]
                    ia = nid(int(r * n + x1)); ib = nid(int(r * n + x1 + 1))
                    cross.append((ia, ib))
            if y1 + 1 < n:      # south edge
                ok = openm[y1, xs] & openm[y1 + 1, xs]
                for a, b in runs(ok):
                    c = xs[(a + b - 1) // 2]
                    ia = nid(int(y1 * n + c)); ib = nid(int((y1 + 1) * n + c))
                    cross.append((ia, ib))
    nodes_arr = np.array(nodes, dtype=np.int64)
    nsec = (nodes_arr // n // S) * ns + (nodes_arr % n // S)
    edges = []
    for a, b in cross:
        ca, cb = int(cost[nodes[a] // n, nodes[a] % n]), int(cost[nodes[b] // n, nodes[b] % n])
        w = int(round(cell * 10 * (ca + cb) / 20.0))
        edges.append((a, b, w)); edges.append((b, a, w))
    # in-sector edges
    order = np.argsort(nsec, kind="stable")
    sec_sorted = nsec[order]
    bounds = np.searchsorted(sec_sorted, np.arange(ns * ns + 1))
    diag = math.sqrt(2.0)
    for s in range(ns * ns):
        idxs = order[bounds[s]:bounds[s + 1]]
        if len(idxs) < 2:
            continue
        sy, sx = divmod(s, ns)
        y0, x0 = sy * S, sx * S
        y1, x1 = min(y0 + S, n), min(x0 + S, n)
        sub_open = openm[y0:y1, x0:x1]
        sub_cost = cost[y0:y1, x0:x1].astype(np.float64)
        hh, ww = sub_open.shape
        ids = -np.ones((hh, ww), dtype=np.int64)
        oc = np.argwhere(sub_open)
        ids[oc[:, 0], oc[:, 1]] = np.arange(len(oc))
        rows = []; cols = []; ws = []
        # (A slice, B slice, corner cells that must be open for a diagonal), offsets (0,1) (1,0) (1,1) (1,-1)
        specs = [
            ((slice(0, hh), slice(0, ww - 1)), (slice(0, hh), slice(1, ww)), None, 1.0),
            ((slice(0, hh - 1), slice(0, ww)), (slice(1, hh), slice(0, ww)), None, 1.0),
            ((slice(0, hh - 1), slice(0, ww - 1)), (slice(1, hh), slice(1, ww)), ((slice(0, hh - 1), slice(1, ww)), (slice(1, hh), slice(0, ww - 1))), diag),
            ((slice(0, hh - 1), slice(1, ww)), (slice(1, hh), slice(0, ww - 1)), ((slice(0, hh - 1), slice(0, ww - 1)), (slice(1, hh), slice(1, ww))), diag),
        ]
        for sa, sb, corner, L in specs:
            A = ids[sa]; B = ids[sb]
            okm = (A >= 0) & (B >= 0)
            if corner is not None:      # no corner cutting past a closed cell
                okm &= sub_open[corner[0]] & sub_open[corner[1]]
            ca = sub_cost[sa][okm]; cb = sub_cost[sb][okm]
            w = cell * 10 * L * (ca + cb) / 20.0
            rows.append(A[okm]); cols.append(B[okm]); ws.append(w)
            rows.append(B[okm]); cols.append(A[okm]); ws.append(w)
        rows = np.concatenate(rows); cols = np.concatenate(cols); ws = np.concatenate(ws)
        if rows.size == 0:
            continue
        G = csr_matrix((ws, (rows, cols)), shape=(len(oc), len(oc)))
        src_cells = nodes_arr[idxs]
        local = ids[src_cells // n - y0, src_cells % n - x0]
        dist = dijkstra(G, indices=local)[:, local]
        np.fill_diagonal(dist, np.inf)
        ii, jj = np.nonzero(np.isfinite(dist))
        for i, j in zip(ii.tolist(), jj.tolist()):
            edges.append((int(idxs[i]), int(idxs[j]), int(round(dist[i, j]))))
    edges.sort()
    src = np.array([e[0] for e in edges], dtype=np.int32)
    dst = np.array([e[1] for e in edges], dtype=np.int32)
    wts = np.array([e[2] for e in edges], dtype=np.int32)
    offs = np.searchsorted(src, np.arange(len(nodes) + 1)).astype(np.int32)
    return nodes_arr.astype(np.int32), nsec.astype(np.int32), offs, dst, wts, S, ns


def write_class(name, cfg, openm, cost, lab, graph):
    nodes, nsec, offs, dst, wts, S, ns = graph
    n = openm.shape[0]
    hdr = {"class": name, "n": n, "cell": cfg["cell"], "half": 6000.0, "sector_cells": S, "sectors": ns,
           "nodes": int(len(nodes)), "edges": int(len(dst)), "radius": cfg["radius"], "slope": cfg["slope"],
           "layout": "magic DESNAV1, u32 header length, header JSON, then: labels u16[n*n], cost u8[n*n], nodes i32, node_sector i32, offs i32[nodes+1], dst i32, wts i32"}
    hb = json.dumps(hdr).encode()
    blob = b"DESNAV1\0" + struct.pack("<I", len(hb)) + hb
    blob += lab.astype("<u2").tobytes() + cost.astype(np.uint8).tobytes()
    blob += nodes.astype("<i4").tobytes() + nsec.astype("<i4").tobytes() + offs.astype("<i4").tobytes()
    blob += dst.astype("<i4").tobytes() + wts.astype("<i4").tobytes()
    open(os.path.join(D, f"nav_{name}.bin"), "wb").write(blob)
    return sha(blob), hdr


def bridge_stamp(m):
    rim = m["features"].get("rim")
    if not rim:
        return {"rim": False}
    on = bool(rim.get("bridges_enabled", True))
    return {"rim": True, "trail_locust_pad": TRAIL_LOCUST_PAD, "bridges_enabled": on, "decks": [[b["ends"][0], b["ends"][1]] for b in rim.get("bridges", [])] if on else []}


def main():
    check = "--check" in sys.argv
    only = [a.split("=", 1)[1] for a in sys.argv if a.startswith("--only=")]
    m, h = load_heights()
    hsha = m["sha256"]["height_2m.r16"]
    if check:
        idx = json.load(open(os.path.join(D, "nav_index.json")))
        ok = idx["height_sha256"] == hsha
        psha = sha(open(os.path.join(D, "props.json"), "rb").read())
        ok = ok and idx["props_sha256"] == psha
        ok = ok and idx.get("bridges", {"rim": False}) == bridge_stamp(m)   # x_desert_rim: the walk grids' decks match the map's bridge switch
        for k, v in idx["classes"].items():
            ok = ok and sha(open(os.path.join(D, f"nav_{k}.bin"), "rb").read()) == v["sha256"]
        print(f"DESNAV-FRESH: {'PASS' if ok else 'FAIL'} (height {hsha[:12]}, props {psha[:12]})")
        sys.exit(0 if ok else 1)
    t0 = time.time()
    props = place_props(m, h)
    pj = json.dumps({"_comment": "DESERTMAP props: Astra DFB-01 R1 rocks + scatter, FILL (Rule 5, candidates). y = ground - 15 % of height (bedded).", "props": props}, indent=0).encode()
    open(os.path.join(D, "props.json"), "wb").write(pj)
    print("props", len(props), "rocks", sum(p["nav"] for p in props), f"{time.time() - t0:.1f}s")
    idx = {"height_sha256": hsha, "props_sha256": sha(pj), "sector_m": SECTOR_M, "classes": {}}
    deck = deck_overlay(m, h, m["ground"]["step_m"], m["ground"]["half_m"])
    if m["features"].get("rim"):
        idx["bridges"] = bridge_stamp(m)
    old = {}
    if os.path.exists(os.path.join(D, "nav_index.json")):
        old = json.load(open(os.path.join(D, "nav_index.json"))).get("classes", {})
    for name, cfg in NAV_CLASSES.items():
        if only and name not in only:
            if name in old:
                idx["classes"][name] = old[name]
            continue
        t1 = time.time()
        openm, cost, lab, sl = class_grid(name, cfg, h, m["ground"]["step_m"], m["ground"]["half_m"], props, deck, m)
        g = build_graph(openm, cost, cfg["cell"])
        s, hdr = write_class(name, cfg, openm, cost, lab, g)
        biggest = int((lab == 1).sum()); total = int(openm.sum())
        idx["classes"][name] = dict(cfg, sha256=s, nodes=hdr["nodes"], edges=hdr["edges"], open_cells=total,
                                    main_component_share=round(biggest / max(total, 1), 4))
        print(f"{name}: open {total} cells, main component {biggest / max(total, 1):.3f}, nodes {hdr['nodes']}, edges {hdr['edges']}, {time.time() - t1:.0f}s")
    json.dump(idx, open(os.path.join(D, "nav_index.json"), "w"), indent=1)
    print(f"DESNAV: baked in {time.time() - t0:.0f}s")


if __name__ == "__main__":
    main()
