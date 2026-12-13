"""CRV17C R1 pocket B (NE/E, layered rock pocket with neck): draft routes on today's heights (Rim v4 height_2m.r16).
usage: python3 -I route.py <height_2m.r16> <props.json> <desert_map.json> <out_dir>"""
import sys, json, math, os
import numpy as np
from scipy import ndimage as ndi
from skimage.graph import MCP_Geometric
HF, PROPS, DMAP, OUT = sys.argv[1:5]
raw = np.fromfile(HF, dtype='<u2').reshape(6001, 6001)
X0, X1, Z0, Z1, C = -200, 3400, -2400, 1300, 4.0
c0, c1 = int((X0 + 6000) / 2), int((X1 + 6000) / 2)
r0, r1 = int((Z0 + 6000) / 2), int((Z1 + 6000) / 2)
H = raw[r0:r1:2, c0:c1:2].astype(np.float32) * 0.005 - 50.0     # 4 m grid, row = z, col = x
nz, nx = H.shape
gz, gx = np.gradient(H, C)
SL = np.degrees(np.arctan(np.hypot(gx, gz)))
TPI = H - ndi.uniform_filter(H, size=int(250 / C))             # + = crest / exposed, - = hollow
def cell(x, z): return (int(round((z - Z0) / C)), int(round((x - X0) / C)))
def xz(r, c): return (X0 + c * C, Z0 + r * C)
def h_at(x, z):
    r, c = cell(x, z); return float(H[min(max(r, 0), nz - 1), min(max(c, 0), nx - 1)])
def s_at(x, z):
    r, c = cell(x, z); return float(SL[min(max(r, 0), nz - 1), min(max(c, 0), nx - 1)])
dm = json.load(open(DMAP)); P = dm['pois']
def pad_edge(poi, toward):
    p = P[poi]; dx, dz = toward[0] - p['x'], toward[1] - p['z']; L = math.hypot(dx, dz)
    return (p['x'] + dx / L * p['pad_m'], p['z'] + dz / L * p['pad_m'])
R = np.hypot(*np.meshgrid(X0 + C * np.arange(nx), Z0 + C * np.arange(nz)))
def cost(kind):
    if kind == 'foot':
        c = 1.0 + (SL / 14.0) ** 2; c[SL > 32] = np.inf
    else:
        c = 1.0 + (SL / 7.0) ** 2; c[SL > 15] = np.inf
    if kind == 'safe':
        c = c + 3.0 * np.clip(TPI / 6.0, 0, 3)                     # keep off the crests (seen from far)
    c[R < 292] = np.inf                                           # Anvil's pad: routes start at its edge
    return c
def path(kind, pts):
    cc = cost(kind); m = MCP_Geometric(cc); out = []
    def snap(p):
        r, c = cell(*p)
        if np.isfinite(cc[r, c]): return (r, c)
        best = None
        for dr in range(-12, 13):
            for dc in range(-12, 13):
                if np.isfinite(cc[r + dr, c + dc]) and (best is None or dr * dr + dc * dc < best[0]): best = (dr * dr + dc * dc, (r + dr, c + dc))
        print('  snap', kind, p, '->', xz(*best[1]) if best else None); return best[1]
    for a, b in zip(pts[:-1], pts[1:]):
        ca, cb = snap(a), snap(b)
        m.find_costs([ca], [cb]); tr = m.traceback(cb)
        seg = [xz(*q) for q in tr]
        out += seg if not out else seg[1:]
    out[0] = pts[0]; out[-1] = pts[-1]
    return out
def rdp(pts, eps):
    if len(pts) < 3: return pts
    a, b = np.array(pts[0]), np.array(pts[-1]); d = b - a; L = np.hypot(*d) or 1e-9
    dist = [abs(d[0] * (a[1] - p[1]) - d[1] * (a[0] - p[0])) / L for p in pts[1:-1]]
    i = int(np.argmax(dist)) + 1
    if dist[i - 1] > eps: return rdp(pts[:i + 1], eps)[:-1] + rdp(pts[i:], eps)
    return [pts[0], pts[-1]]
def chaikin(pts, n=2):
    for _ in range(n):
        q = [pts[0]]
        for a, b in zip(pts[:-1], pts[1:]):
            q += [(0.75 * a[0] + 0.25 * b[0], 0.75 * a[1] + 0.25 * b[1]), (0.25 * a[0] + 0.75 * b[0], 0.25 * a[1] + 0.75 * b[1])]
        q.append(pts[-1]); pts = q
    return pts
def length(pts): return sum(math.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(pts[:-1], pts[1:]))
def resample(pts, step):
    out = [pts[0]]; acc = 0.0
    for a, b in zip(pts[:-1], pts[1:]):
        L = math.hypot(b[0] - a[0], b[1] - a[1]); t = step - acc
        while t <= L:
            out.append((a[0] + (b[0] - a[0]) * t / L, a[1] + (b[1] - a[1]) * t / L)); t += step
        acc = (acc + L) % step
    if out[-1] != pts[-1]: out.append(pts[-1])
    return out
def clear_width(pts, slope_max, cap):
    ws = []
    s = resample(pts, 10.0)
    for i in range(1, len(s) - 1):
        dx, dz = s[i + 1][0] - s[i - 1][0], s[i + 1][1] - s[i - 1][1]; L = math.hypot(dx, dz) or 1
        nxv, nzv = -dz / L, dx / L; w = 0.0
        for sgn in (1, -1):
            k = 0.0
            while k < cap / 2 and s_at(s[i][0] + sgn * nxv * (k + 2), s[i][1] + sgn * nzv * (k + 2)) <= slope_max: k += 2.0
            w += k
        ws.append(w)
    return ws
def grade_stats(pts):
    s = resample(pts, 10.0); g = []
    for a, b in zip(s[:-1], s[1:]):
        L = math.hypot(b[0] - a[0], b[1] - a[1]) or 1; g.append(math.degrees(math.atan(abs(h_at(*b) - h_at(*a)) / L)))
    tp = [float(TPI[cell(*p)]) for p in s]
    return {'grade_max_deg': round(max(g), 1), 'grade_p90_deg': round(float(np.percentile(g, 90)), 1),
            'climb_m': round(sum(max(0, h_at(*b) - h_at(*a)) for a, b in zip(s[:-1], s[1:])), 1),
            'crest_share': round(float(np.mean([t > 6 for t in tp])), 2), 'hollow_share': round(float(np.mean([t < -3 for t in tp])), 2)}
props = [p for p in json.load(open(PROPS))['props'] if p.get('nav') and p.get('mesh') and ('outcrop' in p['mesh'] or 'cliff' in p['mesh'])]
def anchor(x, z):
    best = None
    for p in props:
        d = math.hypot(p['x'] - x, p['z'] - z)
        if d < 70 and (best is None or d < best[0]): best = (d, p)
    return best
def exposure(pts, rad=400.0, nray=36, step=8.0, eye=1.8):
    sm = resample(pts, 25.0); vis = []
    for (x, z) in sm:
        h0 = h_at(x, z) + eye; seen = 0; tot = 0
        for k in range(nray):
            a = 2 * math.pi * k / nray; ca, sa = math.cos(a), math.sin(a); maxs = -1e9
            for i in range(1, int(rad / step) + 1):
                d = i * step; hh = h_at(x + ca * d, z + sa * d)
                sl = (hh + eye - h0) / d
                if sl >= maxs: seen += 1
                maxs = max(maxs, (hh - h0) / d); tot += 1
        vis.append(seen / tot)
    return round(float(np.mean(vis)), 3)
from matplotlib.path import Path as MPath
SPEC = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'pocketB_spec.json')))
out = {'planned_features': SPEC['planned_features'], 'neck': SPEC['neck'], 'pocket': 'B', 'heights': 'Rim v4 height_2m.r16 (sha in README)', 'frame': 'x east, z south (north = -z), metres, y = ground height', 'routes': []}
for rt in SPEC['routes']:
    start = tuple(rt['start']) if 'start' in rt else None
    a = (300 * math.cos(math.radians(rt['start_bearing'])), 300 * math.sin(math.radians(rt['start_bearing'])))
    end = pad_edge(rt['to'], tuple(rt['end_toward']))
    pts = [a] + [tuple(w) for w in rt['via']] + [end]
    raw_p = path(rt['cost'], pts)
    pl = chaikin(rdp(raw_p, 3.0), 2)
    L = length(pl); S = math.hypot(end[0] - a[0], end[1] - a[1])
    cap, smax = (80, 15.0) if rt['class'] == 'vehicle' else (12, 30.0)
    ws = clear_width(pl, smax, cap)
    ps = resample(pl, 1.0)
    pin = dict(rt['pinch']); pi = min(range(len(ps)), key=lambda i: math.hypot(ps[i][0] - pin['x'], ps[i][1] - pin['z']))
    pin['at_m'] = pi; pin['off_route_m'] = round(math.hypot(ps[pi][0] - pin['x'], ps[pi][1] - pin['z']), 1)
    names = list(rt['names']); lm = []; spots = []
    for a0, a1 in ((0.0, float(pi)), (float(pi), L)):
        ns = max(1, math.ceil((a1 - a0) / 250.0))
        spots += [a0 + k * (a1 - a0) / ns for k in range(1, ns)]
        if a1 == float(pi): spots.append(float(pi))
    for d_m in spots:
        q = ps[min(int(d_m), len(ps) - 1)]
        if d_m == float(pi): nm = rt['pinch']['name']
        else:
            nm = names.pop(0) if names else 'Marker %d' % len(lm)
            if nm == rt['pinch']['name']: nm = names.pop(0) if names else 'Marker %d' % len(lm)
        an = anchor(*q); t = float(TPI[cell(*q)])
        lm.append({'at_m': round(d_m), 'name': nm, 'ground': 'crest' if t > 6 else ('hollow/floor' if t < -3 else 'flank'),
                   'x': round(q[0], 1), 'z': round(q[1], 1), 'y': round(h_at(*q), 1),
                   'build': ('existing ' + an[1]['mesh'] + ' %.0f m off the line' % an[0]) if an else 'new callout piece (rock stack from the 9 existing meshes)'})
    if not any(m['name'] == rt['pinch']['name'] for m in lm):
        print('WARN pinch not a landmark', rt['id'])
    marks = [0.0] + [m['at_m'] for m in lm] + [L]
    gaps = [b - a2 for a2, b in zip(marks[:-1], marks[1:])]
    pq = ps[pi]
    out['routes'].append({
        'id': rt['id'], 'approach': rt['approach'], 'class': rt['class'], 'risk': rt['risk'], 'from': 'firebase_anvil pad edge (r 300 m)', 'to': rt['to'] + ' pad edge',
        'planned_width_m': rt['width_m'], 'length_m': round(L, 1), 'straight_m': round(S, 1), 'ratio': round(L / S, 3),
        'terrain_clear_width_m': {'p10': round(float(np.percentile(ws, 10)), 1), 'median': round(float(np.median(ws)), 1), 'min': round(float(min(ws)), 1), 'cap': cap, 'slope_max_deg': smax},
        **grade_stats(pl), 'exposure_400m': exposure(pl),
        'crosses_planned': sorted(set(f['name'] for f in SPEC['planned_features'] for p in resample(pl, 4.0) if MPath(f['poly']).contains_point(p))),
        'pinch': {**pin, 'route_x': round(pq[0], 1), 'route_z': round(pq[1], 1), 'y': round(h_at(*pq), 1)},
        'landmarks': lm, 'landmark_gaps_m': [round(g, 0) for g in gaps],
        'polyline': [[round(p[0], 1), round(h_at(*p), 2), round(p[1], 1)] for p in rdp(pl, 1.0)]})
os.makedirs(OUT, exist_ok=True)
json.dump(out, open(os.path.join(OUT, 'routes_B.json'), 'w'), indent=1)
np.save('/tmp/r1b_H.npy', H); np.save('/tmp/r1b_TPI.npy', TPI)
for r in out['routes']:
    print('%-14s %-7s %-7s L %6.0f S %6.0f ratio %.2f width p10 %5.1f min %5.1f grade max %4.1f p90 %4.1f climb %5.0f crest %.2f hollow %.2f expo %.3f cross %s gaps %s' % (
        r['id'], r['class'], r['risk'], r['length_m'], r['straight_m'], r['ratio'], r['terrain_clear_width_m']['p10'], r['terrain_clear_width_m']['min'],
        r['grade_max_deg'], r['grade_p90_deg'], r['climb_m'], r['crest_share'], r['hollow_share'], r['exposure_400m'], r['crosses_planned'], r['landmark_gaps_m']))
