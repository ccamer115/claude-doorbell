"""CRV17C GG1: synthetic height patches for the harness's sample run and its reds (Claude2 cloud). Fiction: a video game.
  python3 -I mk_synth.py --routes R1/routes.json --map desert_map.json --out <dir>
Writes synth_pass.json (one terrace + one ravine, designed to pass every check) and one red file per check:
  red_c3_poi.json      the terrace moved into the Salt Pan pad band
  red_c4_terrace.json  a 4 m step, 150 m run, no ramps
  red_c5_ravine.json   a 4 m deep, 3 m floor ravine with no climb-outs, laid across an R1 vehicle lane
  red_c0_seam.json     the terrace with its plateau running to the patch edge (edge ring dh != 0)
  red_g2_offgrid.json  the terrace turned 30 deg on a 1 m patch grid (collision 2 m nodes vs drawn 1 m mesh)
Sites are picked on the ring (r 700-1500 m) in pockets E (terrace) and C (ravine), >= 90 m from every R1 route line and outside every POI band.
"""
import argparse
import json
import math

import numpy as np

STEP = 2.0
HALF = 6000.0


def seg_dist(px, pz, poly):
    best = math.inf
    for a, b in zip(poly[:-1], poly[1:]):
        ax, az, bx, bz = a[0], a[1], b[0], b[1]
        dx, dz = bx - ax, bz - az
        L2 = dx * dx + dz * dz
        t = max(0.0, min(1.0, ((px - ax) * dx + (pz - az) * dz) / L2)) if L2 else 0.0
        best = min(best, math.hypot(px - ax - t * dx, pz - az - t * dz))
    return best


def snap(v, cols):
    # origin so the corner node (origin - hx) lands on the 2 m node grid
    hx = 0.5 * (cols - 1) * STEP
    return round((v - hx + HALF) / STEP) * STEP - HALF + hx


def terrace(cols=101, rows=71, step=2.75, run=90.0, ramps=(-25.0, 25.0), tank=(0.0,), plateau_to_edge=False):
    """local x along the step, local z across; the plateau (+step) on the +z side of lz = -10, the step edge one 2 m cell wide.
    Ends of the run taper to 0 over 30 m along x; the plateau feathers to 0 over 30 m at its far side; foot ramps 4 m wide x 12 m, the tank
    ramp 12 m wide x 16 m, all on the low side."""
    hx = 0.5 * (cols - 1) * STEP; hz = 0.5 * (rows - 1) * STEP
    dh = np.zeros((rows, cols))
    for r in range(rows):
        lz = r * STEP - hz
        for c in range(cols):
            lx = c * STEP - hx
            ax_ = abs(lx)
            fx = 1.0 if ax_ <= run / 2 else max(0.0, 1.0 - (ax_ - run / 2) / 30.0)
            if plateau_to_edge:
                fz = 1.0
            else:
                fz = 1.0 if lz <= hz - 40 else max(0.0, 1.0 - (lz - (hz - 40)) / 30.0)
            up = 0.0
            if lz >= -10.0:
                up = 1.0
            for rc in ramps:
                if abs(lx - rc) <= 2.0 and -22.0 <= lz < -10.0:
                    up = max(up, (lz + 22.0) / 12.0)
            for tc in tank:
                if abs(lx - tc) <= 6.0 and -26.0 <= lz < -10.0:
                    up = max(up, (lz + 26.0) / 16.0)
            dh[r, c] = step * up * fx * fz
    if not plateau_to_edge:
        dh[0, :] = 0; dh[-1, :] = 0; dh[:, 0] = 0; dh[:, -1] = 0
    return dh, cols, rows


def ravine(cols=91, rows=21, depth=2.5, floor=6.0, length=120.0, climbs=(-30.0, 0.0, 30.0), ramp_len=15.0):
    """local x along the trench. Floor half-width floor/2, walls 1 m wide (steep) up to the rim; ends ramp up over ramp_len; climb-outs
    (one side, 6 m wide, wall spread over 6 m) at the given x."""
    hx = 0.5 * (cols - 1) * STEP; hz = 0.5 * (rows - 1) * STEP
    dh = np.zeros((rows, cols))
    for r in range(rows):
        lz = r * STEP - hz
        for c in range(cols):
            lx = c * STEP - hx
            ax_ = abs(lx)
            if ax_ > length / 2:
                continue
            fx = 1.0 if ax_ <= length / 2 - ramp_len else (length / 2 - ax_) / ramp_len
            wall = 1.0                       # steeper than foot slope on the 2 m node grid (a 2 m wall reads 32 deg there: walkable)
            if lz > 0 and any(abs(lx - cx) <= 3.0 for cx in climbs):
                wall = 8.0
            d = abs(lz)
            if d <= floor / 2:
                f = 1.0
            elif d <= floor / 2 + wall:
                f = 1.0 - (d - floor / 2) / wall
            else:
                f = 0.0
            dh[r, c] = -depth * f * fx
    dh[0, :] = 0; dh[-1, :] = 0; dh[:, 0] = 0; dh[:, -1] = 0
    return dh, cols, rows


def site(routes, pois, pocket_deg, rmin=700, rmax=1500, clear=90.0, want_lane=False):
    """game angle: compass deg, 0 = north = -z, clockwise. Returns (x, z) far from lanes (or ON a vehicle lane when want_lane)."""
    best = None
    for rr in np.arange(rmin, rmax, 25):
        for dd in np.arange(-25, 25.1, 2.5):
            a = math.radians(pocket_deg + dd)
            x, z = rr * math.sin(a), -rr * math.cos(a)
            if any(math.hypot(x - q["x"], z - q["z"]) < float(q.get("pad_m") or 0) + 200 + 160 for q in pois.values() if float(q.get("pad_m") or 0) > 0):
                continue
            dl = min(seg_dist(x, z, r["polyline_xzy"]) for r in routes)
            if want_lane:
                vr = [r for r in routes if r["mode"] == "vehicle" and r["pocket"] != "A"]
                dv = min(seg_dist(x, z, r["polyline_xzy"]) for r in vr)
                if dv < 3 and (best is None or dv < best[0]):
                    best = (dv, x, z)
            elif dl >= clear and (best is None or dl > best[0]):
                best = (dl, x, z)
    return best


def patch(pid, kind, x, z, dh, cols, rows, yaw=0.0, dx=STEP, pocket=None):
    p = {"id": pid, "kind": kind, "origin": [snap(x, cols) if dx == STEP and yaw == 0 else x, snap(z, rows) if dx == STEP and yaw == 0 else z],
         "yaw": yaw, "dx": dx, "cols": cols, "rows": rows, "dh": [round(float(v), 4) for v in dh.ravel()]}
    if pocket:
        p["pocket"] = pocket
    return p


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--routes", required=True); ap.add_argument("--map", required=True); ap.add_argument("--out", required=True)
    a = ap.parse_args()
    routes = json.load(open(a.routes))["routes"]
    pois = json.load(open(a.map))["pois"]
    te = site(routes, pois, 270.0)          # pocket E (W)
    rv = site(routes, pois, 135.0)          # pocket C (SE)
    print("sites: terrace E (%.0f, %.0f) %.0f m from a lane; ravine C (%.0f, %.0f) %.0f m" % (te[1], te[2], te[0], rv[1], rv[2], rv[0]))
    dT, cT, rT = terrace()
    dR, cR, rR = ravine()
    T = patch("synth_terrace_E", "terrace", te[1], te[2], dT, cT, rT, pocket="E")
    R = patch("synth_ravine_C", "ravine", rv[1], rv[2], dR, cR, rR, pocket="C")
    out = {"_comment": "GG1 synthetic sample (not game data): one terrace (pocket E), one ravine (pocket C), groundstamp_v66 patches. Fiction: a video game.",
           "patches": [T, R]}
    json.dump(out, open(f"{a.out}/synth_pass.json", "w"))
    sp = pois["salt_pan"]
    json.dump({"patches": [patch("red_poi", "terrace", sp["x"] + 300, sp["z"], dT, cT, rT, pocket="E")]}, open(f"{a.out}/red_c3_poi.json", "w"))
    dB, cB, rB = terrace(cols=121, step=4.0, run=150.0, ramps=(), tank=())
    json.dump({"patches": [patch("red_terrace", "terrace", te[1], te[2], dB, cB, rB, pocket="E")]}, open(f"{a.out}/red_c4_terrace.json", "w"))
    ln = site(routes, pois, 135.0, want_lane=True)
    dV, cV, rV = ravine(depth=4.0, floor=3.0, climbs=())
    json.dump({"patches": [patch("red_ravine", "ravine", ln[1], ln[2], dV, cV, rV, pocket="C")]}, open(f"{a.out}/red_c5_ravine.json", "w"))
    dS, cS, rS = terrace(plateau_to_edge=True)
    json.dump({"patches": [patch("red_seam", "terrace", te[1], te[2], dS, cS, rS, pocket="E")]}, open(f"{a.out}/red_c0_seam.json", "w"))
    # off-grid: the same terrace sampled at 1 m, turned 30 deg
    d1 = np.kron(dT, np.ones((2, 2)))[:-1, :-1]
    json.dump({"patches": [patch("red_offgrid", "terrace", te[1] + 0.5, te[2] + 0.5, d1, d1.shape[1], d1.shape[0], yaw=math.radians(30), dx=1.0, pocket="E")]},
              open(f"{a.out}/red_g2_offgrid.json", "w"))
    print("ravine red on a lane at (%.0f, %.0f), %.1f m off its line" % (ln[1], ln[2], ln[0]))


if __name__ == "__main__":
    main()
