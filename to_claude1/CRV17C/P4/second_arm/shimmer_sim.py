#!/usr/bin/env python3
# P4 second arm: CPU model of the shimmer question (no GPU in the cloud). Fiction: a video game.
# Flat ground, pinhole camera 1920x1080, vertical fov 75 deg, flying at 150 m and 400 m, moving 1 m per frame toward the box.
# The rock layer (rockao_1m.png, 1 m/px) is sampled three ways for every 4th pixel:
#   nomip  = bilinear from mip 0 only (what the splat maps do today: create_from_image, no mipmaps)
#   mip    = trilinear, LOD from the pixel's own screen derivatives (isotropic: the blurrier, conservative case)
#   aniso  = trilinear at the minor-axis LOD, up to 16 taps along the major axis (what filter_linear_mipmap_anisotropic does, roughly)
#   truth  = 8x8 supersampled bilinear over the pixel's ground footprint (what an ideal filter shows)
# Reports per method, over pixels that land in the box, both divided by the truth's mean value (the layer is sparse):
#   shimmer = mean |err(t) - err(t-1)| with err = value - truth (frame-to-frame change that is NOT in the scene: sparkle)
#   error   = RMS of err (how far from the ideal picture)
# Run: python3 -I tests/v70rockbake/shimmer_sim.py rockao_1m.png rockao_1m.json [--control=nomip]   (red: the layer loaded without mipmaps)
import json, math, os, sys, zlib, struct
MAX_TAPS = float(os.environ.get("SHIMMER_MAX_TAPS", "4"))   # Godot 4 project default anisotropic_filtering_level = 4x; 16 if the project raises it
import numpy as np

def read_png_grey(p):
    b = open(p, "rb").read(); i = 8; idat = b""; w = h = 0
    while i < len(b):
        n = struct.unpack(">I", b[i:i+4])[0]; t = b[i+4:i+8]; d = b[i+8:i+8+n]
        if t == b"IHDR": w, h = struct.unpack(">II", d[:8])
        if t == b"IDAT": idat += d
        i += 12 + n
    raw = zlib.decompress(idat); a = np.frombuffer(raw, np.uint8).reshape(h, w + 1)
    assert (a[:, 0] == 0).all(), "filter type 0 only"
    return a[:, 1:].astype(np.float32) / 255.0

def pyramid(a):
    m = [a]
    while m[-1].shape[0] > 1:
        x = m[-1]; m.append(0.25 * (x[0::2, 0::2] + x[1::2, 0::2] + x[0::2, 1::2] + x[1::2, 1::2]))
    return m

def bilinear(img, u, v):          # u, v in 0..1 (u along x = columns, v along z = rows), clamp to edge
    n = img.shape[0]; x = np.clip(u * n - 0.5, 0, n - 1); y = np.clip(v * n - 0.5, 0, n - 1)
    x0 = np.floor(x).astype(int); y0 = np.floor(y).astype(int); x1 = np.minimum(x0 + 1, n - 1); y1 = np.minimum(y0 + 1, n - 1)
    fx = x - x0; fy = y - y0
    return (img[y0, x0] * (1 - fx) + img[y0, x1] * fx) * (1 - fy) + (img[y1, x0] * (1 - fx) + img[y1, x1] * fx) * fy

def trilinear(mips, u, v, lod):
    lod = np.clip(lod, 0, len(mips) - 1); l0 = np.floor(lod).astype(int); f = lod - l0
    out = np.zeros_like(u)
    for L in np.unique(l0):
        k = l0 == L
        a = bilinear(mips[L], u[k], v[k]); b = bilinear(mips[min(L + 1, len(mips) - 1)], u[k], v[k])
        out[k] = a * (1 - f[k]) + b * f[k]
    return out

def frame(cam, look, W=1920, H=1080, fov=75.0, sub=4):
    fwd = look - cam; fwd /= np.linalg.norm(fwd)
    right = np.cross(fwd, [0, 1, 0]); right /= np.linalg.norm(right); up = np.cross(right, fwd)
    t = math.tan(math.radians(fov) / 2)
    px, py = np.meshgrid(np.arange(0, W, sub) + 0.5, np.arange(0, H, sub) + 0.5)
    def hit(px, py):
        sx = (2 * px / W - 1) * t * W / H; sy = (1 - 2 * py / H) * t
        d = fwd[None, None] + sx[..., None] * right + sy[..., None] * up
        s = -cam[1] / np.minimum(d[..., 1], -1e-6)
        return cam[0] + s * d[..., 0], cam[2] + s * d[..., 2], d[..., 1] < -1e-4
    gx, gz, ok = hit(px, py)
    hx1, hz1, _ = hit(px + 1, py); hx2, hz2, _ = hit(px, py + 1)
    return gx, gz, ok, (hx1 - gx, hz1 - gz), (hx2 - gx, hz2 - gz)

def run(img, box, h, frames=20, control=None):
    mips = pyramid(img); x0, z0, S = box["x0"], box["z0"], box["size_m"]; n = img.shape[0]
    res = {"nomip": [], "mip": [], "aniso": [], "truth": []}
    for f in range(frames):
        cam = np.array([x0 + S + 300.0 - f * 1.0, h, z0 + S / 2])            # 300 m east of the box, flying west at 1 m/frame
        look = np.array([x0 + S / 2, 0.0, z0 + S / 2])
        gx, gz, ok, dx, dy = frame(cam, look)
        u = (gx - x0) / S; v = (gz - z0) / S
        inb = ok & (u > 0.01) & (u < 0.99) & (v > 0.01) & (v < 0.99)
        u, v = u[inb], v[inb]
        fx = np.hypot(dx[0][inb], dx[1][inb]) * n / S; fy = np.hypot(dy[0][inb], dy[1][inb]) * n / S
        lod = np.log2(np.maximum(np.maximum(fx, fy), 1e-6))
        res["nomip"].append(bilinear(mips[0], u, v))
        res["mip"].append(trilinear(mips, u, v, lod))
        mj = np.maximum(fx, fy); mn = np.maximum(np.minimum(fx, fy), 1e-6)
        taps = np.minimum(np.ceil(mj / mn), MAX_TAPS)
        lod_a = np.log2(np.maximum(mj / taps, 1e-6))
        ax = np.where(fx >= fy, 0, 1)     # which screen axis is the long one
        du = np.where(ax == 0, dx[0][inb], dy[0][inb]) / S; dv = np.where(ax == 0, dx[1][inb], dy[1][inb]) / S
        acc_a = np.zeros_like(u); T = int(taps.max())
        for t in range(T):
            w = (t < taps).astype(np.float32)
            o = ((t + 0.5) / np.maximum(taps, 1) - 0.5)
            acc_a += w * trilinear(mips, u + o * du, v + o * dv, lod_a)
        if control == "nomip":
            res["aniso"].append(bilinear(mips[0], u, v))   # red: the texture made without mipmaps (no generate_mipmaps): the GPU has no mip or anisotropic taps to use
        else:
            res["aniso"].append(acc_a / taps)
        acc = np.zeros_like(u)
        for a in (np.arange(8) + 0.5) / 8 - 0.5:
            for b in (np.arange(8) + 0.5) / 8 - 0.5:
                acc += bilinear(mips[0], u + (a * dx[0][inb] + b * dy[0][inb]) / S, v + (a * dx[1][inb] + b * dy[1][inb]) / S)
        res["truth"].append(acc / 64)
        if f == 0:
            med_px_along = float(np.median(np.maximum(fx, fy)))
    out = {}
    m = min(len(r) for r in res["truth"])
    tm = float(np.mean([np.mean(t[:m]) for t in res["truth"]]))
    for k, seq in res.items():
        if k == "truth":
            continue
        e = [seq[i][:m] - res["truth"][i][:m] for i in range(len(seq))]
        sh = np.mean([np.mean(np.abs(e[i] - e[i - 1])) for i in range(1, len(e))]) / tm
        err = np.sqrt(np.mean([np.mean(x ** 2) for x in e])) / tm
        out[k] = {"shimmer": round(float(sh), 3), "error": round(float(err), 3)}
    out["truth_mean"] = round(tm, 4)
    out["median_texels_per_pixel"] = round(med_px_along, 2)
    return out

if __name__ == "__main__":
    img = read_png_grey(sys.argv[1]); box = json.load(open(sys.argv[2]))["box"]
    control = None
    for a in sys.argv[3:]:
        if a.startswith("--control="): control = a.split("=", 1)[1]
    ok = True
    for h in (150.0, 400.0):
        r = run(img, box, h, control=control)
        # gauge: the shipped path (aniso, mipmapped) must sparkle at most half as much as no-mip, and be no further from truth
        g = r["aniso"]["shimmer"] <= r["nomip"]["shimmer"] / 2 and r["aniso"]["error"] <= r["nomip"]["error"]
        ok &= g
        print("height %.0f m: %s  -> %s" % (h, json.dumps(r), "PASS" if g else "FAIL"))
    print("SHIMMER GAUGE", "PASS" if ok else "FAIL", "(control=%s)" % control)
    sys.exit(0 if ok else 1)
