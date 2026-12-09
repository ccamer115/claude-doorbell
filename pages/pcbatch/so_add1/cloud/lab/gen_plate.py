# SHELLOPEN_V68 ADD1 plate truth (cloud lab): rifle lines whose first drawn hit is the E2's ramp plate (RAMP mesh), from shooters below, beside and
# behind it, with the ramp DOWN (drawn_rampopen) and UP (drawn_rest). Solid lines only: 4 parallel lines 5 cm off must hit the RAMP first too.
# Game frame = craft frame. Fiction: a video game. Usage: python3 -I gen_plate.py <out.json>
import sys, json, hashlib, numpy as np
def first_hits(T, O, D):
    # Moller-Trumbore, all triangles x all rays (chunked): returns (t, tri index) of the nearest hit, t = inf if none
    v0 = T[:, 0]; e1 = T[:, 1] - v0; e2 = T[:, 2] - v0
    best_t = np.full(len(O), np.inf); best_i = np.full(len(O), -1)
    for s in range(0, len(O), 64):
        o = O[s:s + 64, None, :]; d = D[s:s + 64, None, :]
        p = np.cross(d, e2[None]); det = (e1[None] * p).sum(-1)
        ok = np.abs(det) > 1e-12; inv = np.where(ok, 1.0 / np.where(ok, det, 1), 0)
        tv = o - v0[None]; u = (tv * p).sum(-1) * inv
        q = np.cross(tv, e1[None]); v = (d * q).sum(-1) * inv; t = (e2[None] * q).sum(-1) * inv
        hit = ok & (u >= 0) & (v >= 0) & (u + v <= 1) & (t > 1e-6)
        t = np.where(hit, t, np.inf); i = t.argmin(1)
        best_t[s:s + 64] = t[np.arange(len(i)), i]; best_i[s:s + 64] = np.where(np.isfinite(t[np.arange(len(i)), i]), i, -1)
    return best_t, best_i
def lines(npz, shooters, label):
    d = np.load(npz); T = d['tris'].astype(float); N = d['names']; ramp = np.where(N == 'RAMP')[0]
    tg = T[ramp].mean(1)
    O = []; D = []; P = []
    for sh in shooters:
        for k, c in enumerate(tg):
            v = c - np.array(sh); L = np.linalg.norm(v)
            O.append(sh); D.append(v / L); P.append((sh, k))
    O = np.array(O, float); D = np.array(D, float)
    t, i = first_hits(T, O, D)
    good = np.isin(i, ramp) & np.isfinite(t)
    # solidity: 4 parallel rays 5 cm off must also hit the RAMP first
    sel = np.where(good)[0]
    for off in range(4):
        a = np.cross(D[sel], np.array([0.0, 1.0, 0.0])); a /= np.maximum(np.linalg.norm(a, axis=1, keepdims=True), 1e-9)
        b = np.cross(D[sel], a)
        o2 = O[sel] + 0.05 * [a, -a, b, -b][off]
        t2, i2 = first_hits(T, o2, D[sel])
        good[sel[~np.isin(i2, ramp)]] = False
    sel = np.where(good)[0]
    # thin the set: at most 6 lines per shooter (spread over the plate)
    out = []
    for sh in shooters:
        mine = [j for j in sel if tuple(O[j]) == tuple(map(float, sh))]
        for j in mine[::max(1, len(mine) // 6)][:6]:
            hp = O[j] + D[j] * t[j]
            n = np.cross(T[i[j]][1] - T[i[j]][0], T[i[j]][2] - T[i[j]][0]); n /= np.linalg.norm(n)
            out.append({'from': np.round(O[j], 3).tolist(), 'dir': np.round(D[j], 5).tolist(), 'hit': np.round(hp, 4).tolist(), 'cos': round(float(abs(n @ D[j])), 3)})
    print('%s: %d shooters, %d candidate lines, %d hit the drawn ramp plate first (solid), kept %d' % (label, len(shooters), len(O), len(sel), len(out)))
    return out, hashlib.sha256(open(npz, 'rb').read()).hexdigest()
down_sh = [[x, y, z] for x in (-1.2, 0.0, 1.2) for z in (-1.5, 0.0, 1.5, 3.0) for y in (0.9, 1.5)] + \
          [[x, y, z] for x in (-6.0, -3.5, 3.5, 6.0) for z in (0.0, 3.0, 6.0) for y in (0.5, 1.5)] + [[x, 1.2, z] for x in (-2.0, 0.0, 2.0) for z in (11.0, 15.0)]
up_sh = [[x, y, z] for x in (-3.0, 0.0, 3.0) for z in (4.0, 8.0, 12.0, 16.0) for y in (0.9, 1.6)]
dn, sha_o = lines('/home/user/w/shell/drawn_rampopen.npz', down_sh, 'DOWN (ramp open)')
up, sha_r = lines('/home/user/w/shell/drawn_rest.npz', up_sh, 'UP (ramp shut)')
doc = ("SHELLOPEN_V68 ADD1 plate truth (Claude2, 9 Dec 2026; Claude1 03:08Z: the lowered ramp plate takes rounds like the hull). Rifle lines (craft frame) whose "
       "first drawn hit is the ramp plate (RAMP mesh), solid (4 parallel lines 5 cm off hit it first too). down: the model posed ramp-down (shooters under, "
       "beside and behind the lowered ramp); up: ramp shut (shooters below and behind the tail). 'hit' = the drawn hit point; 'cos' = |cos| to the face. "
       "Made by gen_plate.py from the posed model npz files (sha below).")
json.dump({'_doc': doc, 'model_open_npz_sha256': sha_o, 'model_rest_npz_sha256': sha_r, 'down': dn, 'up': up}, open(sys.argv[1], 'w', newline='\n'), indent=0)
