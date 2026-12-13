"""X1 follow-up: move T5 (data only) to bearing 15-25 deg, 1.2-1.5 km, >=50 m off every foot spoke and tank lane, clear of the Salt Pan pad + outer band;
optionally nudge T3 20-40 m off the old T1-T5 line. Same site tests and LOS model as F5's tor_place.py. Fiction: a video game.
Usage: python3 -I t5_place.py <ring.pkl of ALL arm> <ring_part2.json of today> <ALL props json> <tors.json> <out tors.json>"""
import json, math, pickle, sys
import numpy as np
pkl, p2, propsf, torsf, outp = sys.argv[1:6]
d = pickle.load(open(pkl, 'rb')); H2, occ2, slope2 = d['H2'], d['occ2'], d['slope2']; froutes = d['froutes']
B = 2600.0; R = 2000.0; PAD = 300.0; E = 1.7; TOR_H = 23.0
def rc(x, z): return int(round((z + B) / 2)), int(round((x + B) / 2))
lanepts = []
for cname in d['lanes']:
    for c in d['lanes'][cname]['corridors']:
        p = c['path']; lanepts.append(np.stack([-B + 4 * p[:, 1], -B + 4 * p[:, 0]], 1))
lanepts = np.concatenate(lanepts)
def lane_d(x, z): return float(np.min(np.hypot(lanepts[:, 0] - x, lanepts[:, 1] - z)))
def route_d(x, z):
    best = 1e9
    for b, ux, uz, ts in froutes:
        t = np.clip(x * ux + z * uz, ts[0], ts[-1]); best = min(best, math.hypot(x - t * ux, z - t * uz))
    return best
SALT = (0.0, -800.0); SALT_R = 250.0 + 40.0   # pad_m 250 + the 40 m outer band (ringstrip gauge's pad rule: max(pad,60)+40)
tors = json.load(open(torsf)); T = {t['id']: t for t in tors['tors']}
o2 = json.load(open(p2)); LM = [l for l in o2['landmarks']['list'] if l.get('top') is not None]
LM += [{'x': t['x'], 'z': t['z'], 'top': t['ground'] + 24.0} for t in tors['tors'] if t['id'] != 'T5']
props = json.load(open(propsf))['props']
big = np.array([(p['x'], p['z']) for p in props if p.get('kind') != 'scatter' and max(p['dim']) >= 4.0 and 'tor' not in p])
pois = json.load(open('/home/user/w/x1/data/v68/ridgefix/desert_map.json'))['pois']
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
print('spots under 3 without T5: %d' % int((vis < 3).sum()))
def site_ok(x, z, why):
    i, j = rc(x, z)
    if slope2[max(0, i - 10):i + 11, max(0, j - 10):j + 11].max() >= 12: why['slope'] += 1; return False
    if occ2[max(0, i - 15):i + 16, max(0, j - 15):j + 16].any(): why['occ'] += 1; return False
    if any(math.hypot(x - p['x'], z - p['z']) < 120 for p in pois.values()): why['poi'] += 1; return False
    if math.hypot(x - SALT[0], z - SALT[1]) < SALT_R: why['salt'] += 1; return False
    if len(big) and np.min(np.hypot(big[:, 0] - x, big[:, 1] - z)) < 30: why['rock'] += 1; return False
    if route_d(x, z) < 50: why['spoke'] += 1; return False
    if lane_d(x, z) < 50: why['lane'] += 1; return False
    return True
why = {k: 0 for k in ('slope', 'occ', 'poi', 'salt', 'rock', 'spoke', 'lane')}; best = None; n = 0
for b in np.arange(15.0, 25.01, 0.5):
    for r in np.arange(1200.0, 1500.01, 10.0):
        x = r * math.sin(math.radians(b)); z = -r * math.cos(math.radians(b)); n += 1
        if not site_ok(x, z, why): continue
        if min(math.hypot(x - t['x'], z - t['z']) for k, t in T.items() if k != 'T5') < 250: continue
        i, j = rc(x, z); g = float(H2[i, j])
        gain = sum(1 for k, (sx, sz) in enumerate(spots) if vis[k] < 3 and math.hypot(x - sx, z - sz) <= 1500 and los(sx, sz, x, z, g + TOR_H))
        key = (gain, min(route_d(x, z), lane_d(x, z)))
        if best is None or key > best[0]: best = (key, x, z, g, b, r)
print('T5 grid', n, 'rejected', why)
(gain, clr), x, z, g, b, r = best
print('T5 -> (%.1f, %.1f) bearing %.1f r %.0f ground %.2f gain %d spots, spoke %.0f m lane %.0f m salt %.0f m, nearest tor %.0f m' % (x, z, b, r, g, gain, route_d(x, z), lane_d(x, z), math.hypot(x - SALT[0], z - SALT[1]), min(math.hypot(x - t['x'], z - t['z']) for k, t in T.items() if k != 'T5')))
def move(t, nx, nz, ng):
    dx, dz, dg = nx - t['x'], nz - t['z'], ng - t['ground']
    for p in t['pieces']: p['x'] = round(p['x'] + dx, 2); p['z'] = round(p['z'] + dz, 2); p['y'] = round(p['y'] + dg, 3)
    t['x'], t['z'], t['ground'], t['top'] = round(nx, 2), round(nz, 2), round(ng, 2), round(ng + 23.0, 2)
old5 = (T['T5']['x'], T['T5']['z'])
move(T['T5'], x, z, g)
# T3 nudge: perpendicular to the OLD T1-T5 line, 20-40 m, away from the line (it already sits ~28 m off it)
a = np.array([T['T1']['x'], T['T1']['z']]); bb = np.array(old5); u = (bb - a) / np.linalg.norm(bb - a); nrm = np.array([-u[1], u[0]])
p3 = np.array([T['T3']['x'], T['T3']['z']]); off0 = float(np.dot(p3 - a, nrm)); sgn = 1.0 if off0 >= 0 else -1.0
print('T3 off the old T1-T5 line today: %.1f m' % abs(off0))
done = None
for s in (40.0, 35.0, 30.0, 25.0, 20.0):
    q = p3 + sgn * s * nrm; w = {k: 0 for k in why}
    if site_ok(float(q[0]), float(q[1]), w): done = (s, q, w); break
    print('  T3 +%.0f m refused: %s' % (s, {k: v for k, v in w.items() if v}))
if done:
    s, q, _ = done; i, j = rc(*q); move(T['T3'], float(q[0]), float(q[1]), float(H2[i, j]))
    print('T3 -> (%.1f, %.1f), %.0f m further off the old line (now %.1f m), spoke %.0f m lane %.0f m' % (q[0], q[1], s, abs(off0) + s, route_d(*q), lane_d(*q)))
else: print('T3 stays: no free ground 20-40 m off the line')
tors['_comment'] += ' X1 follow-up (13 Dec ~20:00Z, terrain-plan ruling 19:38Z): T5 moved to bearing 15-25 deg 1.2-1.5 km (t5_place.py); T3 nudged off the old T1-T5 line if free.'
json.dump(tors, open(outp, 'w'), indent=1)
