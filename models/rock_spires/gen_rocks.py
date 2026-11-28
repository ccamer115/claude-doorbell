#!/usr/bin/env python3
"""DRK-01 Desert rock formations, set 1. Low-poly, flat-shaded, vertex-coloured sandstone.
Units metres, Y up, origin at ground level under the formation's centre. Every model
carries a 12 m skirt below y=0 so it can sit on sloping ground without gaps.
Usage: gen_rocks.py <out_dir>   -> <name>_lod0.glb (close) and <name>_lod1.glb (far) per model + rocks_manifest.json
Needs only numpy. Deterministic (fixed seeds)."""
import json, struct, sys, os
import numpy as np

SKIRT = 12.0
SAND = np.array([0.80, 0.66, 0.46])
PAL = np.array([[0.56, 0.35, 0.23], [0.66, 0.44, 0.28], [0.44, 0.27, 0.19], [0.61, 0.39, 0.25], [0.50, 0.31, 0.22], [0.70, 0.50, 0.33]])


def loft(rings, cap_top=True, cap_bot=True):
    """rings: list of (N,3) arrays. Returns (T,3,3) triangles."""
    tris = []
    for a, b in zip(rings[:-1], rings[1:]):
        n = len(a)
        for j in range(n):
            k = (j + 1) % n
            tris.append([a[j], a[k], b[k]])
            tris.append([a[j], b[k], b[j]])
    for ring, on, flip in ((rings[-1], cap_top, False), (rings[0], cap_bot, True)):
        if not on:
            continue
        c = ring.mean(axis=0)
        n = len(ring)
        for j in range(n):
            k = (j + 1) % n
            tris.append([ring[k], ring[j], c] if flip else [ring[j], ring[k], c])
    t = np.array(tris, dtype=np.float64)
    # drop degenerate
    cr = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
    t = t[np.linalg.norm(cr, axis=1) > 1e-6]
    # outward: signed volume positive
    vol = np.einsum("ij,ij->i", t[:, 0], np.cross(t[:, 1], t[:, 2])).sum()
    if vol < 0:
        t = t[:, ::-1]
    return t


def column(rng, n, levels, rx, rz, lean=(0, 0), lobes=0.18, jitter=0.05, twist=0.0, top_tilt=0.0):
    """levels: list of (height, radius_factor). Lobed cross-section kept the same up the column
    so walls read as sheer; small per-ring jitter breaks the facets."""
    ang = np.linspace(0, 2 * np.pi, n, endpoint=False) + rng.uniform(0, 6.28)
    ang += rng.uniform(-0.5, 0.5, n) * (np.pi / n) * 0.8
    lobe = 1 + lobes * rng.uniform(-1, 1, n)
    H = max(h for h, _ in levels)
    rings = []
    for i, (h, rf) in enumerate(levels):
        f = max(h, 0) / H
        a = ang + twist * f
        r = lobe * (1 + jitter * rng.uniform(-1, 1, n)) * rf
        x = np.cos(a) * rx * r + lean[0] * f * f
        z = np.sin(a) * rz * r + lean[1] * f * f
        y = np.full(n, float(h))
        if i == len(levels) - 1 and top_tilt:
            y = y + top_tilt * (np.cos(a - ang[0])) * rx * rf
        rings.append(np.stack([x, y, z], axis=1))
    return loft(rings)


def spire(seed, H, r, lean=(0, 0), n=7, chisel=0.9):
    rng = np.random.default_rng(seed)
    lv = [(-SKIRT, 1.75), (0, 1.6), (0.07 * H, 1.05), (0.16 * H, 0.86), (0.33 * H, 0.74), (0.36 * H, 0.60),
          (0.58 * H, 0.52), (0.61 * H, 0.40), (0.80 * H, 0.33), (0.83 * H, 0.22), (H, 0.10)]
    return column(rng, n, lv, r, r * rng.uniform(0.7, 0.95), lean=lean, lobes=0.22, jitter=0.07, twist=rng.uniform(-0.5, 0.5), top_tilt=chisel)


def mesa(seed, rx, rz, H, n=14, tall=False):
    rng = np.random.default_rng(seed)
    if tall:
        lv = [(-SKIRT, 1.55), (0, 1.45), (0.16 * H, 0.95), (0.2 * H, 0.80), (0.62 * H, 0.76), (0.64 * H, 0.66), (0.93 * H, 0.63), (H, 0.58)]
    else:
        lv = [(-SKIRT, 1.32), (0, 1.26), (0.26 * H, 1.0), (0.32 * H, 0.90), (0.66 * H, 0.88), (0.69 * H, 0.82), (0.97 * H, 0.80), (H, 0.77)]
    return column(rng, n, lv, rx, rz, lobes=0.16, jitter=0.03)


def fin(seed, L, H, w, bend=0.0, stations=15, dip=0.0):
    """Knife ridge: thin blade running along x. dip>0 makes a hogback slab: one sheer face (+z), one dip slope (-z)."""
    rng = np.random.default_rng(seed)
    xs = np.linspace(-L / 2, L / 2, stations)
    xs[1:-1] += rng.uniform(-0.25, 0.25, stations - 2) * (L / stations)
    rings = []
    for i, x in enumerate(xs):
        u = (x + L / 2) / L
        env = np.sin(np.pi * u) ** 0.45
        notch = 1 - 0.5 * rng.random() * (i % 2)  # saw-tooth crest
        h = max(H * env * notch * rng.uniform(0.85, 1.0), 2.0) if 0 < i < stations - 1 else 1.5
        zc = bend * L * (4 * u * (1 - u) - 0.5) + rng.uniform(-0.6, 0.6) * w * 0.3
        ww = w * (0.55 + 0.45 * env)
        if dip > 0:
            back = h / np.tan(np.radians(dip))
            prof = [(-back - 6, -SKIRT), (-back, 0), (-back * 0.45, h * 0.52), (-ww * 0.4, h * 0.97), (ww * 0.3, h), (ww * 0.9, h * 0.55), (ww * 1.4, 0.05 * h), (ww * 2.6, -SKIRT)]
        else:
            off = rng.uniform(-0.3, 0.3) * ww
            prof = [(-ww * 2.4, -SKIRT), (-ww * 1.7, 0), (-ww * 0.95, h * 0.2), (-ww * 0.6, h * 0.62), (off - ww * 0.12, h * 0.94), (off, h),
                    (off + ww * 0.15, h * 0.9), (ww * 0.55, h * 0.58), (ww * 1.0, h * 0.18), (ww * 1.7, 0), (ww * 2.4, -SKIRT)]
        rings.append(np.array([[x, y, zc + z] for z, y in prof]))
    return loft(rings)


def arch(seed, span, H, r):
    rng = np.random.default_rng(seed)
    a = span / 2
    K = 13
    rings = []
    n = 6
    for k in range(K):
        s = -1 + 2 * k / (K - 1)
        s2 = np.sign(s) * abs(s) ** 0.8
        px, py = a * s2, (H - r * 0.6) * (1 - s2 * s2) ** 0.85 - SKIRT * (abs(s2) ** 6)
        if k in (0, K - 1):
            py = -SKIRT
        # tangent numerically
        e = 1e-3
        q = np.clip(s2 + e, -1, 1)
        tx, ty = a * q - px, (H - r * 0.6) * (1 - q * q) ** 0.85 - ((H - r * 0.6) * (1 - s2 * s2) ** 0.85)
        if abs(s2) > 0.97:
            tx, ty = 0.0, -np.sign(s2) * 1.0 if s2 > 0 else 1.0
        t = np.array([tx, ty]) / (np.hypot(tx, ty) + 1e-12)
        nx, ny = -t[1], t[0]
        rr = r * (0.62 + 0.75 * abs(s2) ** 2.2) * rng.uniform(0.9, 1.1)
        ring = []
        for j in range(n):
            ang = 2 * np.pi * j / n + 0.3
            c, sn = np.cos(ang) * rr * rng.uniform(0.85, 1.1), np.sin(ang) * rr * 0.8 * rng.uniform(0.85, 1.1)
            ring.append([px + nx * c, py + ny * c, sn])
        rings.append(np.array(ring))
    return loft(rings)


def place(t, dx=0, dz=0, yaw=0.0, s=1.0):
    c, sn = np.cos(yaw), np.sin(yaw)
    R = np.array([[c, 0, sn], [0, 1, 0], [-sn, 0, c]])
    return (t * s) @ R.T + np.array([dx, 0, dz])



class Bands:
    """Horizontal rock layers shared by the close and far versions of one model: hard layers stand proud, soft ones are cut back."""
    def __init__(self, seed, tmin=2.2, tmax=6.5, hi=260.0):
        rng = np.random.default_rng(seed + 5000)
        b = [-SKIRT]
        while b[-1] < hi:
            b.append(b[-1] + rng.uniform(tmin, tmax))
        self.b = np.array(b)
        h = rng.uniform(0.35, 1.0, len(b))
        h[1::2] *= -1
        self.h = h
        self.tone = rng.integers(0, len(PAL), len(b))

    def idx(self, y):
        return np.clip(np.searchsorted(self.b, y, side="right") - 1, 0, len(self.b) - 1)

    def hard(self, y):
        return self.h[self.idx(y)]


def column_hd(rng, n, levels, rx, rz, bands, lean=(0, 0), lobes=0.18, jitter=0.05, twist=0.0, top_tilt=0.0, N=24, relief=0.07, flutes=7, fw=(0.10, 0.22), fd=(0.06, 0.16)):
    ang0 = np.linspace(0, 2 * np.pi, n, endpoint=False) + rng.uniform(0, 6.28)
    ang0 += rng.uniform(-0.5, 0.5, n) * (np.pi / n) * 0.8
    lobe0 = 1 + lobes * rng.uniform(-1, 1, n)
    r2 = np.random.default_rng(int(rng.integers(1 << 30)))
    a = np.linspace(0, 2 * np.pi, N, endpoint=False) + ang0[0]
    lobe = np.interp(a, ang0, lobe0, period=2 * np.pi)
    hs = np.array([h for h, _ in levels]); rfs = np.array([r for _, r in levels]); H = hs.max()
    fa = r2.uniform(0, 2 * np.pi, flutes); fdd = r2.uniform(*fd, flutes); fww = r2.uniform(*fw, flutes)
    f0 = r2.uniform(-0.1, 0.45, flutes); f1 = f0 + r2.uniform(0.35, 0.8, flutes); fdr = r2.uniform(-0.4, 0.4, flutes)
    ys = [(float(h), None) for h in hs]
    for yb in bands.b:
        if 0.5 < yb < H - 0.5 and np.abs(hs - yb).min() > 0.4:
            ys.append((yb - 0.02, bands.hard(yb - 0.5))); ys.append((yb + 0.02, bands.hard(yb + 0.5)))
    ys.sort(key=lambda p: p[0])
    rings = []
    for i, (y, hv) in enumerate(ys):
        if hv is None:
            hv = bands.hard(y)
        f = max(y, 0) / H
        fade = float(np.clip(y / (0.07 * H), 0, 1))
        rf = np.interp(y, hs, rfs)
        aa = a + twist * f
        g = np.zeros(N)
        for q in range(flutes):
            act = np.clip((f - f0[q]) / 0.08, 0, 1) * np.clip((f1[q] - f) / 0.08, 0, 1)
            da = (aa - (fa[q] + fdr[q] * f) + np.pi) % (2 * np.pi) - np.pi
            g += fdd[q] * act * np.exp(-(da / fww[q]) ** 2)
        r = lobe * rf * (1 + relief * hv * fade) * (1 - g * fade) * (1 + jitter * 0.35 * r2.uniform(-1, 1, N))
        x = np.cos(aa) * rx * r + lean[0] * f * f
        z = np.sin(aa) * rz * r + lean[1] * f * f
        yy = np.full(N, y)
        if i == len(ys) - 1 and top_tilt:
            yy = yy + top_tilt * np.cos(aa - ang0[0]) * rx * rf
        rings.append(np.stack([x, yy, z], axis=1))
    return loft(rings)


def spire_any(seed, H, r, bands, lean=(0, 0), n=7, chisel=0.9, hd=False):
    if not hd:
        return spire(seed, H, r, lean=lean, n=n, chisel=chisel)
    rng = np.random.default_rng(seed)
    lv = [(-SKIRT, 1.75), (0, 1.6), (0.07 * H, 1.05), (0.16 * H, 0.86), (0.33 * H, 0.74), (0.36 * H, 0.60),
          (0.58 * H, 0.52), (0.61 * H, 0.40), (0.80 * H, 0.33), (0.83 * H, 0.22), (H, 0.10)]
    return column_hd(rng, n, lv, r, r * rng.uniform(0.7, 0.95), bands, lean=lean, lobes=0.22, jitter=0.07, twist=rng.uniform(-0.5, 0.5), top_tilt=chisel,
                     N=22 if r < 14 else 26, relief=0.10, flutes=8)


def mesa_any(seed, rx, rz, H, bands, n=14, tall=False, hd=False):
    if not hd:
        return mesa(seed, rx, rz, H, n=n, tall=tall)
    rng = np.random.default_rng(seed)
    if tall:
        lv = [(-SKIRT, 1.55), (0, 1.45), (0.16 * H, 0.95), (0.2 * H, 0.80), (0.62 * H, 0.76), (0.64 * H, 0.66), (0.93 * H, 0.63), (H, 0.58)]
    else:
        lv = [(-SKIRT, 1.32), (0, 1.26), (0.26 * H, 1.0), (0.32 * H, 0.90), (0.66 * H, 0.88), (0.69 * H, 0.82), (0.97 * H, 0.80), (H, 0.77)]
    return column_hd(rng, n, lv, rx, rz, bands, lobes=0.16, jitter=0.03, N=34 if tall else 46, relief=0.05 if tall else 0.03,
                     flutes=11 if tall else 16, fw=(0.05, 0.12), fd=(0.05, 0.13))


def fin_any(seed, L, H, w, bands, bend=0.0, stations=15, dip=0.0, hd=False, M=5):
    if not hd:
        return fin(seed, L, H, w, bend=bend, stations=stations, dip=dip)
    rng = np.random.default_rng(seed)
    xs = np.linspace(-L / 2, L / 2, stations)
    xs[1:-1] += rng.uniform(-0.25, 0.25, stations - 2) * (L / stations)
    hh, zz, wws, offs = [], [], [], []
    for i, x in enumerate(xs):  # same draws as the far version so the big shape matches
        u = (x + L / 2) / L
        env = np.sin(np.pi * u) ** 0.45
        notch = 1 - 0.5 * rng.random() * (i % 2)
        h = max(H * env * notch * rng.uniform(0.85, 1.0), 2.0) if 0 < i < stations - 1 else 1.5
        zc = bend * L * (4 * u * (1 - u) - 0.5) + rng.uniform(-0.6, 0.6) * w * 0.3
        ww = w * (0.55 + 0.45 * env)
        off = 0.0 if dip > 0 else rng.uniform(-0.3, 0.3) * ww
        hh.append(h); zz.append(zc); wws.append(ww); offs.append(off)
    r2 = np.random.default_rng(seed + 777)
    X = np.linspace(-L / 2, L / 2, (stations - 1) * M + 1)
    Hh = np.interp(X, xs, hh); Zc = np.interp(X, xs, zz); Ww = np.interp(X, xs, wws); Of = np.interp(X, xs, offs)
    Hh[1:-1] *= 1 - 0.22 * r2.random(len(X) - 2) * (np.arange(len(X) - 2) % 2)  # finer teeth on the crest
    Zc += r2.normal(0, 0.35, len(X))
    yl = [0.0] + [float(b) for b in bands.b if 1.0 < b < max(hh)]
    rings = []
    for x, h, zc, ww, off in zip(X, Hh, Zc, Ww, Of):
        back = h / np.tan(np.radians(dip)) if dip > 0 else 0
        left, right = [], []
        for y in yl:
            t = min(y / h, 1.0)
            if dip > 0:
                zl = np.interp(t, [0, 0.52, 0.97, 1], [-back, -back * 0.45, -ww * 0.4, ww * 0.3])
                zr = np.interp(t, [0, 0.05, 0.55, 1], [ww * 1.6, ww * 1.4, ww * 0.9, ww * 0.3])
                dl, dr = 0.5, 1.5
            else:
                zl = np.interp(t, [0, 0.2, 0.62, 0.94, 1], [-1.7 * ww, -0.95 * ww, -0.6 * ww, off - 0.12 * ww, off])
                zr = np.interp(t, [0, 0.18, 0.58, 0.9, 1], [1.7 * ww, 1.0 * ww, 0.55 * ww, off + 0.15 * ww, off])
                dl = dr = 1.1
            if t < 1 and y > 0:
                e = bands.hard(y + 0.3) * min(1.0, y / 5.0) * (1 - t) ** 0.4
                zl -= dl * e + r2.normal(0, 0.2); zr += dr * e + r2.normal(0, 0.2)
            yy = min(y, h)
            left.append((zl, yy)); right.append((zr, yy))
        prof = [((-back - 6) if dip > 0 else -ww * 2.4, -SKIRT)] + left + [(ww * 0.3 if dip > 0 else off, h)] + right[::-1] + [(ww * 2.6 if dip > 0 else ww * 2.4, -SKIRT)]
        rings.append(np.array([[x, y, zc + z] for z, y in prof]))
    return loft(rings)


def arch_any(seed, span, H, r, bands, hd=False):
    if not hd:
        return arch(seed, span, H, r)
    rng = np.random.default_rng(seed + 31)
    a = span / 2; K = 45; n = 12
    ctrl = rng.uniform(0.88, 1.12, 13)
    rings = []
    def P(s2):
        return a * s2, (H - r * 0.6) * (1 - s2 * s2) ** 0.85 - SKIRT * (abs(s2) ** 6)
    for k in range(K):
        s = -1 + 2 * k / (K - 1)
        s2 = np.sign(s) * abs(s) ** 0.8
        px, py = P(s2)
        if k in (0, K - 1):
            py = -SKIRT
        q0, q1 = np.clip(s2 - 1e-3, -1, 1), np.clip(s2 + 1e-3, -1, 1)
        (x0, y0), (x1, y1) = P(q0), P(q1)
        tx, ty = x1 - x0, y1 - y0
        if abs(s2) > 0.97:
            tx, ty = 0.0, (-1.0 if s2 > 0 else 1.0)
        l = np.hypot(tx, ty) + 1e-12
        nx, ny = -ty / l, tx / l
        rr = r * (0.62 + 0.75 * abs(s2) ** 2.2) * np.interp(k / (K - 1) * 12, np.arange(13), ctrl)
        ring = []
        for j in range(n):
            ang = 2 * np.pi * j / n + 0.3
            c, sn = np.cos(ang) * rr, np.sin(ang) * rr * 0.8
            vy = py + ny * c
            e = (1 + 0.10 * bands.hard(vy) * float(np.clip(vy / 5.0, 0, 1))) * rng.uniform(0.96, 1.04)
            ring.append([px + nx * c * e, py + ny * c * (1 + (e - 1) * 0.3), sn * e])
        rings.append(np.array(ring))
    return loft(rings)


def colourise(t, bands, seed):
    rng = np.random.default_rng(seed + 999)
    nrm = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
    nrm /= np.linalg.norm(nrm, axis=1, keepdims=True)
    cen = t.mean(axis=1)
    bi = bands.idx(cen[:, 1])
    col = PAL[bands.tone[bi]] * np.where(bands.h[bi] > 0, 0.93, 1.06)[:, None] * rng.uniform(0.95, 1.05, (len(t), 1))
    up = np.clip((nrm[:, 1] - 0.55) / 0.4, 0, 1)[:, None]  # sand dusts the ledges and tops
    col = col * (1 - 0.4 * up) + SAND * 0.4 * up
    foot = np.clip(1 - cen[:, 1] / 5.0, 0, 1)[:, None]  # blends into the dune at the foot
    col = col * (1 - 0.8 * foot) + SAND * 0.8 * foot
    return nrm, np.clip(col, 0, 1) ** 2.2  # glTF COLOR_0 is linear

def write_glb(path, name, t, nrm, col):
    T = len(t)
    pos = t.reshape(-1, 3).astype("<f4")
    nor = np.repeat(nrm, 3, axis=0).astype("<f4")
    co = np.repeat(col, 3, axis=0).astype("<f4")
    idx = np.arange(T * 3, dtype="<u2" if T * 3 < 65535 else "<u4")
    blobs = [pos.tobytes(), nor.tobytes(), co.tobytes(), idx.tobytes()]
    views, off = [], 0
    for i, b in enumerate(blobs):
        pad = (-len(b)) % 4
        views.append({"buffer": 0, "byteOffset": off, "byteLength": len(b), "target": 34963 if i == 3 else 34962})
        blobs[i] = b + b"\0" * pad
        off += len(blobs[i])
    n = T * 3
    gltf = {
        "asset": {"version": "2.0", "generator": "Project Reach DRK-01 gen_rocks.py"},
        "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [{"mesh": 0, "name": name}],
        "meshes": [{"name": name, "primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "COLOR_0": 2}, "indices": 3, "material": 0}]}],
        "materials": [{"name": "drk_sandstone_vcol", "pbrMetallicRoughness": {"baseColorFactor": [1, 1, 1, 1], "metallicFactor": 0, "roughnessFactor": 1}}],
        "buffers": [{"byteLength": off}], "bufferViews": views,
        "accessors": [
            {"bufferView": 0, "componentType": 5126, "count": n, "type": "VEC3", "min": pos.min(0).tolist(), "max": pos.max(0).tolist()},
            {"bufferView": 1, "componentType": 5126, "count": n, "type": "VEC3"},
            {"bufferView": 2, "componentType": 5126, "count": n, "type": "VEC3"},
            {"bufferView": 3, "componentType": 5123 if idx.dtype.itemsize == 2 else 5125, "count": n, "type": "SCALAR"},
        ],
    }
    js = json.dumps(gltf, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    binb = b"".join(blobs)
    with open(path, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, 12 + 8 + len(js) + 8 + len(binb)))
        f.write(struct.pack("<I4s", len(js), b"JSON") + js)
        f.write(struct.pack("<I4s", len(binb), b"BIN\0") + binb)



DEFS = [
    ("spire_needle_a", "spire", "Needle spire", lambda B, hd: spire_any(11, 120, 17, B, lean=(9, -4), hd=hd)),
    ("spire_needle_b", "spire", "Leaning spire", lambda B, hd: spire_any(23, 85, 13, B, lean=(-16, 7), n=6, hd=hd)),
    ("spire_fang_c", "spire", "Great fang", lambda B, hd: spire_any(37, 155, 24, B, lean=(6, 12), n=8, chisel=1.4, hd=hd)),
    ("spire_cluster", "cluster", "Spire cluster", lambda B, hd: np.concatenate([
        place(spire_any(41, 110, 15, B, lean=(5, 3), hd=hd), 0, 0), place(spire_any(42, 70, 11, B, lean=(-8, 2), n=6, hd=hd), 30, 14, 1.1),
        place(spire_any(43, 92, 13, B, lean=(3, -9), n=6, hd=hd), -24, 22, 2.3), place(spire_any(44, 48, 10, B, lean=(6, 6), n=5, hd=hd), -18, -26, 4.0),
        place(spire_any(45, 60, 9, B, lean=(-4, -7), n=5, hd=hd), 26, -24, 5.2)])),
    ("mesa_broad", "mesa", "Broad mesa", lambda B, hd: mesa_any(51, 95, 68, 58, B, hd=hd)),
    ("butte_tower", "mesa", "Tower butte", lambda B, hd: mesa_any(52, 42, 36, 108, B, n=10, tall=True, hd=hd)),
    ("fin_knife_a", "fin", "Knife ridge, long", lambda B, hd: fin_any(61, 270, 92, 9, B, bend=0.06, hd=hd)),
    ("fin_knife_b", "fin", "Knife ridge, short", lambda B, hd: fin_any(62, 150, 62, 7, B, bend=-0.1, stations=11, hd=hd)),
    ("arch_span", "arch", "Wind arch", lambda B, hd: np.concatenate([arch_any(71, 96, 56, 11, B, hd=hd), place(spire_any(72, 46, 12, B, lean=(-5, 3), n=6, hd=hd), 62, 6, 0.7)])),
    ("hogback_slabs", "hogback", "Tilted slabs", lambda B, hd: np.concatenate([
        place(fin_any(81, 230, 46, 8, B, stations=13, dip=27, hd=hd, M=4), 0, 0), place(fin_any(82, 180, 34, 7, B, stations=11, dip=27, hd=hd, M=4), 25, -95),
        place(fin_any(83, 130, 24, 6, B, stations=9, dip=27, hd=hd, M=4), -20, -170)])),
]


def main(out):
    os.makedirs(out, exist_ok=True)
    man = []
    for i, (name, kind, label, fn) in enumerate(DEFS):
        B = Bands(i, tmin=3.5, tmax=8.0) if kind in ("fin", "hogback") else Bands(i)
        tris = {}
        for lod, hd in ((0, True), (1, False)):
            t = fn(B, hd)
            nrm, col = colourise(t, B, i)
            write_glb(os.path.join(out, f"{name}_lod{lod}.glb"), f"{name}_lod{lod}", t, nrm, col)
            tris[lod] = int(len(t))
        p = t.reshape(-1, 3)
        man.append({"name": name, "file_close": name + "_lod0.glb", "file_far": name + "_lod1.glb", "kind": kind, "label": label, "tris_close": tris[0], "tris_far": tris[1],
                    "height_m": round(float(p[:, 1].max()), 1), "size_x_m": round(float(np.ptp(p[:, 0])), 1), "size_z_m": round(float(np.ptp(p[:, 2])), 1),
                    "foot_radius_m": round(float(np.hypot(p[p[:, 1] < 3][:, 0], p[p[:, 1] < 3][:, 2]).max()), 1), "skirt_below_ground_m": SKIRT})
        print(name, tris)
    json.dump({"set": "DRK-01 set 1, round 2", "units": "metres, Y up, origin at ground under centre", "lod_switch_m": 600, "models": man}, open(os.path.join(out, "rocks_manifest.json"), "w"), indent=1)


if __name__ == "__main__":
    main(sys.argv[1])
