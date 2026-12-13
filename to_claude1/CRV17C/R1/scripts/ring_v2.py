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
# ======================= v2 main =======================
from scipy.ndimage import gaussian_filter1d
from scipy.spatial import cKDTree
anv = (0.0, 0.0); RA = pois['firebase_anvil']['pad_m'] + 4.0
TORS = [('T1', 662, -782), ('T2', -1459, -1182), ('T3', 820, -1022), ('T4', -541, 58), ('T5', 1018, -1182), ('T6', -1582, -941), ('T7', -1622, -660), ('T8', -1542, 1061)]
for t, x, z in TORS: calls.append({'name': 'Tor %s' % t, 'x': x, 'z': z, 'kind': 'tor (F5 ringtor_v70, OFF; T4 accepted)'})
def ring_pt(bearing):
    t = math.radians(bearing); return (round(1990.0 * math.cos(t), 1), round(1990.0 * math.sin(t), 1))
def anv_at(bearing):
    t = math.radians(bearing); return (RA * math.cos(t), RA * math.sin(t))
def bearing_of(p): return math.degrees(math.atan2(p[1], p[0])) % 360
def poi(k): return (pois[k]['x'], pois[k]['z'])
# bearings: 0 = east, 90 = south (z south). Pockets: A N 225-315, B NE 315-30, C SE 30-80, D S 80-140, E W 140-225
LINKS = [  # short Anvil-to-site links: one vehicle lane + one foot path (review item 3)
    ('A3', 'A', 'Anvil - Salt Pan', anv_at(bearing_of(poi('salt_pan'))), pad_edge('salt_pan', anv), 'Pan Gate'),
    ('E1', 'E', 'Anvil - Dry Wells', anv_at(bearing_of(poi('dry_wells'))), pad_edge('dry_wells', anv), 'Wells Gate'),
    ('E2', 'E', 'Anvil - Pelican Wreck', anv_at(bearing_of(poi('pelican_wreck'))), pad_edge('pelican_wreck', anv), 'Wreck Neck'),
]
EDGES = [  # ring-edge approaches: short risky lane + safer lane (own Anvil arrival >= 300 m away) + foot cut
    ('A1', 'A', 'Relic Alpha (NW edge) - Anvil', pad_edge('relic_alpha', anv), 'Relic Gate'),
    ('A2', 'A', 'N edge - Anvil, past Salt Pan', ring_pt(262), 'Pan Shelf Gap'),
    ('B1', 'B', 'NE edge (toward Outpost Kilo) - Anvil', ring_pt(318), 'Kilo Neck'),
    ('B2', 'B', 'E edge - Anvil', ring_pt(5), 'East Knoll Gap'),
    ('C1', 'C', 'SE edge, canyon north mouth - Anvil', ring_pt(22), 'Canyon Mouth'),   # 26-59 deg of the SE edge is canyon/plateau on the real grid (no 28 m start within 42 m); 22 deg is open (56 m)
    ('C2', 'C', 'SSE edge - Anvil', ring_pt(70), 'Stair Rocks Gap'),
    ('D1', 'D', 'S edge (toward Listening Post) - Anvil, past the south butte', ring_pt(92), 'Butte Gap'),
    ('D2', 'D', 'SSW edge (toward Ashwell) - Anvil', ring_pt(118), 'Ashwell Gap'),
    ('E4', 'E', 'SW edge - Anvil (between Dry Wells and the W approach; review item 5)', ring_pt(155), 'Hulk Row Gap'),
    ('E3', 'E', 'W edge - Anvil', (-1980.0, 120.0), 'Hamlet Gap'),
]
ARRIVE = {'C2': 30.0}            # C2 reaches Anvil from the SE, >= 300 m from the D arrivals (92 / 118 deg)
SAFERSIGN = {'C2': (-1,)}         # its safer twin arrives at 330 deg, away from D
CALLTYPE = {'A': 'pedestal rock', 'B': 'tor', 'C': 'pedestal rock', 'D': 'tor', 'E': 'hull piece'}
PINCHBY = {'A': 'rock', 'B': 'rock', 'C': 'rock', 'D': 'rock', 'E': 'wreck'}
def grid_m(p): return np.array([xz(i, j) for i, j in p], float)
def resamp(P, step):
    seg = np.hypot(*np.diff(P, axis=0).T); keep = np.r_[True, seg > 1e-6]; P = P[keep]; seg = seg[seg > 1e-6]
    s = np.r_[0, np.cumsum(seg)]; t = np.linspace(0, s[-1], max(3, int(round(s[-1] / step)) + 1))
    return np.c_[np.interp(t, s, P[:, 0]), np.interp(t, s, P[:, 1])]
def radii(P, gap=3):
    a, b, c = P[:-2 * gap], P[gap:-gap], P[2 * gap:]
    ab = np.hypot(*(b - a).T); bc = np.hypot(*(c - b).T); ca = np.hypot(*(a - c).T)
    cr = np.abs((b - a)[:, 0] * (c - a)[:, 1] - (b - a)[:, 1] * (c - a)[:, 0])
    return ab * bc * ca / np.maximum(2 * cr, 1e-9)
def clr_at(P, mode):
    cg = clr_v if mode == 'vehicle' else clr_f
    return np.array([cg[ij(x, z)] for x, z in P])
def cl_vec(Q, cg):
    i = np.clip(np.rint((Q[:, 1] + B) / S).astype(int), 0, n - 1); j = np.clip(np.rint((Q[:, 0] + B) / S).astype(int), 0, n - 1); return cg[i, j]
def lap(Q, cg, cm, iters, k):
    for it in range(iters):
        n_ = len(Q); cs = np.cumsum(np.r_[np.zeros((1, 2)), Q], axis=0)
        lo = np.clip(np.arange(n_) - k, 0, n_ - 1); hi = np.clip(np.arange(n_) + k, 0, n_ - 1)
        avg = (cs[hi + 1] - cs[lo]) / (hi - lo + 1)[:, None]
        N = Q + 0.5 * (avg - Q); N[0], N[-1] = Q[0], Q[-1]
        Q = np.where((cl_vec(N, cg) >= cm)[:, None], N, Q)
        if it % 20 == 19: Q = resamp(Q, 4.0)
    return resamp(Q, 4.0)
def smooth(path, mode):
    """grid path -> smooth polyline (4 m samples): constrained Laplacian smoothing with fixed ends. A sample only moves where it keeps
    its clearance plus a margin (lane radius 14+3 m, foot strip 1.5+1 m), so the line rounds its corners without cutting into steep ground or rocks"""
    cmin, mg, k = (14.0, 3.0, 3) if mode == 'vehicle' else (1.5, 1.0, 1)
    cg = clr_v if mode == 'vehicle' else clr_f
    RAW = resamp(grid_m(path), 2.0)
    Q = lap(resamp(grid_m(path), 4.0), cg, cmin + mg, 300, k)
    for _ in range(6):   # last resort: a sample under the true clearance goes back onto the raw line, then re-smooth at the true clearance
        bad = cl_vec(Q, cg) < cmin
        if not bad.any(): break
        bad = ndi.binary_dilation(bad, iterations=2); _, q = cKDTree(RAW).query(Q[bad]); Q[bad] = RAW[q]
        Q = lap(resamp(Q, 4.0), cg, cmin, 60, k)
    for rep in range(10):  # final: snap any sample still under clearance onto the raw line (no re-smoothing)
        bad = cl_vec(Q, cg) < cmin
        if not bad.any(): break
        _, q = cKDTree(RAW).query(Q[bad]); Q[bad] = RAW[q]; Q = resamp(Q, 2.0 if rep > 4 else 4.0)
    return Q
def foot_build(cost, a, b, Lmax):
    """foot cut: at least 1.15x straight and shorter than its vehicle lane (Lmax); the plain line first, then the smallest bend"""
    st = math.hypot(b[0] - a[0], b[1] - a[1]); lo = 1.15 * st
    p = route(cost, a, b); P = smooth(p, 'foot'); best = (abs(plen(P) - lo) + (1e4 if not lo <= plen(P) < Lmax else 0), P)
    if lo <= plen(P) < Lmax: return P
    mid = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2); vx, vz = -(b[1] - a[1]) / st, (b[0] - a[0]) / st
    for off in (0.04, 0.06, 0.08, 0.10, 0.12, 0.15, 0.18, 0.22, 0.27, 0.33, 0.4):
        for sgn in (-1, 1):
            for along in (-0.2, 0.0, 0.2):
                q = (mid[0] + vx * sgn * off * st + (b[0] - a[0]) * along, mid[1] + vz * sgn * off * st + (b[1] - a[1]) * along); i, j = ij(*q)
                if not (0 <= i < n and 0 <= j < n) or cost[i, j] >= INF: continue
                p2 = route(cost, a, b, via=q)
                if doubles_back(p2): continue
                P2 = smooth(p2, 'foot'); L2 = plen(P2); sc = abs(L2 - lo) + (1e4 if not lo <= L2 < Lmax else 0)
                if sc < best[0]: best = (sc, P2)
        if best[0] < 1e4: return best[1]
    return best[1]
def build(cost, a, b, want, mode, side_pref=None):
    """least-cost line, smoothed; if the smooth line is shorter than `want` m, bend it (the bend target grows by what smoothing takes off)"""
    st = math.hypot(b[0] - a[0], b[1] - a[1]); p = route(cost, a, b); P = smooth(p, mode); side = None
    k = 1.0
    for _ in range(4):
        if plen(P) >= want: break
        k *= max(1.01, path_len(p) / plen(P)) if plen(P) > 0 else 1.05
        p2, _, sd = bend(cost, a, b, st, want * k, side_pref=side_pref, offs=(0.08, 0.12, 0.16, 0.2, 0.25, 0.3, 0.35, 0.4, 0.45, 0.5))
        if p2 is None: break
        p, side = p2, sd; P = smooth(p, mode)
    return p, P, side
def plen(P): return float(np.hypot(*np.diff(P, axis=0).T).sum())
def near_mask(P, r):
    m = np.zeros_like(OCC)
    for x, z in P[::2]:
        i, j = ij(x, z); m[i, j] = True
    return ndi.distance_transform_edt(~m) * S < r
def shared(Pa, Pb, r=60.0):
    t = cKDTree(Pb); d, _ = t.query(Pa); return float((d < r).mean())
def first_split(Pa, Pb, r=60.0):
    t = cKDTree(Pb); d, _ = t.query(Pa); s = np.r_[0, np.cumsum(np.hypot(*np.diff(Pa, axis=0).T))]
    k = np.flatnonzero(d >= r); return (float(s[k[0]]) if len(k) else None), (float(s[k[-1]]) if len(k) else None)
def foot_cost(lane, a, b):
    c = cost_foot().copy(); dl = ndi.distance_transform_edt(~lane_mask(lane)) * S
    da = np.hypot(X - a[0], Z - a[1]); db = np.hypot(X - b[0], Z - b[1]); free = (da < 90) | (db < 90)
    c[(dl < 22) & ~free] = INF                                 # its own cut: never on the lane
    c += np.where((dl > 55) & ~free, 3.0, 0.0)                 # ...but within 20-60 m of it
    c[(dl > 90) & ~free] = INF
    c[padmask] = INF
    return c
def lane_mask(P):
    m = np.zeros_like(OCC)
    for x, z in P: m[ij(x, z)] = True
    return m
# v3 masks (terrain review 19:53Z): Salt Pan outer band (pad 250 + 40 m band + 15 m lane half) and T5 (>= 80 m lane edge: 18 m tor + 80 + 30 m lane half)
SALT = np.hypot(X - pois['salt_pan']['x'], Z - pois['salt_pan']['z']) < 305.0
T5BAND = np.hypot(X - 528.0, Z + 1133.0) < 125.0
C2WEST = (X < 250.0) & (Z > 500.0)          # C2 passes east of mass C2 and the Butte Gate
def cv(kind, band=True, extra=None):
    c = cost_vehicle(kind).copy(); c[T5BAND] = INF
    if band: c[SALT] = INF
    if extra is not None: c[extra] = INF
    return c
def arrive_gap(A_, B_):
    """ringshape's measure: distance between each lane's point nearest Anvil"""
    a_ = A_[int(np.argmin(np.hypot(A_[:, 0], A_[:, 1])))]; b_ = B_[int(np.argmin(np.hypot(B_[:, 0], B_[:, 1])))]; return float(np.hypot(*(a_ - b_)))
routes, plans = [], []
def make(aid, pocket, title, kind, mode, P, a, b, pinch_name, extra=None):
    r = {'id': '%s-%s' % (aid, kind), 'pocket': pocket, 'approach': title, 'mode': mode, 'kind': kind, 'from': [round(a[0], 1), round(a[1], 1)], 'to': [round(b[0], 1), round(b[1], 1)], '_P': P, '_pinch_name': pinch_name}
    if extra: r.update(extra)
    routes.append(r); return r
for aid, pocket, title, a, b, pname in LINKS:
    st = math.hypot(b[0] - a[0], b[1] - a[1])
    _, P, _ = build(cv('risky', band=(aid != 'A3')), a, b, 1.24 * st, 'vehicle')
    rv = make(aid, pocket, title, 'lane', 'vehicle', P, a, b, pname)
    Pf = foot_build(foot_cost(rv['_P'], a, b), a, b, plen(rv['_P']))
    make(aid, pocket, title, 'foot', 'foot', Pf, a, b, pname)
    print(aid, 'done', flush=True)
for aid, pocket, title, a, pname in EDGES:
    brg = ARRIVE.get(aid, bearing_of(a)); b = anv_at(brg); st = math.hypot(b[0] - a[0], b[1] - a[1]); ex = C2WEST if aid == 'C2' else None
    _, P, side = build(cv('risky', extra=ex), a, b, 1.22 * st, 'vehicle')
    rr = make(aid, pocket, title, 'short_risky', 'vehicle', P, a, b, pname); Lr = plen(P)
    best = None
    for ang in (60.0, 75.0, 90.0):
        for sgn in SAFERSIGN.get(aid, ((-side, side) if side else (1, -1))):
            b2 = anv_at(brg + sgn * ang); cs = cv('safer', extra=ex); st2 = math.hypot(b2[0] - a[0], b2[1] - a[1])
            near = near_mask(rr['_P'], 150.0) & (np.hypot(X - a[0], Z - a[1]) > 250); cs[near & (cs < INF)] += 4.0
            _, Ps, _ = build(cs, a, b2, 1.22 * Lr, 'vehicle')
            L2 = plen(Ps); g = arrive_gap(rr['_P'], Ps)
            ok = (L2 <= 1.95 * st2, g >= 300.0, L2 >= 1.2 * Lr)
            sc = (ok[0] and ok[1], ok[2], -L2)        # 2x cap and the 300 m arrival are hard rules
            if best is None or sc > best[0]: best = (sc, Ps, b2)
        if best[0][0] and best[0][1]: break
    best = (None, best[1], best[2])
    make(aid, pocket, title, 'safer', 'vehicle', best[1], a, best[2], pname)
    Pf = foot_build(foot_cost(rr['_P'], a, b), a, b, Lr)
    make(aid, pocket, title, 'foot', 'foot', Pf, a, b, pname)
    print(aid, 'done', flush=True)
# ---------- v3 merge (review 19:53Z (a)): wherever two routes of the same mode run within 100 m of each other for > 200 m, the later one
# takes the earlier one's line there (one shared trunk). A route left with < 300 m of its own ground is dropped and the other lane serves it.
def merge_mode(mode, order_key):
    kept = []
    for r in sorted([r for r in routes if r['mode'] == mode], key=order_key):
        P = r['_P'].copy(); s_ = np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]; own = np.ones(len(P), bool); r['merged_with'] = []
        for k in kept:
            K = k['_P']; t = cKDTree(K); d, q = t.query(P); near = d < 100.0
            if mode == 'vehicle': near &= np.hypot(P[:, 0], P[:, 1]) > 550.0     # v3.1: lanes keep their own Anvil arrivals (pairs >= 300 m apart)
            lab, nl = ndi.label(near)
            for g in range(1, nl + 1):
                idx = np.flatnonzero(lab == g)
                if s_[idx[-1]] - s_[idx[0]] <= 200.0: continue
                P[idx] = K[q[idx]]; own[idx] = False
                for e, rng in ((idx[0], range(max(0, idx[0] - 15), idx[0])), (idx[-1], range(idx[-1] + 1, min(len(P), idx[-1] + 16)))):
                    for m in rng:
                        w = 1.0 - abs(m - e) / 16.0; P[m] = (1 - w) * P[m] + w * P[e]
                r['merged_with'].append({'route': k['id'], 'from_m': round(float(s_[idx[0]])), 'to_m': round(float(s_[idx[-1]]))})
        own_len = float(np.sum(np.diff(s_)[own[1:] & own[:-1]])) if len(P) > 1 else 0.0
        r['own_m'] = round(own_len)
        islink = r['id'].split('-')[0] in [x[0] for x in LINKS]
        served = True
        if islink:   # a site link may only go if the lanes it merged into really reach both of its ends
            KK = np.vstack([next(k for k in kept if k['id'] == mm['route'])['_P'] for mm in r['merged_with']]) if r['merged_with'] else None
            served = KK is not None and all(cKDTree(KK).query(e)[0] < 120.0 for e in (r['_P'][0], r['_P'][-1]))
        if r['merged_with'] and own_len < max(300.0, 0.4 * s_[-1]) and served:
            r['dropped'] = True
            for m in r['merged_with']: next(k for k in kept if k['id'] == m['route']).setdefault('also_serves', []).append(r['id'])
            continue
        if r['merged_with']:
            cg = clr_v if mode == 'vehicle' else clr_f; cmin, k_ = (14.0, 3) if mode == 'vehicle' else (1.5, 1)
            P = lap(resamp(P, 4.0), cg, cmin, 40, k_); ORIG = resamp(r['_P'], 2.0)
            for rep in range(10):   # the blends at trunk ends may cut a corner: those samples go back onto the route's own (valid) line
                bad = cl_vec(P, cg) < cmin
                if not bad.any(): break
                bad = ndi.binary_dilation(bad, iterations=3); _, q = cKDTree(ORIG).query(P[bad]); P[bad] = ORIG[q]; P = resamp(P, 2.0 if rep > 4 else 4.0)
        r['_P'] = P; kept.append(r)
    return kept
PRI = {'short_risky': 0, 'lane': 1, 'safer': 2, 'foot': 0}
ORDER = [x[0] for x in EDGES] + [x[0] for x in LINKS]
keep_v = merge_mode('vehicle', lambda r: (PRI[r['kind']], ORDER.index(r['id'].split('-')[0])))
keep_f = merge_mode('foot', lambda r: (0 if r['id'].split('-')[0] in [x[0] for x in EDGES] else 1, ORDER.index(r['id'].split('-')[0])))
dropped = [r for r in routes if r.get('dropped')]
routes = keep_v + keep_f
print('after merge: %d routes (%d vehicle, %d foot); dropped %s' % (len(routes), len(keep_v), len(keep_f), [r['id'] for r in dropped]))
pickle.dump({'routes': routes, 'calls': calls, 'dropped': [{'id': r['id'], 'served_by': [m['route'] for m in r['merged_with']]} for r in dropped]}, open(outd + '/stage1.pkl', 'wb'))
