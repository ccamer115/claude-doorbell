"""Option: a 9th tor (T9) to win back F5's visibility margin after the T5 move. Same site rules as tor_place.py (W or N sector, 450-1,900 m,
flat, clear of props/POIs/landmarks 120 m, >= 60 m off foot spokes) plus >= 50 m off tank lanes, outside the salt pan pad + band, and outside
pocket B's bearings (30-90 deg). Uses ring2.py's own landmark list (ring_part2.json 'list') and the same 200 spots. Fiction: a video game.
Usage: python3 -I t9_place.py <ring.pkl> <ring_part2.json WITH the moved T5> <ALL props> <tors.json> <out tors.json>"""
import json, math, pickle, sys
import numpy as np
pkl, p2, propsf, torsf, outp = sys.argv[1:6]
d = pickle.load(open(pkl, 'rb')); H2, occ2, slope2 = d['H2'], d['occ2'], d['slope2']; froutes = d['froutes']
B = 2600.0; R = 2000.0; PAD = 300.0; E = 1.7; TOR_H = 23.0
def rc(x, z): return int(round((z + B) / 2)), int(round((x + B) / 2))
lanepts = np.concatenate([np.stack([-B + 4 * c['path'][:, 1], -B + 4 * c['path'][:, 0]], 1) for cn in d['lanes'] for c in d['lanes'][cn]['corridors']])
def lane_d(x, z): return float(np.min(np.hypot(lanepts[:, 0] - x, lanepts[:, 1] - z)))
def route_d(x, z):
    best = 1e9
    for b, ux, uz, ts in froutes:
        t = np.clip(x * ux + z * uz, ts[0], ts[-1]); best = min(best, math.hypot(x - t * ux, z - t * uz))
    return best
LM = [l for l in json.load(open(p2))['landmarks']['list'] if l.get('top') is not None]
rng = np.random.default_rng(1313); spots = []
while len(spots) < 400:
    x, z = rng.uniform(-R, R, 2)
    if not (PAD < math.hypot(x, z) <= R): continue
    i, j = rc(x, z)
    if occ2[i, j] or slope2[i, j] >= 38: continue
    spots.append((x, z))
spots = spots[:200]
def los(x, z, lx, lz, top):
    i0, j0 = rc(x, z); h0 = H2[i0, j0] + E; D = math.hypot(lx - x, lz - z)
    if D < 4: return True
    n = int(D / 2); t = np.linspace(0, 1, n)[1:-1]
    xx = x + (lx - x) * t; zz = z + (lz - z) * t
    ii = ((zz + B) / 2).round().astype(int); jj = ((xx + B) / 2).round().astype(int)
    line = h0 + (top - h0) * t; m = (D * (1 - t)) > 40
    return bool(np.all(H2[ii, jj][m] <= line[m]))
vis = np.array([sum(1 for l in LM if math.hypot(l['x'] - x, l['z'] - z) <= 1500 and los(x, z, l['x'], l['z'], l['top'])) for x, z in spots])
import collections; print('low spots by 45deg sector', collections.Counter(int((math.degrees(math.atan2(sx,-sz))%360)//45)*45 for k,(sx,sz) in enumerate(spots) if vis[k]<3)); print('model check: p10 %.1f, spots under 3: %d' % (np.percentile(vis, 10), int((vis < 3).sum())))
props = json.load(open(propsf))['props']
big = np.array([(p['x'], p['z']) for p in props if p.get('kind') != 'scatter' and max(p['dim']) >= 4.0 and 'tor' not in p])
pois = json.load(open('/home/user/w/x1/data/v68/ridgefix/desert_map.json'))['pois']
tors = json.load(open(torsf))
avoid = [(l['x'], l['z'], 120.0) for l in LM] + [(p['x'], p['z'], 120.0) for p in pois.values()]
cands = []
for x in np.arange(-1900, 1901, 40.0):
    for z in np.arange(-1900, 1901, 40.0):
        r = math.hypot(x, z); b = math.degrees(math.atan2(x, -z)) % 360
        if not (450 <= r <= 1900): continue
        if 30 <= b <= 90: continue
        i, j = rc(x, z)
        if slope2[max(0, i - 10):i + 11, max(0, j - 10):j + 11].max() >= 12: continue
        if occ2[max(0, i - 15):i + 16, max(0, j - 15):j + 16].any(): continue
        if any(math.hypot(x - ax, z - az) < ar for ax, az, ar in avoid): continue
        if math.hypot(x, z + 800) < 290: continue
        if len(big) and np.min(np.hypot(big[:, 0] - x, big[:, 1] - z)) < 30: continue
        if route_d(x, z) < 60 or lane_d(x, z) < 50: continue
        if min(math.hypot(x - t['x'], z - t['z']) for t in tors['tors']) < 250: continue
        cands.append((x, z, float(H2[i, j])))
print('candidates', len(cands))
best = None
for (x, z, g) in cands:
    if min(math.hypot(x - l['x'], z - l['z']) for l in LM) > 300: continue
    gain = sum(1 for k, (sx, sz) in enumerate(spots) if vis[k] < 3 and math.hypot(x - sx, z - sz) <= 1500 and los(sx, sz, x, z, g + TOR_H))
    if best is None or gain > best[0]: best = (gain, x, z, g)
gain, x, z, g = best
v2 = vis.copy()
for k, (sx, sz) in enumerate(spots):
    if math.hypot(x - sx, z - sz) <= 1500 and los(sx, sz, x, z, g + TOR_H): v2[k] += 1
print('T9 -> (%.0f, %.0f) bearing %.0f r %.0f ground %.1f: gain %d, spots under 3 %d -> %d, p10 %.1f -> %.1f, spoke %.0f lane %.0f'
      % (x, z, math.degrees(math.atan2(x, -z)) % 360, math.hypot(x, z), g, gain, int((vis < 3).sum()), int((v2 < 3).sum()), np.percentile(vis, 10), np.percentile(v2, 10), route_d(x, z), lane_d(x, z)))
t5 = [t for t in tors['tors'] if t['id'] == 'T5'][0]
import copy
t9 = copy.deepcopy(t5); dx, dz, dg = x - t5['x'], z - t5['z'], g - t5['ground']
for p in t9['pieces']: p['x'] = round(p['x'] + dx, 2); p['z'] = round(p['z'] + dz, 2); p['y'] = round(p['y'] + dg, 3); p['tor'] = 'T9'
t9.update({'id': 'T9', 'x': float(x), 'z': float(z), 'ground': round(g, 2), 'top': round(g + TOR_H, 2)})
tors['tors'].append(t9); tors['_comment'] += ' OPTION T9 (X1 follow-up): a 9th tor to restore the F5 visibility margin (t9_place.py).'
json.dump(tors, open(outp, 'w'), indent=1)
