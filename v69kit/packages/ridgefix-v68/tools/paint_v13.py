"""RIDGEFIX v1.3: gravel (packed) splat on the new roads + runway, rock/strata redone on cells whose height changed; preview png.
python3 -I paint_v13.py <ridgefix data dir> <desertrim base dir>"""
import json, math, sys
import numpy as np
from PIL import Image
from scipy import ndimage
D, B = sys.argv[1], sys.argv[2]
N = 6001
hn = np.fromfile(D + "/height_2m.r16", dtype="<u2").reshape(N, N).astype(np.float32) * 0.005 - 50
ho = np.fromfile(B + "/height_2m.r16", dtype="<u2").reshape(N, N).astype(np.float32) * 0.005 - 50
h4, o4 = hn[::2, ::2], ho[::2, ::2]
M = 3001
s0 = np.array(Image.open(B + "/splat0_4m.png")).astype(np.float32)   # sand, packed, rock, strata
s1 = np.array(Image.open(B + "/splat1_4m.png")).astype(np.float32)   # glass, rubble, -
info = json.load(open(D + "/ridgefix_v68_info.json"))
xs = -6000 + np.arange(M) * 4.0
road = np.zeros((M, M), np.float32)
def paint_line(pts, half, feather):
    pts = np.asarray(pts, float)
    x0, x1 = pts[:, 0].min() - half - feather, pts[:, 0].max() + half + feather
    z0, z1 = pts[:, 1].min() - half - feather, pts[:, 1].max() + half + feather
    c0, c1 = max(0, int((x0 + 6000) / 4)), min(M, int((x1 + 6000) / 4) + 2)
    r0, r1 = max(0, int((z0 + 6000) / 4)), min(M, int((z1 + 6000) / 4) + 2)
    X, Z = np.meshgrid(xs[c0:c1], xs[r0:r1]); best = np.full(X.shape, 1e9)
    for (ax, az), (bx, bz) in zip(pts[:-1], pts[1:]):
        vx, vz = bx - ax, bz - az; L2 = vx * vx + vz * vz + 1e-9
        t = np.clip(((X - ax) * vx + (Z - az) * vz) / L2, 0, 1)
        best = np.minimum(best, np.hypot(X - ax - t * vx, Z - az - t * vz))
    w = np.clip((half + feather - best) / feather, 0, 1); w = w * w * (3 - 2 * w)
    road[r0:r1, c0:c1] = np.maximum(road[r0:r1, c0:c1], w)
for r in info["roads"]:
    paint_line([q[:2] for q in r["road_path"]], 13.0, 6.0)   # track ~26 m packed inside the 32 m shelf, soft edge
for rw in (info.get("runways") or ([info["runway"]] if info.get("runway") else [])):
    paint_line([rw["a"], rw["b"]], rw["width_m"] / 2.0, 8.0)
gz, gx = np.gradient(h4, 4.0); slope = np.degrees(np.arctan(np.hypot(gx, gz)))
sm = lambda t: np.clip(t, 0, 1) ** 2 * (3 - 2 * np.clip(t, 0, 1))
rock = sm((slope - 28.0) / 12.0)
changed = ndimage.binary_dilation(np.abs(h4 - o4) > 0.5, iterations=2) | (road > 0)
# recompute the changed cells: rock/strata from the new slope, packed = road, glass/rubble kept off the road
W = np.concatenate([s0, s1[..., :2]], -1) / 255.0           # 6 weights
Wn = W.copy()
strata = rock * (0.5 + 0.5 * np.sin(h4 / 7.0))
Wn[..., 2] = rock - strata * 0.6; Wn[..., 3] = strata * 0.6
Wn[..., 1] = np.maximum(W[..., 1] * (1 - rock), road * (1 - rock))
Wn[..., 4] = W[..., 4] * (1 - road) * (1 - rock)
Wn[..., 5] = W[..., 5] * (1 - road) * (1 - rock)
Wn[..., 0] = np.clip(1 - Wn[..., 1:].sum(-1), 0, 1)
Wn /= np.maximum(Wn.sum(-1, keepdims=True), 1e-6)
W = np.where(changed[..., None], Wn, W)
q = np.floor(W * 255).astype(np.int32); q[..., 0] += 255 - q.sum(-1)
q = np.clip(q, 0, 255).astype(np.uint8)
Image.fromarray(q[..., :4], "RGBA").save(D + "/splat0_4m.png", optimize=False, compress_level=6)
s1n = np.array(Image.open(B + "/splat1_4m.png")); s1n[..., 0] = q[..., 4]; s1n[..., 1] = q[..., 5]
Image.fromarray(s1n, "RGB").save(D + "/splat1_4m.png", optimize=False, compress_level=6)
Image.fromarray((np.clip(hn[::12, ::12] / 220.0, 0, 1) * 255).astype(np.uint8), "L").save(D + "/preview_height.png")
print("RFPAINT: changed cells", int(changed.sum()), "road cells", int((road > 0.5).sum()), "packed on road mean",
      round(float(W[..., 1][road > 0.9].mean()), 3), "rock on road mean", round(float(W[..., 2][road > 0.9].mean()), 3))
