"""RIDGEFIX_V68 (Costa 10 Dec 2026): post-pass on the Rim v4 height map.
 1) ridge paths: 3 ledge roads up the Spire-facing (SE) flank of the Rim (P1, P2, P3), 32 m wide, <= 8.5 deg, cut wall 70 deg, fill 35 deg.
 2) facet smoothing: the hills layer was bilinear-upsampled from a coarse grid; gentle ground shows flat rectangular facets with creases
    (read in game / on the tac map as old flat pads). Gaussian smoothing on gentle ground only, away from pads, bridges, roads, cliffs.
 3) runway (optional --runway): 800 m x 60 m flat strip near Firebase Anvil.
Usage: python3 -I ridgefix.py <in height_2m.r16> <in desert_map.json> <out dir> [--runway] [--no-smooth] [--no-roads]
"""
import json, math, os, sys
import numpy as np
from scipy import ndimage
N, STEP, HALF = 6001, 2.0, 6000.0
ROAD_IDS = os.environ.get("RF_ROADS", "P1,P2").split(",")
HEADS = {kv.split("=")[0]: int(kv.split("=")[1]) for kv in os.environ.get("RF_HEADS", "").split(",") if "=" in kv}
TOOLS = os.environ.get("DESERT_TOOLS", "")
src, mapj, out = sys.argv[1:4]
RUNWAY = "--runway" in sys.argv; SMOOTH = "--no-smooth" not in sys.argv; ROADS = "--no-roads" not in sys.argv
raw = np.fromfile(src, dtype="<u2")
assert raw.size == N * N, raw.size
h0 = raw.reshape(N, N).astype(np.float32) * 0.005 - 50.0
h = h0.copy()
M = json.load(open(mapj)); rim = M["features"]["rim"]; pois = M["pois"]
def cell(x, z): return int(round((z + HALF) / STEP)), int(round((x + HALF) / STEP))
def H(x, z): r, c = cell(x, z); return float(h0[r, c])
RIM = [(350, 3250), (1150, 2450), (1950, 1650), (2800, 950), (3700, 350)]
info = {"version": 1, "roads": [], "runway": None}

def carve(pts, prof, half, window, cut_deg=70.0, fill_deg=35.0, end_flat=0.0, reach=None):
    """pts polyline [(x,z)], prof heights at pts; clip h into [profile - fill slope, profile + cut slope] around the road."""
    x0w, x1w, z0w, z1w = window
    r0, c0 = cell(x0w, z0w); r1, c1 = cell(x1w, z1w)
    r0, c0 = max(r0, 0), max(c0, 0); r1, c1 = min(r1, N - 1), min(c1, N - 1)
    zs = -HALF + np.arange(r0, r1 + 1) * STEP; xs = -HALF + np.arange(c0, c1 + 1) * STEP
    X, Z = np.meshgrid(xs, zs)
    best = np.full(X.shape, 1e9); P = np.zeros(X.shape)
    for i in range(len(pts) - 1):
        (ax, az), (bx, bz) = pts[i], pts[i + 1]; ha, hb = prof[i], prof[i + 1]
        vx, vz = bx - ax, bz - az; L2 = vx * vx + vz * vz
        t = np.clip(((X - ax) * vx + (Z - az) * vz) / L2, 0, 1)
        d = np.hypot(X - (ax + t * vx), Z - (az + t * vz))
        m = d < best; best = np.where(m, d, best); P = np.where(m, ha + (hb - ha) * t, P)
    e = np.maximum(best - half, 0.0)
    lo = P - e * math.tan(math.radians(fill_deg)); hi = P + e * math.tan(math.radians(cut_deg))
    sub = h[r0:r1 + 1, c0:c1 + 1]
    newv = np.clip(sub, lo, hi)
    if reach is not None:   # v1.2: only reshape within `reach` m of the road edge (a foot approach never slices the mesa behind it)
        wgt = np.clip((half + reach - best) / 20.0, 0, 1)
        newv = sub + (newv - sub) * wgt
    h[r0:r1 + 1, c0:c1 + 1] = newv
    return best

road_masks = []
if ROADS:
    sys.path.insert(0, TOOLS)
    import rim_layer_v4 as R4
    MS = 8.0; k = int(MS / STEP)
    H8 = h[::k, ::k].astype(np.float64); x8 = -HALF
    G8 = ndimage.grey_opening(H8, size=(91, 91))          # ground without the mesa (720 m opening)
    G8 = ndimage.gaussian_filter(G8, 6)
    G8 = np.minimum(G8, H8)
    a_, b_ = np.array(RIM[0], float), np.array(RIM[-1], float)
    side = lambda q: np.sign(-((q[0] - a_[0]) * (b_[1] - a_[1]) - (q[1] - a_[1]) * (b_[0] - a_[0])))
    sA = side((0, 0))
    TP = np.array(rim["trail"]["pts"], float)
    def trail_keep(q, p):
        if math.hypot(q[0] - p["x"], q[1] - p["z"]) < p["r"] * 0.9: return 0.0
        d = float(R4.segdist(TP, np.array([q[0]]), np.array([q[1]]))[0])
        return 3.0 * max(0.0, 110.0 - d) ** 2
    for P in [q for q in R4.PLATS if q["id"] in ROAD_IDS]:
        pl = [q for q in rim["plateaus"] if q["id"] == P["id"]][0]
        top = float(pl["top"])
        dx, dz = -P["ramp"][0], -P["ramp"][1]           # the OTHER face: toward the Spire side
        rr = 0
        for rr in range(0, 700, 4):
            if R4.bil(H8, x8, x8, MS, P["x"] + dx * rr, P["z"] + dz * rr) < top - 4: break
        rr -= 20; start = (P["x"] + dx * rr, P["z"] + dz * rr)
        if os.environ.get("RF_START_" + P["id"]):
            sx, sz, sh = map(float, os.environ["RF_START_" + P["id"]].split(":")); start = (sx, sz)
        want = -sA if P["id"] != "P3" else sA
        kk = int(np.argmin(np.hypot(TP[:, 0] - P["x"], TP[:, 1] - P["z"])))
        far = TP[min(len(TP) - 1, kk + 40)] if kk < len(TP) - 41 else TP[max(0, kk - 40)]
        tdir = np.array(far) - [P["x"], P["z"]]
        hd = [math.atan2(dz, dx) + sg * math.radians(75) for sg in (1, -1)]
        head = min(hd, key=lambda a2: math.cos(a2) * tdir[0] + math.sin(a2) * tdir[1])
        if HEADS.get(P["id"]) is not None: head = hd[HEADS[P["id"]]]
        if os.environ.get("RF_START_" + P["id"]): head = math.radians(sh)
        pts, hs, cum = R4.trace(H8, G8, x8, x8, MS, start, head, top,
                                side_fn=lambda q, want=want, p=P: (0.0 if side(q) == want else 300.0) + trail_keep(q, p), max_len=2200)
        x0w, x1w = pts[:, 0].min() - 140, pts[:, 0].max() + 140; z0w, z1w = pts[:, 1].min() - 140, pts[:, 1].max() + 140
        r0, c0 = cell(x0w, z0w); r1, c1 = cell(x1w, z1w)
        X, Z = np.meshgrid(-HALF + np.arange(c0, c1) * STEP, -HALF + np.arange(r0, r1) * STEP)
        V = h[r0:r1, c0:c1].astype(np.float64)
        h[r0:r1, c0:c1] = R4.carve(V, X, Z, pts, hs, 16.0, reach=120.0, crown=0.0008, wob_seed=1500 + len(road_masks)).astype(np.float32)
        dd_ = pts[-1] - pts[-5]; dd_ = dd_ / np.linalg.norm(dd_)
        hh = h.astype(np.float64); R4._road_runout(hh, -HALF, -HALF, STEP, pts[-1], dd_, float(hs[-1])); h = hh.astype(np.float32)
        # foot fix (v1.1): a straight 32 m approach graded from the road's last samples into the ground 90 m out (<= 8 deg), so the foot
        # never ends against a lip (P2's runout ended 6.8 m under a rise)
        fd = pts[-1] - pts[-6]; fd = fd / np.linalg.norm(fd)
        lip = max(abs(float(h[cell(float(pts[-1][0] + fd[0] * s_), float(pts[-1][1] + fd[1] * s_))]) - float(hs[-1])) for s_ in (0.0, 10.0, 20.0))
        print("road", P["id"], "foot lip m", round(lip, 2), flush=True)
        if lip > 2.0:
            # v1.3: aim the approach DOWNHILL (within 150 deg of the road heading): P2's ran straight on into a cliff bay
            base_a = math.atan2(fd[1], fd[0]); best_ = None
            for da in np.radians(np.arange(-150, 151, 15)):
                v_ = np.array([math.cos(base_a + da), math.sin(base_a + da)])
                q_ = pts[-1] + v_ * 90.0; hq = H(float(q_[0]), float(q_[1]))
                c_ = abs(hq - float(hs[-1])) + 0.05 * abs(math.degrees(da))
                if best_ is None or c_ < best_[0]: best_ = (c_, v_)
            fd_road = fd; fd = best_[1]
            far_ = pts[-1] + fd * 90.0; hf_ = H(float(far_[0]), float(far_[1]))
            mid_ = pts[-1] + fd * 45.0
            hf_ = float(np.clip(hf_, hs[-1] - 90.0 * math.tan(math.radians(8)), hs[-1] + 90.0 * math.tan(math.radians(8))))
            h0_keep = h0
            h0 = h  # carve() clips the CURRENT h
            hm_ = float(hs[-1]) + (hf_ - float(hs[-1])) * 0.5
            # v1.3: a flat 36 m-radius turning pad at the bend so a tank can swing round (the P2 Scorpion circled a hairpin)
            if lip > 5.0 and abs(math.degrees(math.atan2(fd_road[0] * fd[1] - fd_road[1] * fd[0], fd_road @ fd))) > 60:   # big lip + hairpin only (P2)
                carve([tuple(pts[-1]), tuple(pts[-1] + 1e-3)], [float(hs[-1]), float(hs[-1])], 36.0,
                      (pts[-1][0] - 250, pts[-1][0] + 250, pts[-1][1] - 250, pts[-1][1] + 250), cut_deg=15.0, fill_deg=15.0, reach=60.0)
            carve([tuple(pts[-6]), tuple(pts[-1]), tuple(mid_), tuple(far_)], [float(hs[-6]), float(hs[-1]), hm_, hf_], 16.0,
                  (min(pts[-6][0], far_[0], mid_[0]) - 200, max(pts[-6][0], far_[0], mid_[0]) + 200, min(pts[-6][1], far_[1], mid_[1]) - 200, max(pts[-6][1], far_[1], mid_[1]) + 200),
                  cut_deg=(15.0 if lip < 5.0 else 25.0), fill_deg=(15.0 if lip < 5.0 else 25.0), reach=60.0)   # small lip: under every vehicle limit (scarab 18 deg)
            h0 = h0_keep
            pts = np.vstack([pts, mid_[None, :], far_[None, :]]); hs = np.concatenate([hs, [hm_, hf_]]); cum = np.concatenate([cum, [cum[-1] + 45.0, cum[-1] + 90.0]])
        seg = np.degrees(np.arctan(np.abs(np.diff(hs)) / np.maximum(np.diff(cum), 1e-6)))
        info["roads"].append({"id": "ridge_%s_se" % P["id"], "len_m": round(float(cum[-1])), "top": round(top, 2),
                              "foot": [round(float(pts[-1][0])), round(float(pts[-1][1]))], "foot_h": round(float(hs[-1]), 2),
                              "max_grade_deg": round(float(seg.max()), 2), "half_m": 16.0,
                              "road_path": [[round(float(x), 1), round(float(z), 1), round(float(v), 2)] for (x, z), v in zip(pts, hs)]})
        road_masks.append([tuple(p) for p in pts[::4]] + [tuple(pts[-1])])
        print("road", P["id"], round(float(cum[-1])), "foot", pts[-1].round(), round(float(hs[-1]), 1), "maxgrade", round(float(seg.max()), 2), flush=True)

if RUNWAY:
    # v1.4 (Costa 10 Dec 12:17Z: lengthen the strip): default = a 1,100 m strip on naturally flat open ground SW of Anvil, graded to the
    # ground's own 0.7 deg fall (best-fit line), not held level. RF_RUNWAY_SITE=anvil = the v1.3 level strip by Anvil (RF_RUNWAY_M long);
    # RF_RUNWAY_SITE=both = both strips.
    site = os.environ.get("RF_RUNWAY_SITE", "sw")
    specs = []
    if site in ("sw", "both"):
        specs.append(("sw", -1030.0, 1580.0, 38.0, float(os.environ.get("RF_RUNWAY_SW_M", "1100")), True))
    if site in ("anvil", "both"):
        specs.append(("anvil", 250.0, -750.0, 202.5, float(os.environ.get("RF_RUNWAY_M", "900")), False))
    info["runways"] = []
    for rid, cx, cz, hdg, Lrw, graded in specs:
        hw = 30.0
        dx, dz = math.sin(math.radians(hdg)), -math.cos(math.radians(hdg))   # heading: 0 = north (-z), clockwise
        A = (cx - dx * Lrw / 2, cz - dz * Lrw / 2); Bp = (cx + dx * Lrw / 2, cz + dz * Lrw / 2)
        ss = np.linspace(0, Lrw, 111)
        prof = np.array([np.mean([H(A[0] + dx * t - dz * o, A[1] + dz * t + dx * o) for o in (-30, -15, 0, 15, 30)]) for t in ss])
        if graded:
            k, c0 = np.polyfit(ss, prof, 1); ya, yb = float(c0), float(c0 + k * Lrw)
        else:
            ya = yb = float(prof.mean())
        pts = [A, Bp]; win = (min(A[0], Bp[0]) - 700, max(A[0], Bp[0]) + 700, min(A[1], Bp[1]) - 700, max(A[1], Bp[1]) + 700)
        carve(pts, [ya, yb], hw, win, cut_deg=8.0, fill_deg=8.0)
        rw = {"id": rid, "a": [round(A[0], 1), round(A[1], 1)], "b": [round(Bp[0], 1), round(Bp[1], 1)], "y_a": round(ya, 2), "y_b": round(yb, 2),
              "y": round((ya + yb) / 2, 2), "len_m": Lrw, "width_m": 2 * hw, "heading_deg": hdg, "side_slope_deg": 8.0,
              "grade_deg": round(math.degrees(math.atan2(yb - ya, Lrw)), 2), "max_earthwork_m": round(float(np.abs(prof - np.linspace(ya, yb, len(prof))).max()), 2)}
        info["runways"].append(rw)
        road_masks.append(pts)
    info["runway"] = info["runways"][0]

if SMOOTH:
    gy, gx = np.gradient(h0, STEP); slope = np.degrees(np.arctan(np.hypot(gx, gy)))
    w = np.clip((7.0 - slope) / 3.0, 0, 1)             # gentle ground only (full under 4 deg, none over 7 deg)
    w = ndimage.minimum_filter(w, size=9)               # stay 8 m clear of any steeper cell (cliff feet, road cuts)
    keep = np.zeros_like(w, dtype=bool)
    def disc(x, z, r):
        r0, c0 = cell(x - r, z - r); r1, c1 = cell(x + r, z + r)
        r0, c0 = max(r0, 0), max(c0, 0); r1, c1 = min(r1, N - 1), min(c1, N - 1)
        zs = -HALF + np.arange(r0, r1 + 1) * STEP; xs = -HALF + np.arange(c0, c1 + 1) * STEP
        X, Z = np.meshgrid(xs, zs); keep[r0:r1 + 1, c0:c1 + 1] |= np.hypot(X - x, Z - z) < r
    for k, p in pois.items():
        if p.get("y") is not None or p.get("pad_m"):
            disc(p["x"], p["z"], p.get("pad_m", 0) / 2 + 60)
    for b in rim.get("bridges", []):
        for e in b.get("ends", []): disc(e[0], e[1], 90)
    cp = rim.get("crash_pad_v67s4");  cp and disc(cp["x"], cp["z"], cp["r_m"] + cp["blend_m"] + 30)
    for p in rim["plateaus"]:
        for q in (p.get("ramp_path") or [])[::5]: disc(q[0], q[1], 50)
    for bt in rim.get("buttes", []):
        for q in bt["road_path"][::5]: disc(q[0], q[1], 50)
    for q in rim["trail"]["pts"]: disc(q[0], q[1], 50)
    for pts in road_masks:
        for (ax, az), (bx, bz) in zip(pts[:-1], pts[1:]):
            n = int(math.hypot(bx - ax, bz - az) / 20) + 1
            for s in np.linspace(0, 1, n + 1): disc(ax + (bx - ax) * s, az + (bz - az) * s, 60)
    keep = ndimage.binary_dilation(keep, iterations=10)   # +20 m
    w[keep] = 0.0
    w = ndimage.gaussian_filter(w, 4.0)                  # soft mask edge
    hs = ndimage.gaussian_filter(h, 8.0)                 # sigma 16 m: creases of the 32 m facets go
    dh = np.clip((hs - h) * w, -1.5, 1.5)               # cap: props and cover stay bedded
    info["smooth"] = {"sigma_m": 16.0, "slope_full_deg": 4, "slope_none_deg": 7, "cells_touched": int((w > 0.01).sum()),
                      "max_abs_change_m": round(float(np.abs(dh).max()), 3), "p99_abs_change_m": round(float(np.percentile(np.abs(dh[w > 0.01]), 99)), 3)}
    h = h + dh

code = np.clip(np.round((h + 50.0) / 0.005), 0, 65535).astype("<u2")
os.makedirs(out, exist_ok=True)
code.tofile(os.path.join(out, "height_2m.r16"))
# far ring: 16 m, 751 x 751 + header? mirror the input's far file layout by re-sampling (written by caller if needed)
info["max_abs_change_m"] = round(float(np.abs(h - h0).max()), 2)
json.dump(info, open(os.path.join(out, "ridgefix_v68_info.json"), "w"), indent=1)
print(json.dumps(info, indent=1)[:3000])
