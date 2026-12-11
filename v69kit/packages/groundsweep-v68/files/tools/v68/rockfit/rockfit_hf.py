#!/usr/bin/env python3
"""ROCKFIT_V68 bake: per rock kind, a height-field collider of the DRAWN rock's top (replaces one box 0.85 x footprint x full height).
Fiction: a video game. Usage: python3 -I rockfit_hf.py <dfb01_r1 asset dir> <out json>
Straight-down rays over the mesh footprint give the drawn top. Nodes every res_m (0.25 m for rocks under 6 m, 0.5 m above). A node with no rock
above the bedded sand (15 % of height) is dropped to sink_m under the base, so nothing stands where nothing is drawn. Heights are in the mesh frame
(base y 0). The game builds one HeightMapShape3D per rock kind once and shares it across every rock of that kind.
"""
import sys, json, glob, os, numpy as np, trimesh
src, outp = sys.argv[1], sys.argv[2]
FINE = 0.05
res = {"_comment": "ROCKFIT_V68 per rock kind: w x d nodes, res_m spacing, centre cx/cz (mesh frame), heights row-major (row = z, col = x), base y 0. tools/v68/rockfit/rockfit_hf.py.", "kinds": {}, "fit": {}}

def top_grid(m, xs, zs, hi_y):
    X, Z = np.meshgrid(xs, zs, indexing='xy')   # rows = z, cols = x
    O = np.stack([X.ravel(), np.full(X.size, hi_y + 1), Z.ravel()], 1)
    loc, idx, _ = m.ray.intersects_location(O, np.tile([0, -1, 0], (len(O), 1)), multiple_hits=False)
    t = np.full(len(O), -1e9); t[idx] = loc[:, 1]
    return t.reshape(X.shape), X, Z

def interp(hf, r, x0, z0, X, Z):
    # Godot HeightMapShape3D triangles: (c,r)(c+1,r)(c,r+1) and (c+1,r)(c+1,r+1)(c,r+1)
    gx = (X - x0) / r; gz = (Z - z0) / r
    c = np.clip(np.floor(gx).astype(int), 0, hf.shape[1] - 2); rr = np.clip(np.floor(gz).astype(int), 0, hf.shape[0] - 2)
    u = gx - c; v = gz - rr
    h00 = hf[rr, c]; h10 = hf[rr, c + 1]; h01 = hf[rr + 1, c]; h11 = hf[rr + 1, c + 1]
    a = h00 + u * (h10 - h00) + v * (h01 - h00)
    b = h11 + (1 - u) * (h01 - h11) + (1 - v) * (h10 - h11)
    return np.where(u + v <= 1.0, a, b)

for f in sorted(glob.glob(os.path.join(src, 'dfb_rock_*_R1.glb'))):
    kind = os.path.basename(f)[:-4]
    m = trimesh.load(f, force='scene').to_geometry()
    lo, hi = m.bounds; sz = hi - lo; H = float(sz[1]); bed = 0.15 * H
    r = 0.25 if max(sz[0], sz[2]) < 6.0 else 0.5
    sink = -0.5 * H
    # nodes cover the footprint plus one ring
    nx = int(np.ceil(sz[0] / r)) + 3; nz = int(np.ceil(sz[2] / r)) + 3
    cx = float((lo[0] + hi[0]) / 2); cz = float((lo[2] + hi[2]) / 2)
    x0 = cx - (nx - 1) * r / 2; z0 = cz - (nz - 1) * r / 2
    xs = x0 + np.arange(nx) * r; zs = z0 + np.arange(nz) * r
    # node height = the LOWEST drawn top within a quarter cell round the node (keeps the surface at or under the drawing)
    hf = np.full((nz, nx), 1e9)
    for dx in ((-r / 4, 0, r / 4) if 'cliff' not in kind else (-r / 2, -r / 4, 0, r / 4, r / 2)):
        for dz in ((-r / 4, 0, r / 4) if 'cliff' not in kind else (-r / 2, -r / 4, 0, r / 4, r / 2)):
            t, _, _ = top_grid(m, xs + dx, zs + dz, hi[1])
            hf = np.minimum(hf, np.where(t - lo[1] > bed, t - lo[1], sink))
    hf = np.where(hf > 1e8, sink, hf)
    # fit on a fine grid
    fx = np.arange(lo[0] + FINE / 2, hi[0], FINE); fz = np.arange(lo[2] + FINE / 2, hi[2], FINE)
    tf, X, Z = top_grid(m, fx, fz, hi[1]); tf = tf - lo[1]
    vis = np.maximum(tf, bed)
    def stats(ct):
        up = ct > bed
        shelf = np.where(up, ct - vis, 0.0)
        miss = np.where(tf > bed, tf - np.maximum(ct, bed), 0.0)
        A = FINE * FINE
        return {"shelf_p95": round(float(np.percentile(shelf[up], 95)) if up.any() else 0.0, 2), "shelf_max": round(float(shelf.max()), 2),
                "shelf_area_over_0p3_m2": round(float((shelf > 0.3).sum() * A), 2),
                "miss_p95": round(float(np.percentile(miss[tf > bed], 95)), 2), "miss_area_over_0p5_m2": round(float((miss > 0.5).sum() * A), 2)}
    old = np.where((np.abs(X - cx) <= sz[0] * 0.425) & (np.abs(Z - cz) <= sz[2] * 0.425), H, 0.0)
    new = interp(hf, r, x0, z0, X, Z)
    res["kinds"][kind] = {"w": nx, "d": nz, "res_m": r, "cx": round(cx, 3), "cz": round(cz, 3), "h": [round(float(v), 3) for v in hf.ravel()]}
    res["fit"][kind] = {"size": [round(float(v), 2) for v in sz], "nodes": nx * nz, "old": stats(old), "new": stats(new)}
    print(kind, json.dumps(res["fit"][kind]))
json.dump(res, open(outp, 'w'))
