#!/usr/bin/env python3
# P4 SECOND ARM (rockbake_v70, default OFF): offline bake of a 1 m/px rock contact-shadow layer over one 1 km box.
# Fiction: a video game. Run: python3 -I tools/v70/rockbake/bake_rockao.py data/v66/desert/props.json OUT_DIR [x0 z0 size_m res]
# Default box: x -1500..-476, z -1000..24 (world metres; Firebase Anvil is at 0,0, pad 300 m), 1024 m at 1024 px = 1 m/px.
# Output: rockao_1m.png (8-bit grey, linear, NOT sRGB; texel (i,j) covers x0+j..x0+j+1, z0+i..z0+i+1), rockao_1m.json (box + stats),
#         rockao_eyelevel.json (3 boulders on flat ground for the eye-level stills at 5/10/20 m).
# Value = darkening weight 0..1: 1 under the rock's footprint (an ellipse from dim x/z, rotated by yaw), then a soft skirt
# falling as (1-d/w)^2 over w = max(1.0, 0.6 x rock height) metres outside it. 2x2 supersampled per texel. Mipmaps are made at
# load (Image.generate_mipmaps), not here: the PNG is mip 0 only.
import json, math, sys, time, zlib, struct
import numpy as np

def write_png_grey(path, a):
    h, w = a.shape
    raw = b"".join(b"\x00" + a[i].tobytes() for i in range(h))
    def chunk(t, d): return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 0, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw, 6)) + chunk(b"IEND", b""))

def bake(props_path, x0=-1500.0, z0=-1000.0, size=1024.0, res=1024, ss=2):
    props = json.load(open(props_path))["props"]
    rocks = [p for p in props if p["nav"] and p["mesh"] and max(p["dim"]) < 8.0]
    step = size / res
    inbox = [p for p in rocks if x0 - 8 <= p["x"] < x0 + size + 8 and z0 - 8 <= p["z"] < z0 + size + 8]
    g = np.zeros((res, res), dtype=np.float32)
    off = (np.arange(ss) + 0.5) / ss
    for p in inbox:
        ax, ay, az = p["dim"]
        rx, rz = 0.5 * ax, 0.5 * az
        w = max(1.0, 0.6 * ay)
        R = max(rx, rz) + w
        i0 = max(int((p["z"] - R - z0) / step), 0); i1 = min(int((p["z"] + R - z0) / step) + 1, res - 1)
        j0 = max(int((p["x"] - R - x0) / step), 0); j1 = min(int((p["x"] + R - x0) / step) + 1, res - 1)
        if i1 < i0 or j1 < j0:
            continue
        zz = z0 + (np.arange(i0, i1 + 1)[:, None] + off[None, :]).reshape(-1) * step - p["z"]
        xx = x0 + (np.arange(j0, j1 + 1)[:, None] + off[None, :]).reshape(-1) * step - p["x"]
        dz, dx = np.meshgrid(zz, xx, indexing="ij")
        c, s = math.cos(p["yaw"]), math.sin(p["yaw"])
        lx = dx * c - dz * s
        lz = dx * s + dz * c
        rn = np.sqrt((lx / rx) ** 2 + (lz / rz) ** 2)          # 1 on the footprint ellipse
        d = np.maximum(rn - 1.0, 0.0) * 0.5 * (rx + rz)          # metres outside it (approx.)
        v = np.clip(1.0 - d / w, 0.0, 1.0) ** 2
        v = v.reshape(i1 - i0 + 1, ss, j1 - j0 + 1, ss).mean(axis=(1, 3))
        g[i0:i1 + 1, j0:j1 + 1] = np.maximum(g[i0:i1 + 1, j0:j1 + 1], v)
    return g, rocks, inbox

if __name__ == "__main__":
    a = sys.argv
    out = a[2]
    x0, z0, size, res = (float(a[3]), float(a[4]), float(a[5]), int(a[6])) if len(a) > 6 else (-1500.0, -1000.0, 1024.0, 1024)
    t0 = time.time()
    g, rocks, inbox = bake(a[1], x0, z0, size, res)
    dt = time.time() - t0
    u8 = np.round(g * 255.0).astype(np.uint8)
    write_png_grey(out + "/rockao_1m.png", u8)
    inside = [p for p in inbox if x0 <= p["x"] < x0 + size and z0 <= p["z"] < z0 + size]
    lit = int((u8 > 12).sum()); solid = int((u8 > 229).sum())
    mip_bytes = sum((res >> k) ** 2 for k in range(int(math.log2(res)) + 1))
    st = {"box": {"x0": x0, "z0": z0, "size_m": size, "res": res, "m_per_px": size / res},
          "boulders_in_box": len(inside), "bake_s": round(dt, 2),
          "texels_touched_pct": round(100.0 * lit / res / res, 3), "texels_per_boulder_touched": round(lit / max(len(inside), 1), 1),
          "texels_per_boulder_solid": round(solid / max(len(inside), 1), 1),
          "vram_r8_bytes": res * res, "vram_r8_mips_bytes": mip_bytes, "vram_bc4_mips_bytes": mip_bytes // 2,
          "png_bytes": None}
    import os
    st["png_bytes"] = os.path.getsize(out + "/rockao_1m.png")
    json.dump(st, open(out + "/rockao_1m.json", "w"), indent=1)
    # eye-level picks: big boulders well inside the box, spread out
    cand = sorted([p for p in inside if max(p["dim"][0], p["dim"][2]) >= 4.0 and x0 + 100 < p["x"] < x0 + size - 100 and z0 + 100 < p["z"] < z0 + size - 100],
                  key=lambda p: (p["x"], p["z"]))
    picks = []
    for p in cand:
        if all(math.hypot(p["x"] - q["x"], p["z"] - q["z"]) > 200 for q in picks):
            picks.append(p)
        if len(picks) == 3:
            break
    eye = [{"rock": {"x": p["x"], "z": p["z"], "y": p["y"], "dim": p["dim"], "mesh": p["mesh"]},
            "cams": [{"dist_m": d, "x": round(p["x"] - d * 0.7071, 2), "z": round(p["z"] - d * 0.7071, 2), "eye_above_ground_m": 1.7,
                      "look_at": [p["x"], p["y"], p["z"]]} for d in (5.0, 10.0, 20.0)]} for p in picks]
    json.dump(eye, open(out + "/rockao_eyelevel.json", "w"), indent=1)
    print(json.dumps(st))
