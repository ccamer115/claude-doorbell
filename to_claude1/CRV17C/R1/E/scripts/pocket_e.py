"""V1 pocket E (W/SW: Pelican Wreck + Dry Wells): draft routes as polylines on today's heights (Rim v4 57fd7601 + ridgefix props).
Fiction: a video game. Draft only; nothing is built. Usage: python3 -I pocket_e.py <ring.pkl> <tree> <outdir>"""
import json, math, pickle, sys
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
veh_block = (SL >= 22) | OCC
foot_block = (SL >= 38) | OCC
clr_v = ndi.distance_transform_edt(~veh_block) * S      # m to the nearest vehicle blocker
clr_f = ndi.distance_transform_edt(~foot_block) * S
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
def measure(name, mode, kind, path, a, b):
    simp, P = simplify(path)
    seg = np.hypot(*np.diff(P, axis=0).T); L = float(seg.sum()); straight = math.hypot(b[0] - a[0], b[1] - a[1])
    s_along = np.r_[0, np.cumsum(seg)]
    idx = [ij(x, z) for x, z in P]
    cv = np.array([clr_v[i, j] for i, j in idx]); cf = np.array([clr_f[i, j] for i, j in idx])
    width = np.minimum(2 * (cv if mode == 'vehicle' else cf), 60.0 if mode == 'vehicle' else 6.0)
    inner = np.flatnonzero((s_along > 120) & (s_along < L - 120)); k = int(inner[np.argmin(width[inner])]) if len(inner) else int(np.argmin(width))
    px, pz = P[k]
    near = sorted(calls, key=lambda c: math.hypot(c['x'] - px, c['z'] - pz))[0]
    pinch = {'name': '%s %s' % (near['name'].split(' (')[0], 'Gap' if mode == 'vehicle' else 'Squeeze'), 'x': round(float(px), 1), 'z': round(float(pz), 1), 'width_m': round(float(width[k]), 1), 'at_m': round(float(s_along[k]))}
    # callouts within 150 m of the route; spacing along the route
    seen = []
    for c in calls:
        dd = np.hypot(P[:, 0] - c['x'], P[:, 1] - c['z']); q = int(np.argmin(dd))
        if dd[q] <= 120 and not (c['name'] == 'Anvil wall' and s_along[q] < L - 1) : seen.append((float(s_along[q]), c['name'], round(float(dd[q]))))
    seen.sort()
    marks = [0.0] + [s for s, _, _ in seen] + [L]
    gaps = []
    for u, v in zip(marks[:-1], marks[1:]):
        if v - u > 300:
            for t in np.arange(u + 225, v - 75, 225):
                q = int(np.searchsorted(s_along, t)); gaps.append({'at_m': round(float(t)), 'x': round(float(P[q, 0])), 'z': round(float(P[q, 1])), 'propose': 'place a callout here (rock stack, hut or wreck piece) 20-40 m off the line'})
    rise = float(np.sum(np.abs(np.diff([H[i, j] for i, j in idx]))))
    return {'id': name, 'mode': mode, 'kind': kind, 'from': a, 'to': b, 'length_m': round(L), 'straight_m': round(straight), 'ratio': round(L / straight, 2),
            'width_m': {'min': round(float(width.min()), 1), 'p10': round(float(np.percentile(width, 10)), 1), 'median': round(float(np.median(width)), 1)},
            'pinch': pinch, 'callouts': [{'at_m': round(s), 'name': nme, 'off_m': o} for s, nme, o in seen],
            'callout_gaps_over_300m': gaps, 'up_down_m': round(rise), 'polyline': [[round(float(x), 1), round(float(z), 1)] for x, z in simp]}, P
routes = []; draw = []
anv = (0.0, 0.0)
# approaches (each ends at pad edges): E1 Anvil <-> Dry Wells (SW), E2 Anvil <-> Pelican Wreck (NW), E3 the W ring edge -> Anvil through the field
APP = [
    ('E1', 'Anvil - Dry Wells', pad_edge('firebase_anvil', (pois['dry_wells']['x'], pois['dry_wells']['z'])), pad_edge('dry_wells', anv)),
    ('E2', 'Anvil - Pelican Wreck', pad_edge('firebase_anvil', (pois['pelican_wreck']['x'], pois['pelican_wreck']['z'])), pad_edge('pelican_wreck', anv)),
    ('E3', 'W ring edge - Anvil', (-1980.0, 120.0), pad_edge('firebase_anvil', (-1980.0, 120.0))),
]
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
for aid, title, a, b in APP:
    straight = math.hypot(b[0] - a[0], b[1] - a[1])
    cr, cs, cf = cost_vehicle('risky'), cost_vehicle('safer'), cost_foot()
    # short risky: the shortest drive on the ground; if it is under 1.15x, the smallest bend through the lowest ground that reaches 1.15x
    pr = route(cr, a, b); via_r = None; side = None
    if path_len(pr) < 1.15 * straight:
        p2, via_r, side = bend(cr, a, b, straight, 1.15 * straight)
        if p2 is not None: pr = p2
    Lr = path_len(pr)
    # safer: low and near cover; at least 1.25x the risky one, at most 2x straight (the other side of the risky bend first)
    ps = route(cs, a, b); via_s = None
    if path_len(ps) < 1.2 * Lr:
        p2, via_s, _ = bend(cs, a, b, straight, 1.2 * Lr, side_pref=(-side if side else None))
        if p2 is None: p2, via_s, _ = bend(cs, a, b, straight, 1.2 * Lr)
        if p2 is not None: ps = p2
    # foot: its own path (rocks and slopes to 38 deg allowed), at least 1.15x
    pf = route(cf, a, b); via_f = None
    if path_len(pf) < 1.15 * straight:
        p2, via_f, _ = bend(cf, a, b, straight, 1.15 * straight)
        if p2 is not None: pf = p2
    for kind, p, mode, via in (('short_risky', pr, 'vehicle', via_r), ('safer', ps, 'vehicle', via_s), ('foot', pf, 'foot', via_f)):
        r, P = measure('%s-%s' % (aid, kind), mode, kind, p, a, b)
        if via: r['bent_through'] = [round(via[0]), round(via[1])]
        r['approach'] = title
        routes.append(r); draw.append((r, P))
        print('%-16s %-7s len %5.0f m (%.2fx) width min %5.1f p10 %5.1f med %5.1f | pinch %s %.1f m at %d m | callouts %d, gaps>300 %d | up/down %d m' % (
            r['id'], mode, r['length_m'], r['ratio'], r['width_m']['min'], r['width_m']['p10'], r['width_m']['median'], r['pinch']['name'], r['pinch']['width_m'], r['pinch']['at_m'], len(r['callouts']), len(r['callout_gaps_over_300m']), r['up_down_m']))
json.dump({'_comment': 'V1 pocket E (W/SW: Pelican Wreck + Dry Wells) DRAFT routes on today\'s ground (Rim v4 57fd7601 heights + ridgefix props). Claude2 cloud 13 Dec 2026. Coordinates in m, x east, z south (north = -z), Anvil at 0,0. Draft only: nothing in the game reads this. Fiction: a video game.',
           'routes': routes}, open(outd + '/routes_E.json', 'w'), indent=1)
pickle.dump({'draw': [(r['id'], r['mode'], r['kind'], P, r['pinch'], r['callout_gaps_over_300m']) for r, P in draw], 'calls': calls}, open(outd + '/draw_E.pkl', 'wb'))
