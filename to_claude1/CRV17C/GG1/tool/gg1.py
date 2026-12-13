"""CRV17C GG1: height-patch gauge harness (Claude2 cloud, 13 Dec 2026). Fiction: a video game.

The ground patches (terrace walls, ravine trenches; DD1 / ringshape draft 3) are groundstamp_v66 patches: a grid of height changes
(cols x rows at dx [dz] spacing, centred on origin, turned by yaw), added to the ground inside the footprint (sim/v66/desert/terrain.gd stamp()).
Input: a patches JSON {"patches": [{"id", "kind": "terrace"|"ravine"|..., "pocket"?: "A".."E", "origin": [x, z], "yaw", "dx", "dz"?, "cols",
"rows", "dh": [cols*rows floats, row-major]}], "crossings"?: [{"x", "z", "r_m", "kind": "crossing"|"barrier"}],
"stairs"?: [{"x", "z", "kind": "foot"|"tank"}]} (stairs = stair props laid on a terrace step, e.g. outcrop_stair).

This script runs the data checks (python, no game):
  3 POI      no patched node (|dh| > 1 cm) inside any POI pad or its outer band (pad_m + band, band 200 m = gen_height's pad blend)
  4 TERRACE  per terrace: step 2.5-3.0 m, run <= 120 m (+5 % tolerance), crossings (gaps in the step, or declared stairs) every <= 60 m
             incl. the run's ends, >= 1 tank-width crossing (wraith slope 22 deg over >= 10 m), <= 2 terraces per pocket, pockets B/C/E only
  5 RAVINE   per ravine: depth 2-3 m (rim to floor), floor 4-8 m wide, walk-in ramps at both ends (soldier slope), a climb-out every <= 40 m,
             one per pocket, pockets B/C/E only; never cuts a vehicle lane (R1 tube +-30 m) except inside a declared crossing/barrier,
             never cuts a heavy gate (design width / 2 + 10 m) or any pocket A lane (no exception)
  0 FORM     every patch: edge ring dh = 0 (the drawn patch meets the cut-away base ground: no LOD seam), dx/dz = 2 m on the node grid
             and yaw a multiple of 90 deg (or the GODOT check 2 must pass on fine samples), at most 32 patches drawn at once
and writes the stamped height grid (height_2m.r16 with every patch laid at the 2 m nodes = node_h_stamped, what the collision tiles and the
nav bake read) for check 7 (AA1 nav_check.sh with HEIGHT=<that file>). Checks 1, 2 (and 6) are the Godot gauges gg1_ground.gd / gg1_hull.gd.

  python3 -I gg1.py --tree <tree> --height <base height_2m.r16> --patches P.json --routes R1/routes.json --out <dir> [--write-r16]
Exit 0 = every check PASS. Output: <out>/gg1_data.json + GG1 lines.
"""
import argparse
import hashlib
import json
import math
import os
import sys

import numpy as np
from scipy import ndimage

SOLDIER_DEG, WRAITH_DEG = 38.0, 22.0   # bake_nav NAV_CLASSES (soldier, wraith)
STEP_MIN, STEP_MAX = 2.5, 3.0
RUN_MAX = 120.0 * 1.05                 # "~120 m"
CROSS_EVERY = 60.0                     # a stair or foot ramp every 40-60 m
TANK_W = 10.0                          # a tank crossing: wraith slope over >= 10 m (wraith radius 4.5 m x 2 + 1)
RAV_DEPTH = (2.0, 3.0)
RAV_FLOOR = (4.0, 8.0)
RAV_CLIMB = 40.0
LANE_HALF = 30.0                       # Y1 vehicle tube +-30 m (R1 lanes drawn 60 m wide)
POI_BAND = 200.0                       # tools/desert/gen_height.py: POI pads flattened, blended over 200 m
TOL = 0.1


def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()


def first(tree, rels):
    for r in rels:
        p = os.path.join(tree, r)
        if os.path.exists(p):
            return p
    raise SystemExit("none of " + str(rels))


def patch_geom(p):
    cols, rows = int(p["cols"]), int(p["rows"])
    dx = float(p["dx"]); dz = float(p.get("dz", dx)) if float(p.get("dz", -1)) > 0 else dx
    yaw = float(p.get("yaw", 0.0))
    return {"ox": float(p["origin"][0]), "oz": float(p["origin"][1]), "cos": math.cos(yaw), "sin": math.sin(yaw), "dx": dx, "dz": dz,
            "cols": cols, "rows": rows, "hx": 0.5 * (cols - 1) * dx, "hz": 0.5 * (rows - 1) * dz,
            "dh": np.asarray(p["dh"], dtype=np.float64).reshape(rows, cols)}


def stamp_delta(s, x, z):
    """terrain.gd stamp_delta for one patch, vectorised (x, z arrays): bilinear in the patch's own axes, 0 outside."""
    rx = x - s["ox"]; rz = z - s["oz"]
    lx = rx * s["cos"] - rz * s["sin"]
    lz = rx * s["sin"] + rz * s["cos"]
    gx = (lx + s["hx"]) / s["dx"]; gz = (lz + s["hz"]) / s["dz"]
    inside = (gx >= 0) & (gz >= 0) & (gx <= s["cols"] - 1) & (gz <= s["rows"] - 1)
    c = np.clip(np.floor(gx).astype(np.int64), 0, s["cols"] - 2)
    r = np.clip(np.floor(gz).astype(np.int64), 0, s["rows"] - 2)
    u = gx - c; v = gz - r
    a = s["dh"]
    h0 = a[r, c] + (a[r, c + 1] - a[r, c]) * u
    h1 = a[r + 1, c] + (a[r + 1, c + 1] - a[r + 1, c]) * u
    return np.where(inside, h0 + (h1 - h0) * v, 0.0)


def rect(s):
    ex = abs(s["cos"]) * s["hx"] + abs(s["sin"]) * s["hz"]
    ez = abs(s["sin"]) * s["hx"] + abs(s["cos"]) * s["hz"]
    return s["ox"] - ex, s["oz"] - ez, s["ox"] + ex, s["oz"] + ez


class Ground:
    def __init__(self, tree, height):
        mp = first(tree, ["data/v68/ridgefix/desert_map.json", "data/v67/desertrim/desert_map.json", "data/v66/desert/desert_map.json"])
        self.m = json.load(open(mp))
        self.n = self.m["ground"]["n"]; self.step = self.m["ground"]["step_m"]; self.half = self.m["ground"]["half_m"]
        self.code_m = self.m["code_m"]; self.offset = self.m["offset_m"]
        self.codes = np.fromfile(height, dtype="<u2").reshape(self.n, self.n)
        self.h = self.codes.astype(np.float64) * self.code_m + self.offset

    def window(self, x0, z0, x1, z1, pad=40.0):
        c0 = max(0, int(math.floor((x0 - pad + self.half) / self.step))); c1 = min(self.n - 1, int(math.ceil((x1 + pad + self.half) / self.step)))
        r0 = max(0, int(math.floor((z0 - pad + self.half) / self.step))); r1 = min(self.n - 1, int(math.ceil((z1 + pad + self.half) / self.step)))
        xs = -self.half + np.arange(c0, c1 + 1) * self.step
        zs = -self.half + np.arange(r0, r1 + 1) * self.step
        X, Z = np.meshgrid(xs, zs)
        return (r0, r1, c0, c1), X, Z


def cell_slope(h, step):
    h00 = h[:-1, :-1]; h10 = h[:-1, 1:]; h01 = h[1:, :-1]; h11 = h[1:, 1:]
    g1 = np.hypot((h10 - h00) / step, (h01 - h00) / step)
    g2 = np.hypot((h11 - h01) / step, (h11 - h10) / step)
    return np.degrees(np.arctan(np.maximum(g1, g2)))


def seg_dist(px, pz, poly):
    """distance from points (arrays) to a polyline [[x, z, ...], ...]"""
    best = np.full(np.shape(px), np.inf)
    P = np.asarray([[q[0], q[1]] for q in poly], dtype=np.float64)
    for (ax, az), (bx, bz) in zip(P[:-1], P[1:]):
        dx, dz = bx - ax, bz - az
        L2 = dx * dx + dz * dz
        t = np.clip(((px - ax) * dx + (pz - az) * dz) / L2, 0, 1) if L2 > 0 else 0.0
        best = np.minimum(best, np.hypot(px - ax - t * dx, pz - az - t * dz))
    return best


POCKET_COMPASS = {"A": 0.0, "B": 40.0, "C": 135.0, "D": 180.0, "E": 270.0}   # routes.json conventions: A N, B NE neck ~40, C SE, D S, E W


def pocket_of(p, routes, x, z):
    if p.get("pocket"):
        return p["pocket"]
    best, pk = 1e18, "?"
    for r in routes:
        d = float(seg_dist(np.array([x]), np.array([z]), r["polyline_xzy"])[0])
        if d < best:
            best, pk = d, r["pocket"]
    return pk


def principal(xs, zs):
    cx, cz = xs.mean(), zs.mean()
    C = np.cov(np.vstack([xs - cx, zs - cz])) if xs.size > 2 else np.eye(2)
    w, V = np.linalg.eigh(C)
    ax = V[:, np.argmax(w)]
    return cx, cz, ax, np.array([-ax[1], ax[0]])


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--tree", required=True); ap.add_argument("--height", required=True)
    ap.add_argument("--patches", required=True); ap.add_argument("--routes", required=True)
    ap.add_argument("--out", required=True); ap.add_argument("--write-r16", action="store_true")
    ap.add_argument("--band", type=float, default=POI_BAND)
    a = ap.parse_args()
    os.makedirs(a.out, exist_ok=True)
    G = Ground(os.path.abspath(a.tree), a.height)
    doc = json.load(open(a.patches))
    rj = json.load(open(a.routes))
    routes = rj["routes"]
    patches = doc.get("patches", [])
    crossings = list(doc.get("crossings", [])) + list(rj.get("crossings", [])) + list(rj.get("barriers", []))
    stairs = list(doc.get("stairs", []))
    gates = rj.get("heavy_gates", []) + [r["pinch"] | {"route": r["id"]} for r in routes if r.get("pinch", {}).get("heavy")]
    res = {"inputs": {"height": sha(a.height)[:12], "patches": sha(a.patches)[:12], "routes": sha(a.routes)[:12], "n_patches": len(patches)},
           "checks": {}, "patches": []}
    lines = []
    fails = {k: [] for k in ("0 FORM", "3 POI", "4 TERRACE", "5 RAVINE")}
    stamped = G.h.copy() if a.write_r16 else None
    per_pocket = {}
    for p in patches:
        s = patch_geom(p)
        pid = p["id"]; kind = p.get("kind", "?")
        x0, z0, x1, z1 = rect(s)
        (r0, r1, c0, c1), X, Z = G.window(x0, z0, x1, z1)
        base = G.h[r0:r1 + 1, c0:c1 + 1]
        dh = stamp_delta(s, X, Z)                 # at the 2 m nodes = node_h_stamped - node_h
        hp = base + dh
        touched = np.abs(dh) > 0.01
        info = {"id": pid, "kind": kind, "rect": [round(x0, 1), round(z0, 1), round(x1, 1), round(z1, 1)], "touched_nodes": int(touched.sum())}
        if stamped is not None:
            stamped[r0:r1 + 1, c0:c1 + 1] = hp
        # ---- 0 FORM: edge ring zero (seam), grid alignment
        e = s["dh"]
        ring = np.concatenate([e[0, :], e[-1, :], e[:, 0], e[:, -1]])
        info["edge_ring_max_m"] = round(float(np.abs(ring).max()), 4)
        aligned = abs(s["dx"] - G.step) < 1e-6 and abs(s["dz"] - G.step) < 1e-6 and abs((math.degrees(float(p.get("yaw", 0.0))) + 1e-9) % 90.0) < 1e-6 \
            and all(abs(((v - s["hx" if i == 0 else "hz"] + G.half) / G.step) - round((v - s["hx" if i == 0 else "hz"] + G.half) / G.step)) < 1e-6
                    for i, v in enumerate((s["ox"], s["oz"])))
        info["on_node_grid"] = bool(aligned)
        if info["edge_ring_max_m"] > 0.01:
            fails["0 FORM"].append(f"{pid}: edge ring dh {info['edge_ring_max_m']} m (drawn patch edge != cut-away ground: a seam at every LOD)")
        # ---- 3 POI
        for name, q in G.m.get("pois", {}).items():
            pad = float(q.get("pad_m") or 0)
            if pad <= 0:
                continue
            d = np.hypot(X - q["x"], Z - q["z"])[touched]
            if d.size and d.min() < pad + a.band:
                fails["3 POI"].append(f"{pid}: {d.min():.0f} m from {name} (pad {pad:.0f} + band {a.band:.0f})")
        info["poi_nearest_m"] = None
        # ---- pocket
        cx, cz = float(X[touched].mean()) if touched.any() else s["ox"], float(Z[touched].mean()) if touched.any() else s["oz"]
        pk = pocket_of(p, routes, cx, cz)
        info["pocket"] = pk
        per_pocket.setdefault((pk, kind), []).append(pid)
        sl_b = cell_slope(base, G.step); sl_p = cell_slope(hp, G.step)
        new_sold = (sl_p > SOLDIER_DEG) & ~(sl_b > SOLDIER_DEG)     # cells the patch closes to foot
        cxs = X[:-1, :-1] + G.step / 2; czs = Z[:-1, :-1] + G.step / 2
        if kind == "terrace":
            if pk not in ("B", "C", "E"):
                fails["4 TERRACE"].append(f"{pid}: in pocket {pk} (terrace height patches: B, C, E only; A = prop shelf, D = natural step)")
            lab, nl = ndimage.label(ndimage.binary_dilation(new_sold, iterations=4))   # one step line = edge cells merged across gaps <= 16 m
            runs = []
            for k in range(1, nl + 1):
                mk = (lab == k) & new_sold
                if mk.sum() < 3:
                    continue
                xs, zs = cxs[mk], czs[mk]
                ccx, ccz, ax, nrm = principal(xs, zs)
                t = (xs - ccx) * ax[0] + (zs - ccz) * ax[1]
                L = float(t.max() - t.min()) + G.step
                # step height: patched ground 8 m either side of the line, along its normal, at every edge cell
                # the wall the patch builds = its own height change (dh) 4 m either side of the line (today's slope is not the terrace);
                # the step of the run = the 75th percentile over its edge cells (the tapered ends of a run are lower by design)
                hs = []
                for xx, zz in zip(xs, zs):
                    hs.append(abs(dh_at(s, xx + nrm[0] * 4, zz + nrm[1] * 4) - dh_at(s, xx - nrm[0] * 4, zz - nrm[1] * 4)))
                step_m = float(np.percentile(hs, 75))
                # crossings: stations along the line (2 m bins) with no closed edge cell = a ramp gap; the run's two ends count when the
                # ground goes on past them at foot slope (the step fades out); declared stairs within 6 m of the line count too
                tb = np.arange(t.min() - 8, t.max() + 8 + 1e-6, G.step)
                band_ok_foot, band_ok_tank = [], []
                for tt in tb:
                    px, pz = ccx + ax[0] * tt, ccz + ax[1] * tt
                    prof = [hp_at(G, X, Z, hp, px + nrm[0] * o, pz + nrm[1] * o) for o in np.arange(-14, 14.01, 1.0)]
                    gmax = max(abs(prof[i + 1] - prof[i]) for i in range(len(prof) - 1))
                    band_ok_foot.append(math.degrees(math.atan(gmax)) <= SOLDIER_DEG)
                    band_ok_tank.append(math.degrees(math.atan(gmax)) <= WRAITH_DEG)
                band_ok_foot = np.array(band_ok_foot); band_ok_tank = np.array(band_ok_tank)
                for st in stairs:
                    ts = (st["x"] - ccx) * ax[0] + (st["z"] - ccz) * ax[1]; off = abs((st["x"] - ccx) * nrm[0] + (st["z"] - ccz) * nrm[1])
                    if off < 6:
                        i = int(round((ts - tb[0]) / G.step))
                        if 0 <= i < len(tb):
                            band_ok_foot[max(0, i - 1):i + 2] = True
                            if st.get("kind") == "tank":
                                band_ok_tank[max(0, i - 3):i + 4] = True
                xing = [float(tb[i]) for i in range(len(tb)) if band_ok_foot[i]]
                # largest stretch of the line with no foot crossing
                gaps, prev = [], None
                for tt in [tb[0] - G.step] + xing + [tb[-1] + G.step]:
                    if prev is not None:
                        gaps.append(tt - prev)
                    prev = tt
                max_gap = max(gaps) if gaps else L
                tank_runs = max_run(band_ok_tank) * G.step
                ends_open = bool(band_ok_foot[0] and band_ok_foot[-1])
                r = {"length_m": round(L, 1), "step_m": round(step_m, 2), "foot_gap_max_m": round(float(max_gap), 1),
                     "tank_crossing_widest_m": round(float(tank_runs), 1), "ends_open_foot": ends_open, "centre": [round(ccx, 1), round(ccz, 1)]}
                runs.append(r)
                why = []
                if not (STEP_MIN - TOL <= step_m <= STEP_MAX + TOL):
                    why.append(f"step {step_m:.2f} m (want {STEP_MIN}-{STEP_MAX})")
                if L > RUN_MAX:
                    why.append(f"run {L:.0f} m (want <= ~120)")
                if max_gap > CROSS_EVERY + 1e-6:
                    why.append(f"{max_gap:.0f} m with no stair / foot ramp (want <= {CROSS_EVERY:.0f})")
                if tank_runs < TANK_W:
                    why.append(f"no tank ramp (widest wraith-slope crossing {tank_runs:.0f} m, want >= {TANK_W:.0f})")
                if why:
                    fails["4 TERRACE"].append(f"{pid} run at ({ccx:.0f},{ccz:.0f}): " + "; ".join(why))
            info["terrace_runs"] = runs
            if not runs:
                fails["4 TERRACE"].append(f"{pid}: no step found (no cell closed to foot by the patch)")
        if kind == "ravine":
            if pk not in ("B", "C", "E"):
                fails["5 RAVINE"].append(f"{pid}: in pocket {pk} (ravine patches: B, C, E only)")
            deep = dh < -0.5
            if not deep.any():
                fails["5 RAVINE"].append(f"{pid}: no trench (no node dug >= 0.5 m)")
            else:
                xs, zs = X[deep], Z[deep]
                ccx, ccz, ax, nrm = principal(xs, zs)
                t = (xs - ccx) * ax[0] + (zs - ccz) * ax[1]
                tb = np.arange(t.min(), t.max() + 1e-6, G.step)
                depth, floor_w, climb = [], [], []
                for tt in tb:
                    px, pz = ccx + ax[0] * tt, ccz + ax[1] * tt
                    offs = np.arange(-30, 30.01, 0.5)
                    prof = np.array([hp_at(G, X, Z, hp, px + nrm[0] * o, pz + nrm[1] * o) for o in offs])
                    dprof = np.array([dh_at(s, px + nrm[0] * o, pz + nrm[1] * o) for o in offs])
                    if dprof.min() > -0.5:
                        continue
                    fl = dprof.min()                       # dug depth = the patch's own height change (today's ground is the rim)
                    depth.append(-fl)
                    floor_w.append(float((dprof <= fl + 0.3).sum()) * 0.5)
                    g = np.abs(np.diff(prof)) / 0.5
                    side_ok = []
                    for half_ in (slice(0, len(g) // 2), slice(len(g) // 2, len(g))):
                        side_ok.append(math.degrees(math.atan(float(g[half_].max()))) <= SOLDIER_DEG)
                    climb.append(bool(any(side_ok)))
                depth = np.array(depth); floor_w = np.array(floor_w)
                mid = slice(len(depth) // 5, max(len(depth) // 5 + 1, len(depth) - len(depth) // 5))   # the trench body (ends are its ramps)
                dmid = depth[mid] if depth.size else depth
                fmid = floor_w[mid] if floor_w.size else floor_w
                # walk-in ramps: the floor profile along the line, from each end into the body, at foot slope
                along = [hp_at(G, X, Z, hp, ccx + ax[0] * tt, ccz + ax[1] * tt) for tt in np.arange(t.min() - 10, t.max() + 10.01, 1.0)]
                ga = np.degrees(np.arctan(np.abs(np.diff(along))))
                k = len(ga) // 4
                ramp_a = bool(ga[:k + 1].max() <= SOLDIER_DEG); ramp_b = bool(ga[-k - 1:].max() <= SOLDIER_DEG)
                cl = [float(tb[i]) for i in range(len(climb)) if climb[i]]
                gaps, prev = [], None
                for tt in [t.min()] + cl + [t.max()]:
                    if prev is not None:
                        gaps.append(tt - prev)
                    prev = tt
                cmax = max(gaps) if gaps else 0.0
                rv = {"length_m": round(float(t.max() - t.min()), 1), "depth_m": [round(float(dmid.min()), 2), round(float(dmid.max()), 2)] if dmid.size else None,
                      "floor_m": [round(float(fmid.min()), 1), round(float(fmid.max()), 1)] if fmid.size else None,
                      "ramp_ends_foot": [ramp_a, ramp_b], "climbout_gap_max_m": round(cmax, 1)}
                why = []
                if dmid.size and not (RAV_DEPTH[0] - TOL <= dmid.min() and dmid.max() <= RAV_DEPTH[1] + TOL):
                    why.append(f"depth {dmid.min():.2f}-{dmid.max():.2f} m (want {RAV_DEPTH[0]}-{RAV_DEPTH[1]})")
                if fmid.size and not (RAV_FLOOR[0] - 0.5 <= fmid.min() and fmid.max() <= RAV_FLOOR[1] + 0.5):
                    why.append(f"floor {fmid.min():.1f}-{fmid.max():.1f} m (want {RAV_FLOOR[0]:.0f}-{RAV_FLOOR[1]:.0f})")
                if not (ramp_a and ramp_b):
                    why.append(f"walk-in ramps at the ends: {ramp_a}/{ramp_b} (want both)")
                if cmax > RAV_CLIMB + 1e-6:
                    why.append(f"{cmax:.0f} m with no climb-out (want <= {RAV_CLIMB:.0f})")
                # lanes, gates, pocket A
                cut = dh < -0.5
                for r in routes:
                    if r["mode"] != "vehicle" and r["pocket"] != "A":
                        continue
                    halfw = LANE_HALF if r["mode"] == "vehicle" else 20.0
                    dd = seg_dist(X[cut], Z[cut], r["polyline_xzy"])
                    hit = dd < halfw
                    if not hit.any():
                        continue
                    hx_, hz_ = X[cut][hit], Z[cut][hit]
                    ok_x = np.zeros(hx_.shape, bool)
                    if r["pocket"] != "A":
                        for cr in crossings:
                            ok_x |= np.hypot(hx_ - cr["x"], hz_ - cr["z"]) <= float(cr.get("r_m", 20.0))
                    if not ok_x.all():
                        why.append(f"cuts {'pocket A lane' if r['pocket'] == 'A' else 'vehicle lane'} {r['id']} at ({hx_[~ok_x].mean():.0f},{hz_[~ok_x].mean():.0f})"
                                   + ("" if r["pocket"] == "A" else " outside any mapped crossing/barrier"))
                for gte in gates:
                    gw = float(np.mean(gte.get("design_width_m", [80, 80]))) / 2 + 10.0
                    if np.hypot(X[cut] - gte["x"], Z[cut] - gte["z"]).min(initial=1e9) < gw:
                        why.append(f"cuts heavy gate {gte.get('name')}")
                rv["fails"] = why
                info["ravine"] = rv
                if why:
                    fails["5 RAVINE"].append(f"{pid}: " + "; ".join(why))
        res["patches"].append(info)
    for (pk, kind), ids in per_pocket.items():
        if kind == "terrace":
            n_runs = sum(len(i.get("terrace_runs", [])) for i in res["patches"] if i["id"] in ids)
            if n_runs > 2:
                fails["4 TERRACE"].append(f"pocket {pk}: {n_runs} terraces (want <= 2)")
        if kind == "ravine" and len(ids) > 1:
            fails["5 RAVINE"].append(f"pocket {pk}: {len(ids)} ravines (want 1)")
    if len(patches) > 32:
        fails["0 FORM"].append(f"{len(patches)} patches: terrain_view draws at most 32 at once (crash craters share them)")
    kinds = {i["kind"] for i in res["patches"]}
    for k, v in fails.items():
        applies = k in ("0 FORM", "3 POI") or ("terrace" in kinds and k == "4 TERRACE") or ("ravine" in kinds and k == "5 RAVINE")
        st = "FAIL" if v else ("PASS" if applies else "N/A")
        res["checks"][k] = {"verdict": st, "fails": v}
        lines.append(f"GG1 {k:10s} {st}" + ("" if not v else ": " + " | ".join(v)))
    for i in res["patches"]:
        lines.append("GG1   patch %s %s pocket %s nodes %d edge %.3f grid %s %s" % (i["id"], i["kind"], i["pocket"], i["touched_nodes"], i["edge_ring_max_m"],
                     i["on_node_grid"], json.dumps(i.get("terrace_runs") or i.get("ravine") or "")))
    if stamped is not None:
        codes = np.clip(np.round((stamped - G.offset) / G.code_m), 0, 65535).astype("<u2")
        same = bool(np.array_equal(codes, G.codes))
        rp = os.path.join(a.out, "height_2m_stamped.r16")
        codes.tofile(rp)
        res["stamped_r16"] = {"path": rp, "sha": sha(rp)[:12], "identical_to_base": same, "nodes_changed": int((codes != G.codes).sum())}
        lines.append(f"GG1   stamped height {rp} sha {res['stamped_r16']['sha']} nodes changed {res['stamped_r16']['nodes_changed']}")
    ok = all(v["verdict"] != "FAIL" for v in res["checks"].values())
    res["verdict"] = "PASS" if ok else "FAIL"
    lines.append(f"GG1 DATA RESULT {res['verdict']}")
    json.dump(res, open(os.path.join(a.out, "gg1_data.json"), "w"), indent=1)
    print("\n".join(lines))
    sys.exit(0 if ok else 1)


def max_run(b):
    best = cur = 0
    for v in b:
        cur = cur + 1 if v else 0
        best = max(best, cur)
    return best


def hp_at(G, X, Z, hp, x, z):
    """the stamped ground at (x, z), the sampler's triangles over the window's 2 m nodes"""
    gx = (x - X[0, 0]) / G.step; gz = (z - Z[0, 0]) / G.step
    c = int(min(max(math.floor(gx), 0), hp.shape[1] - 2)); r = int(min(max(math.floor(gz), 0), hp.shape[0] - 2))
    u = gx - c; v = gz - r
    h00, h10, h01, h11 = hp[r, c], hp[r, c + 1], hp[r + 1, c], hp[r + 1, c + 1]
    if u + v <= 1:
        return h00 + u * (h10 - h00) + v * (h01 - h00)
    return h11 + (1 - u) * (h01 - h11) + (1 - v) * (h10 - h11)


def dh_at(s, x, z):
    return float(stamp_delta(s, np.array([x]), np.array([z]))[0])


if __name__ == "__main__":
    main()
