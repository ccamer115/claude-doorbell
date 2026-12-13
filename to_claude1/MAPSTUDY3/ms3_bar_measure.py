#!/usr/bin/env python3
"""MAPSTUDY-3 T3: vertical play numbers from a BAR .smf heightmap (data only; no Lua is run). Fiction-free tooling.
usage: python3 -I bar_measure.py <map_dir> <label> <out_dir>"""
import sys, os, re, struct, json, math, collections
import numpy as np
from PIL import Image, ImageDraw

mapdir, label, out = sys.argv[1], sys.argv[2], sys.argv[3]
smf = [os.path.join(mapdir, "maps", f) for f in os.listdir(os.path.join(mapdir, "maps")) if f.lower().endswith(".smf")][0]
raw = open(smf, "rb").read()
(ver, mid, mapx, mapy, sq, tps, ts, hmin, hmax, hptr, typ, tiles, mini, metal, feat, nextra) = struct.unpack("<iiiiiiiffiiiiiii", raw[16:80])
txt = open(os.path.join(mapdir, "mapinfo.lua"), encoding="utf-8", errors="replace").read()   # read as text only
m1 = re.search(r"\n\s*minheight\s*=\s*(-?[\d.]+)", txt); m2 = re.search(r"\n\s*maxheight\s*=\s*(-?[\d.]+)", txt)
if m1 and m2:
    hmin, hmax = float(m1.group(1)), float(m2.group(1))
W, H = mapx + 1, mapy + 1
hm = np.frombuffer(raw, dtype="<u2", count=W * H, offset=hptr).reshape(H, W).astype(np.float32)
h = hmin + hm / 65535.0 * (hmax - hmin)           # elmos; water level 0
S = 8.0                                             # elmos per height node
size_x, size_z = mapx * S, mapy * S
RF = 4000.0 / max(size_x, size_z)                   # ring-fit metres per elmo (whole map squeezed to 4 km)
gz, gx = np.gradient(h, S)
slope = np.degrees(np.arctan(np.hypot(gx, gz)))
TANK, BOT, FORD = 27.0, 54.0, 20.0                  # BAR movedefs: SLOPE.MINIMUM / DIFFICULT, DEPTH.MAX_SHALLOW
land = h > -FORD                                    # land units can stand here (fordable included)
dry = h > 0
tankok = land & (slope < TANK)
botok = land & (slope < BOT)
botonly = land & (slope >= TANK) & (slope < BOT)
cliff = land & (slope >= BOT)
R = {"map": label, "smf": os.path.basename(smf), "size_e": [size_x, size_z], "ringfit_m_per_e": round(RF, 4),
     "h_range_e": [round(float(h.min()), 1), round(float(h.max()), 1)], "mapinfo_minmax": [hmin, hmax]}
R["share"] = {k: round(float(v.mean()) * 100, 1) for k, v in dict(dry=dry, deepwater=~land, tank=tankok, botonly=botonly, cliff=cliff).items()}
R["land_share_of_dry"] = {k: round(float((v & dry).sum() / dry.sum()) * 100, 1) for k, v in dict(tank=tankok, botonly=botonly, cliff=cliff).items()}

def label_cc(mask, conn8=True):
    lab = np.zeros(mask.shape, dtype=np.int32); n = 0
    Hh, Ww = mask.shape; flat = mask.ravel(); L = lab.ravel()
    nb = [(-1, 0), (1, 0), (0, -1), (0, 1)] + ([(-1, -1), (-1, 1), (1, -1), (1, 1)] if conn8 else [])
    for start in np.flatnonzero(flat):
        if L[start]:
            continue
        n += 1; L[start] = n; dq = collections.deque([start])
        while dq:
            p = dq.popleft(); y, x = divmod(p, Ww)
            for dy, dx in nb:
                yy, xx = y + dy, x + dx
                if 0 <= yy < Hh and 0 <= xx < Ww:
                    q = yy * Ww + xx
                    if flat[q] and not L[q]:
                        L[q] = n; dq.append(q)
    return lab, n

def extent(ys, xs):
    pts = np.stack([xs, ys], 1).astype(np.float64) * S
    if len(pts) < 3:
        return 0.0
    c = pts - pts.mean(0); u, s, vt = np.linalg.svd(c, full_matrices=False)
    pr = c @ vt[0]
    return float(pr.max() - pr.min())

# ---- cliff lines (slope >= 54: no land unit) and tank walls (slope >= 27) as connected bands
def bands(mask, min_cells):
    lab, n = label_cc(mask)
    cnt = np.bincount(lab.ravel())
    out_ = []
    for i in range(1, n + 1):
        if cnt[i] < min_cells:
            continue
        ys, xs = np.nonzero(lab == i) if cnt[i] < 4000 else np.nonzero(lab == i)
        ext = extent(ys, xs)
        # drop across: height range in a 7x7 window around the band's cells (sampled)
        sel = np.random.default_rng(1).choice(len(ys), size=min(len(ys), 300), replace=False)
        drops = []
        for k in sel:
            y, x = ys[k], xs[k]
            win = h[max(y - 3, 0):y + 4, max(x - 3, 0):x + 4]
            drops.append(float(win.max() - win.min()))
        out_.append({"cells": int(cnt[i]), "extent_e": round(ext), "area_len_e": round(cnt[i] * S / max(1.0, 2.0)), "drop_med_e": round(float(np.median(drops))),
                     "cx": float(xs.mean() * S), "cz": float(ys.mean() * S)})
    return lab, sorted(out_, key=lambda b: -b["extent_e"])
_, cl = bands(cliff, 40)
_, tw = bands(land & (slope >= TANK), 80)
R["cliff_lines"] = {"count_extent_ge_500e": sum(1 for b in cl if b["extent_e"] >= 500), "count": len(cl), "top": cl[:12],
                    "total_extent_e": int(sum(b["extent_e"] for b in cl))}
R["tank_walls"] = {"count_extent_ge_500e": sum(1 for b in tw if b["extent_e"] >= 500), "count": len(tw), "top": tw[:12],
                   "total_extent_e": int(sum(b["extent_e"] for b in tw))}

# ---- terraces: contour levels where the edge is steepest
dryh = h[dry]
levels = []
scan = []
for T in np.arange(max(10.0, float(np.percentile(dryh, 5))), float(np.percentile(dryh, 99.5)), 10.0):
    up = h >= T
    edge = up & ~(np.roll(up, 1, 0) & np.roll(up, -1, 0) & np.roll(up, 1, 1) & np.roll(up, -1, 1))
    edge[0, :] = edge[-1, :] = edge[:, 0] = edge[:, -1] = False
    n_e = int(edge.sum())
    if n_e * S < 3000:
        continue
    st = float((slope[edge] >= TANK).mean())
    scan.append((float(T), st, n_e))
for i, (T, st, n_e) in enumerate(scan):
    nbr = [s for (t, s, _) in scan if abs(t - T) <= 40 and t != T]
    if st >= 0.35 and all(st >= s for s in nbr):
        levels.append((T, st))
levels = sorted(levels, key=lambda l: -l[1])[:3]
levels = sorted(levels)
R["terrace_scan_top"] = [(round(t), round(s * 100)) for t, s, _ in sorted(scan, key=lambda z: -z[1])[:8]]

def ring_floor(lab_mask):
    # median height of land 150-450 e outside the plateau
    big = lab_mask.copy()
    for _ in range(int(450 / S)):
        big = big | np.roll(big, 1, 0) | np.roll(big, -1, 0) | np.roll(big, 1, 1) | np.roll(big, -1, 1)
    near = lab_mask.copy()
    for _ in range(int(150 / S)):
        near = near | np.roll(near, 1, 0) | np.roll(near, -1, 0) | np.roll(near, 1, 1) | np.roll(near, -1, 1)
    ringm = big & ~near & land
    return float(np.median(h[ringm])) if ringm.any() else float("nan")

plateaus = []
ways_all = []
for T, st in levels:
    up = h >= T
    lab, n = label_cc(up)
    cnt = np.bincount(lab.ravel())
    for i in range(1, n + 1):
        if cnt[i] * S * S < 0.004 * size_x * size_z:   # at least 0.4% of the map
            continue
        P = lab == i
        edge = P & ~(np.roll(P, 1, 0) & np.roll(P, -1, 0) & np.roll(P, 1, 1) & np.roll(P, -1, 1))
        edge[0, :] = edge[-1, :] = edge[:, 0] = edge[:, -1] = False
        if edge.sum() < 20:
            continue
        # a way up: edge cells a tank (slope < 27) or a bot (27-54) can cross, measured on the fall line a bit below the edge too
        sl = np.maximum(slope, np.maximum(np.roll(slope, 2, 0), np.roll(slope, -2, 0)))
        sl = np.maximum(sl, np.maximum(np.roll(slope, 2, 1), np.roll(slope, -2, 1)))
        tk = edge & (sl < TANK) & land
        bo = edge & (sl >= TANK) & (sl < BOT) & land
        cf = edge & (sl >= BOT)
        wl, wn = label_cc(tk)
        ways = []
        for j in range(1, wn + 1):
            ys, xs = np.nonzero(wl == j)
            wid = max(extent(ys, xs), len(ys) * S * 0.9)
            if wid < 48:      # narrower than a 3-square tank
                continue
            # grade: mean slope of tank-ok ground within 120 e below the edge cells
            gr = []
            for y, x in zip(ys[::3], xs[::3]):
                win = slope[max(y - 15, 0):y + 16, max(x - 15, 0):x + 16]
                hw = h[max(y - 15, 0):y + 16, max(x - 15, 0):x + 16]
                okm = (win < TANK) & (hw < T) & (hw > T - 120)
                if okm.any():
                    gr.append(float(np.median(win[okm])))
            ways.append({"w_e": round(wid), "grade_deg": round(float(np.median(gr)), 1) if gr else None, "x": float(xs.mean() * S), "z": float(ys.mean() * S)})
        bl, bn = label_cc(bo)
        bways = 0
        for j in range(1, bn + 1):
            if (bl == j).sum() * S >= 32:
                bways += 1
        per = float(edge.sum()) * S
        ys, xs = np.nonzero(P)
        top = h[P]
        floor = ring_floor(P)
        # spacing: longest run of edge with no tank way, approximated by the edge length / ways and the largest gap between way centres along the edge
        ways.sort(key=lambda w: -w["w_e"])
        gaps = None
        if len(ways) >= 2:
            ang = sorted(math.atan2(w["z"] - ys.mean() * S, w["x"] - xs.mean() * S) for w in ways)
            dif = [b - a for a, b in zip(ang, ang[1:])] + [ang[0] + 2 * math.pi - ang[-1]]
            gaps = [round(d / (2 * math.pi) * per) for d in sorted(dif, reverse=True)]
        plateaus.append({"level_e": round(T), "edge_steep_pct": round(st * 100), "area_e2": int(cnt[i] * S * S), "area_pct": round(cnt[i] * S * S / (size_x * size_z) * 100, 1),
                         "top_med_e": round(float(np.median(top))), "top_max_e": round(float(top.max())), "floor_e": round(floor),
                         "rise_e": round(float(np.median(top)) - floor), "perimeter_e": round(per),
                         "edge_tank_pct": round(float(tk.sum() / edge.sum()) * 100), "edge_botonly_pct": round(float(bo.sum() / edge.sum()) * 100),
                         "edge_cliff_pct": round(float(cf.sum() / edge.sum()) * 100), "tank_ways": len(ways), "bot_only_ways": bways,
                         "ways": ways[:12], "perimeter_per_tank_way_e": round(per / len(ways)) if ways else None,
                         "gaps_e_desc": gaps[:5] if gaps else None, "cx": float(xs.mean() * S), "cz": float(ys.mean() * S), "mask_level": round(T)})
        ways_all += [dict(w, level=round(T)) for w in ways]
R["terrace_levels"] = [(round(t), round(s * 100)) for t, s in levels]
R["plateaus"] = plateaus
allw = [w["w_e"] for w in ways_all]
allg = [w["grade_deg"] for w in ways_all if w["grade_deg"] is not None]
R["ways_summary"] = {"tank_ways": len(allw), "width_e_p10_med_p90": [round(float(np.percentile(allw, q))) for q in (10, 50, 90)] if allw else None,
                     "grade_deg_p10_med_p90": [round(float(np.percentile(allg, q)), 1) for q in (10, 50, 90)] if allg else None}

# ---- raised positions: hill tops (local max over 400 e radius, rise >= 60 e over the 1200 e floor), access and view
step = 4                      # 32 e grid for the coarse work
hc = h[::step, ::step]; Hc, Wc = hc.shape
r1 = int(400 / (S * step)); r2 = int(1200 / (S * step))
peaks = []
for y in range(Hc):
    for x in range(Wc):
        v = hc[y, x]
        if v <= 0 or y < 3 or x < 3 or y >= Hc - 3 or x >= Wc - 3:   # skip the map border (edge cut, not a top)
            continue
        win = hc[max(y - r1, 0):y + r1 + 1, max(x - r1, 0):x + r1 + 1]
        if v < win.max() or (v >= hmax - 0.5 and (win >= v - 0.5).mean() > 0.3):   # a flat summit clipped at the map's max height: keep one point
            if v < win.max():
                continue
        if v < win.max():
            continue
        big = hc[max(y - r2, 0):y + r2 + 1, max(x - r2, 0):x + r2 + 1]
        fl = float(np.percentile(big[big > -FORD] if (big > -FORD).any() else big, 10))
        if v - fl >= 60:
            peaks.append((float(v), y, x, fl))
peaks.sort(reverse=True)
sel = []
for p in peaks:
    if all(math.hypot((p[1] - q[1]), (p[2] - q[2])) * S * step > 800 for q in sel):
        sel.append(p)
sel = sel[:10]
# reachability from the low ground for tank and bot (BFS on the 8 e grid, from all cells near the median land height)
def reach(okmask):
    seed = okmask & (np.abs(h - np.median(h[dry])) < 15)
    labl, nn = label_cc(okmask)
    cntl = np.bincount(labl.ravel())
    seedlabs = set(np.unique(labl[seed]).tolist()) - {0}
    # the main ground = the largest seeded component(s) covering most of the seed
    keep = [l for l in seedlabs if cntl[l] > 0.02 * okmask.size]
    return np.isin(labl, keep)
reach_t = reach(tankok); reach_b = reach(botok)
R["reachable_from_main_ground_pct_of_dry"] = {"tank": round(float((reach_t & dry).sum() / dry.sum()) * 100, 1), "bot": round(float((reach_b & dry).sum() / dry.sum()) * 100, 1)}
eye = 5.0                                         # elmos (~1.7 m at ring-fit for a 12 km map)
def viewshed(y8, x8, h0):
    dists = []
    vis = 0; tot = 0
    for a in range(36):
        ang = a * math.pi / 18; dx, dz = math.cos(ang), math.sin(ang)
        maxt = -1e9; last = 0.0
        for d in np.arange(32, 8000, 32):
            xx = x8 + dx * d / S; yy = y8 + dz * d / S
            if not (0 <= xx < W - 1 and 0 <= yy < H - 1):
                break
            hh = h[int(yy), int(xx)]
            t = (max(hh, 0.0) + eye - h0) / d
            tot += 1
            if t >= maxt:
                last = d; vis += 1
            maxt = max(maxt, (max(hh, 0.0) - h0) / d)
        dists.append(last)
    return float(np.median(dists)), float(np.percentile(dists, 90)), vis / max(tot, 1)
tops = []
for v, y, x, fl in sel:
    y8, x8 = y * step, x * step
    acc = "tank" if reach_t[y8, x8] else ("bot only" if reach_b[y8, x8] else "none (air / all-terrain)")
    med, p90, frac = viewshed(y8, x8, v + eye)
    # exposure: share of 36 directions where a ground target 1,500 e out sees the top
    tops.append({"x": round(x8 * S), "z": round(y8 * S), "top_e": round(v), "rise_e": round(v - fl), "access": acc,
                 "sight_med_e": round(med), "sight_p90_e": round(p90), "vis_share": round(frac * 100)})
R["tops"] = tops

# ---- layers: share of tank ground (in 256 e blocks) with two+ levels separated by steep ground
blk = int(256 / S)
two = three = tot = 0
for by in range(0, H - blk, blk):
    for bx in range(0, W - blk, blk):
        t = tankok[by:by + blk, bx:bx + blk]
        if t.mean() < 0.3:
            continue
        tot += 1
        hh = h[by:by + blk, bx:bx + blk][t]
        spread = float(np.percentile(hh, 95) - np.percentile(hh, 5))
        steep = (land[by:by + blk, bx:bx + blk] & (slope[by:by + blk, bx:bx + blk] >= TANK)).mean()
        if spread >= 40 and steep >= 0.03:
            two += 1
            if spread >= 100:
                three += 1
R["layers"] = {"blocks_256e_fight": tot, "two_plus_pct": round(two / max(tot, 1) * 100), "three_plus_pct": round(three / max(tot, 1) * 100)}

# ---- features (SMF list): counts by type
fp = feat
nft, nf = struct.unpack("<ii", raw[fp:fp + 8]); fp += 8
names = []
for _ in range(nft):
    e = raw.index(b"\0", fp); names.append(raw[fp:e].decode("latin-1")); fp = e + 1
fc = collections.Counter()
for k in range(nf):
    t, x, y, z, rot, rs = struct.unpack("<ifffff", raw[fp:fp + 24]); fp += 24
    fc[names[t]] += 1
R["smf_features"] = dict(fc.most_common(20)); R["smf_feature_total"] = nf

json.dump(R, open(os.path.join(out, f"ms3_{label}.json"), "w"), indent=1)

# ---- sketch: own drawing from the measured classes
sc = 2 if W <= 1100 else 1
img = np.zeros((H, W, 3), np.uint8)
img[:] = (222, 205, 160)                              # tank ground
img[botonly] = (196, 150, 90)                         # bot-only
img[cliff] = (110, 70, 50)                            # cliff
img[(h <= 0) & land] = (150, 190, 205)                # fordable water
img[~land] = (70, 110, 160)                           # deep water
shade = np.clip((h - h[dry].min()) / (h.max() - h[dry].min() + 1e-3), 0, 1)
img = (img * (0.75 + 0.25 * shade[..., None])).astype(np.uint8)
im = Image.fromarray(img).convert("RGB")
if sc > 1:
    im = im.resize((W * sc, H * sc), Image.NEAREST)
im = im.resize((1100, int(1100 * H / W)), Image.BILINEAR)
k = 1100 / size_x
d = ImageDraw.Draw(im)
for T, st in levels:
    up = h >= T
    edge = up & ~(np.roll(up, 1, 0) & np.roll(up, -1, 0) & np.roll(up, 1, 1) & np.roll(up, -1, 1))
    ys, xs = np.nonzero(edge)
    for y, x in zip(ys[::2], xs[::2]):
        d.point((x * S * k, y * S * k), fill=(40, 40, 40))
for w in ways_all:
    r = max(3, min(9, w["w_e"] * k / 2))
    d.ellipse([w["x"] * k - r, w["z"] * k - r, w["x"] * k + r, w["z"] * k + r], outline=(0, 120, 0), width=3)
for i, t in enumerate(tops):
    x, z = t["x"] * k, t["z"] * k
    d.polygon([(x, z - 9), (x - 8, z + 6), (x + 8, z + 6)], fill=(200, 30, 30) if t["access"] == "tank" else ((230, 140, 0) if t["access"] == "bot only" else (90, 0, 120)))
    d.text((x + 9, z - 6), "T%d %de" % (i + 1, t["rise_e"]), fill=(0, 0, 0))
d.rectangle([0, 0, 1100, 30], fill=(255, 255, 255))
d.text((6, 4), "%s (own sketch from the heightmap). Sand: tank ground (<27 deg)  tan: bots only (27-54)  brown: cliff (>=54)  blue: water (dark = deeper than 20 e)" % label, fill=(0, 0, 0))
d.text((6, 17), "dark dotted lines: terrace edges at %s e   green rings: tank ways up (size ~ width)   triangles: hill tops T1.. (red tank / orange bot-only / purple no ground access)" % ", ".join(str(round(t)) for t, _ in levels), fill=(0, 0, 0))
im.save(os.path.join(out, f"sketch3_{label}.png"))
print(json.dumps({k: R[k] for k in ("map", "size_e", "share", "land_share_of_dry", "terrace_levels", "ways_summary", "layers", "reachable_from_main_ground_pct_of_dry")}, indent=None))
