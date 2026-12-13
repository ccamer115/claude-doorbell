"""R1 WHOLE-RING routes v2 (Costa 19:16Z one pass; Claude1 terrain review 19:19Z). Base = pocket E router (CRV17C/R1/E/scripts/pocket_e.py). Fiction: a video game.
Usage: python3 -I ring_v2.py <ring.pkl> <tree> <outdir>"""
import json, math, os, pickle, sys
import numpy as np
from scipy import ndimage as ndi
from skimage.graph import MCP_Geometric
pkl, tree, outd = sys.argv[1:4]
d = pickle.load(open(pkl, 'rb'))
H2, occ2, slope2 = d['H2'], d['occ2'], d['slope2']
B = 2600.0
# 4 m working grid
H = H2[::2, ::2].astype(np.float64); OCC = ndi.maximum_filter(occ2, size=2)[::2, ::2]; n = H.shape[0]; S = 4.0
gz, gx = np.gradient(H, S); SL = np.degrees(np.arctan(np.hypot(gx, gz)))
def ij(x, z): return int(round((z + B) / S)), int(round((x + B) / S))
def xz(i, j): return -B + j * S, -B + i * S
dm = json.load(open(tree + '/data/v68/ridgefix/desert_map.json')); pois = dm['pois']
cp = json.load(open(tree + '/data/v68/ridgefix/cover_plan.json'))
props = json.load(open(tree + '/data/v68/ridgefix/props.json'))['props']
# --- clearances
# tor T5 as moved by X1 (CRV17C/X1/README.md): (528, -1133), ~18 m footprint -> solid for every route
_ii, _jj = np.mgrid[0:n, 0:n]; OCC = OCC | (np.hypot(-B + _jj * S - 528.0, -B + _ii * S + 1133.0) <= 20.0)
veh_block = (SL >= 22) | OCC
foot_block = (SL >= 38) | OCC
# v3: clearances from the game's real 2 m nav grids (Y1 ring_gates method: sampler-triangle slope over the class limit, or a nav prop + 0.5 m,
# is closed; wraith 22 deg for every vehicle lane, soldier 38 deg for foot), min-pooled onto this 4 m grid. Built by realw.py (incl. T5 at its X1 spot).
_rw = np.load(os.path.join(os.path.dirname(os.path.abspath(sys.argv[0])), 'realw', 'clr2.npz'))
_o = int((float(_rw['half']) - B - 2.0) / 2.0)
def _pool(a2): a2 = a2[_o:_o + 2 * n, _o:_o + 2 * n]; return np.minimum(np.minimum(a2[0::2, 0::2], a2[1::2, 0::2]), np.minimum(a2[0::2, 1::2], a2[1::2, 1::2])).astype(np.float64)
clr_v = _pool(_rw['wraith']); clr_f = _pool(_rw['soldier'])
# v3.1: T5 (528, -1133) keep-out for lanes: centreline >= 128 m from its centre = 18 m tor + 80 m + 30 m lane half; clearance counts from a 114 m disc
_ti, _tj = np.mgrid[0:n, 0:n]; _dT5 = np.hypot(-B + _tj * S - 528.0, -B + _ti * S + 1133.0)
clr_v = np.minimum(clr_v, np.maximum(0.0, _dT5 - 114.0))
# pads are kept as they are: no route inside a pad except its end point
padmask = np.zeros_like(OCC)
I, J = np.mgrid[0:n, 0:n]; X = -B + J * S; Z = -B + I * S
for k, p in pois.items():
    if p.get('pad_m', 0) and abs(p['x']) < B and abs(p['z']) < B:
        padmask |= np.hypot(X - p['x'], Z - p['z']) < p['pad_m']
# ground shape: height over the 300 m-window floor (valleys low, crests high), cover distance (rocks/steep)
Hmin = ndi.minimum_filter(H, size=75); Hmean = ndi.uniform_filter(H, size=75)
above = H - Hmean
rockmask = np.zeros_like(OCC)
for p in props:
    if p['kind'] in ('rock', 'cover_boulder', 'talus', 'fallen_block') and p['dim'][1] >= 1.3 and abs(p['x']) < B and abs(p['z']) < B:
        i, j = ij(p['x'], p['z']); rockmask[i, j] = True
dcover = ndi.distance_transform_edt(~(rockmask | (SL >= 30))) * S
INF = 1e9
def cost_vehicle(kind):
    c = np.ones_like(H)
    c += 0.03 * np.clip(SL, 0, 22)                    # climbing costs a little
    if kind == 'safer':
        c += 0.25 * np.clip(above, 0, 25) + 2.5 * np.clip((dcover - 15.0) / 45.0, 0, 1)   # keep low (valley floors, benches) and near cover
    c[(clr_v < 15.0)] = INF                             # lane >= 30 m (radius 15) ; the pinch may go to 28 m (radius 14) below
    c[(clr_v >= 14.0) & (clr_v < 15.0)] = 6.0          # a pinch: allowed, costly
    c[padmask] = INF
    return c
def cost_foot():
    c = np.ones_like(H)
    c += 0.02 * np.clip(SL, 0, 38) + 0.08 * np.clip(above, 0, 25) + 1.0 * np.clip((dcover - 8.0) / 30.0, 0, 1)
    c[clr_f < 1.5] = INF                                # 3 m clear strip at least
    c[padmask] = INF
    return c
def pad_edge(name, toward, extra=4.0):
    p = pois[name]; dx, dz = toward[0] - p['x'], toward[1] - p['z']; L = math.hypot(dx, dz)
    r = p['pad_m'] + extra
    return (p['x'] + dx / L * r, p['z'] + dz / L * r)
def nearest_ok(pt, c):
    i0, j0 = ij(*pt)
    best = None
    for di in range(-15, 16):
        for dj in range(-15, 16):
            i, j = i0 + di, j0 + dj
            if c[i, j] < INF and (best is None or di * di + dj * dj < best[0]): best = (di * di + dj * dj, i, j)
    return best[1], best[2]
def route(c, a, b, via=None):
    pts = [a] + ([via] if via else []) + [b]
    path = []
    for k in range(len(pts) - 1):
        m = MCP_Geometric(c, fully_connected=True)
        s = nearest_ok(pts[k], c); e = nearest_ok(pts[k + 1], c)
        m.find_costs([s], [e]); p = m.traceback(e)
        path += p if not path else p[1:]
    return path
def simplify(path, tol=6.0):
    P = np.array([xz(i, j) for i, j in path])
    keep = [0]
    def rdp(a, b):
        if b <= a + 1: return
        A, Bp = P[a], P[b]; v = Bp - A; L = np.hypot(*v) or 1.0
        W_ = P[a + 1:b] - A; dist = np.abs(v[0] * W_[:, 1] - v[1] * W_[:, 0]) / L
        k = int(np.argmax(dist))
        if dist[k] > tol: rdp(a, a + 1 + k); keep.append(a + 1 + k); rdp(a + 1 + k, b)
    rdp(0, len(P) - 1); keep.append(len(P) - 1)
    return P[sorted(set(keep))], P
# --- callout landmarks: POIs, hulks, terrain highs, big rock clusters (cliff/outcrop >= 5.5 m tall, merged 60 m)
calls = []
for k, p in pois.items():
    if abs(p['x']) < B and abs(p['z']) < B: calls.append({'name': k.replace('_', ' ').title() if k != 'firebase_anvil' else 'Anvil wall', 'x': p['x'], 'z': p['z'], 'kind': 'poi'})
for h in cp['layers']['hulk']: calls.append({'name': h['name'], 'x': h['x'], 'z': h['z'], 'kind': 'hulk'})
big = [p for p in props if p['kind'] == 'rock' and p['dim'][1] >= 5.5]
cl = []
for p in big:
    for c in cl:
        if math.hypot(c['x'] - p['x'], c['z'] - p['z']) < 60: c['n'] += 1; c['h'] = max(c['h'], p['dim'][1]); c['mesh'].add(p['mesh']); break
    else: cl.append({'x': p['x'], 'z': p['z'], 'n': 1, 'h': p['dim'][1], 'mesh': {p['mesh']}})
NAMES = {'dfb_rock_cliff_brow_R1': 'Brow', 'dfb_rock_cliff_flute_R1': 'Flutes', 'dfb_rock_cliff_ramp_R1': 'Ramp Rock', 'dfb_rock_outcrop_stair_R1': 'Stairs', 'dfb_rock_outcrop_saddle_R1': 'Saddle'}
for c in cl:
    m = sorted(c['mesh'])[0]
    calls.append({'name': '%s (%.0f,%.0f)' % (NAMES.get(m, 'Rocks'), c['x'], c['z']), 'x': c['x'], 'z': c['z'], 'kind': 'rock %d pcs %.0f m' % (c['n'], c['h'])})
H8 = H2[::4, ::4]; mx = ndi.maximum_filter(H8, size=51); mn = ndi.minimum_filter(H8, size=51)
kn = []
for p in sorted(np.argwhere((H8 == mx) & (H8 - mn >= 12)).tolist(), key=lambda q: -H8[q[0], q[1]]):
    x, z = -B + p[1] * 8, -B + p[0] * 8
    if any(math.hypot(x - a, z - b) < 200 for a, b in kn): continue
    if math.hypot(x, z) < 330: continue   # Anvil's own pad
    kn.append((x, z))
    calls.append({'name': 'Knoll %.0f m (%.0f,%.0f)' % (H8[p[0], p[1]] - mn[p[0], p[1]], x, z), 'x': x, 'z': z, 'kind': 'terrain high'})
def bend(c, a, b, straight, want, side_pref=None, offs=(0.12, 0.16, 0.2, 0.25, 0.3, 0.35, 0.4, 0.45)):
    """the first waypoint (lowest ground at that offset, either side) that makes the route at least `want` long"""
    mid = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2); vx, vz = -(b[1] - a[1]) / straight, (b[0] - a[0]) / straight
    for off in offs:
        cand = []
        for sgn in ((side_pref,) if side_pref else (-1, 1)):
            for along in (-0.15, 0.0, 0.15):
                q = (mid[0] + vx * sgn * off * straight + (b[0] - a[0]) * along, mid[1] + vz * sgn * off * straight + (b[1] - a[1]) * along); i, j = ij(*q)
                if not (0 <= i < n and 0 <= j < n) or c[i, j] >= INF: continue
                cand.append((H[i, j] - Hmean[i, j] + 0.02 * dcover[i, j], q, sgn))
        for sc, q, sgn in sorted(cand, key=lambda t: t[0]):
            p = route(c, a, b, via=q); L = path_len(p)
            if L >= want and not doubles_back(p): return p, q, sgn
    return None, None, None
def doubles_back(p):
    P = np.array([xz(i, j) for i, j in p])[::3]; s_ = np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]
    from scipy.spatial import cKDTree
    t = cKDTree(P)
    for k, q in enumerate(P):
        for m in t.query_ball_point(q, 40.0):
            if abs(s_[m] - s_[k]) > 250: return True
    return False
def path_len(p):
    P = np.array([xz(i, j) for i, j in p]); return float(np.hypot(*np.diff(P, axis=0).T).sum())
import time
