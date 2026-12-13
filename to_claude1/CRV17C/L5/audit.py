import json, math, sys, collections
import numpy as np
base = sys.argv[1]
P = json.load(open(base + '/props.json'))['props']
M = json.load(open(base + '/desert_map.json')); C = json.load(open(base + '/cover_plan.json'))
pois = M['pois']; routes = C['routes']
rocks = [p for p in P if p.get('nav') and p.get('mesh')]
allp = len(P)
print('## %s' % base)
print('props %d, drawn as 3D rocks (nav + mesh, the _rocks() rule) %d' % (allp, len(rocks)))
kinds = collections.Counter(p.get('kind') for p in P); print('kinds (all props):', dict(kinds))
cm = collections.Counter(p['mesh'] for p in rocks)
print('distinct meshes %d' % len(cm))
for m, n in cm.most_common(): print('  %-36s %6d  %4.1f %%' % (m, n, 100.0 * n / len(rocks)))
tot = len(rocks); top3 = sum(n for _, n in cm.most_common(3))
ent = -sum((n / tot) * math.log2(n / tot) for n in cm.values())
print('top 3 meshes = %.1f %% of rocks; mesh entropy %.2f bits (max %.2f), effective distinct meshes %.1f' % (100.0 * top3 / tot, ent, math.log2(len(cm)), 2 ** ent))
yaw = np.array([float(p['yaw']) % (2 * math.pi) for p in rocks])
h, _ = np.histogram(yaw, bins=12, range=(0, 2 * math.pi))
print('yaw: unique values %d of %d (rounded 0.0001 rad); 12-bin histogram min %d max %d (uniform = %d each)' % (len(set(np.round(yaw, 4))), tot, h.min(), h.max(), tot // 12))
print('pitch / roll: none (Transform3D(Basis(UP, yaw)) only, desert_game_node.gd _rocks / _rock_cells)')
dims = collections.defaultdict(set)
for p in rocks: dims[p['mesh']].add(tuple(p.get('dim', [])))
print('scale: none in the transform (always 1.0); distinct "dim" values per mesh: %s' % {m: len(v) for m, v in dims.items()})
xy = np.array([[float(p['x']), float(p['z'])] for p in rocks])
# nearest neighbour distances (grid hash)
cell = 50.0
grid = collections.defaultdict(list)
for i, (x, z) in enumerate(xy): grid[(int(x // cell), int(z // cell))].append(i)
nn = np.full(tot, np.inf); nn_same = np.full(tot, np.inf)
mesh_of = [p['mesh'] for p in rocks]
for i, (x, z) in enumerate(xy):
    cx, cz = int(x // cell), int(z // cell)
    for dx in (-1, 0, 1):
        for dz in (-1, 0, 1):
            for j in grid.get((cx + dx, cz + dz), []):
                if j == i: continue
                d = math.hypot(xy[j][0] - x, xy[j][1] - z)
                nn[i] = min(nn[i], d)
                if mesh_of[j] == mesh_of[i]: nn_same[i] = min(nn_same[i], d)
f = nn[np.isfinite(nn)]
print('nearest rock: median %.1f m, p10 %.1f m, p90 %.1f m; %d rocks with no rock within 50 m' % (np.median(f), np.percentile(f, 10), np.percentile(f, 90), int((~np.isfinite(nn)).sum())))
fs = nn_same[np.isfinite(nn_same)]
print('nearest SAME-mesh rock: median %.1f m, p10 %.1f m; %.1f %% have a twin of the same mesh within 10 m' % (np.median(fs), np.percentile(fs, 10), 100.0 * (nn_same < 10).sum() / tot))
# repeated local layouts: the offsets (rounded 0.5 m) to the 3 nearest neighbours with their meshes; count exact duplicate signatures
sig = collections.Counter()
for i, (x, z) in enumerate(xy):
    cx, cz = int(x // cell), int(z // cell); cand = []
    for dx in (-1, 0, 1):
        for dz in (-1, 0, 1):
            for j in grid.get((cx + dx, cz + dz), []):
                if j != i: cand.append((math.hypot(xy[j][0] - x, xy[j][1] - z), j))
    cand.sort()
    if len(cand) >= 3:
        sig[tuple([mesh_of[i]] + [(mesh_of[j], round((xy[j][0] - x) * 2) / 2, round((xy[j][1] - z) * 2) / 2) for _, j in cand[:3]])] += 1
dup = sum(n for n in sig.values() if n > 1)
print('copied clusters: %d rocks share an exact 3-neighbour layout (0.5 m) with another rock (%.2f %%): %s' % (dup, 100.0 * dup / tot, 'a stamped/tiled pattern' if dup > 0.02 * tot else 'no stamp or tile repeat'))
# periodicity: density grid 10 m over the occupied box, 2D FFT, strongest non-zero peaks
x0, z0 = xy.min(0); x1, z1 = xy.max(0); g = 10.0
nx, nz = int((x1 - x0) // g) + 1, int((z1 - z0) // g) + 1
D = np.zeros((nz, nx), np.float32)
np.add.at(D, (((xy[:, 1] - z0) // g).astype(int), ((xy[:, 0] - x0) // g).astype(int)), 1)
F = np.abs(np.fft.rfft2(D - D.mean())) ** 2
F[0, 0] = 0
fz = np.fft.fftfreq(nz, g); fx = np.fft.rfftfreq(nx, g)
idx = np.argsort(F.ravel())[::-1][:400]
peaks = []
for k in idx:
    iz, ix = divmod(k, F.shape[1]); fr = math.hypot(fz[iz], fx[ix])
    if fr > 0: peaks.append((F.ravel()[k] / F.sum(), 1.0 / fr))
short = [p for p in peaks if p[1] <= 2000]
print('density map %d x %d cells of 10 m over %.0f x %.0f m. Strongest periods (power share, period m): %s' % (nx, nz, x1 - x0, z1 - z0, ', '.join('%.4f@%.0f m' % p for p in short[:6])))
print('  power in the top 20 frequencies with a period under 2 km: %.2f %% (a tiled stamp puts most power in a few peaks; scattered clusters spread it)' % (100 * sum(p[0] for p in short[:20])))
# distance to paths: straight segments between route POIs (estimate: the real routes bend)
segs = []
for a, b in routes:
    if a in pois and b in pois:
        segs.append(((pois[a]['x'], pois[a]['z']), (pois[b]['x'], pois[b]['z'])))
def dseg(px, pz, s):
    (ax, az), (bx, bz) = s; vx, vz = bx - ax, bz - az; L = vx * vx + vz * vz
    t = 0 if L == 0 else max(0, min(1, ((px - ax) * vx + (pz - az) * vz) / L))
    return math.hypot(px - ax - t * vx, pz - az - t * vz)
dp = np.array([min(dseg(x, z, s) for s in segs) for x, z in xy]) if segs else np.array([])
if dp.size:
    print('distance to the nearest route (%d routes as STRAIGHT lines between their POIs: an ESTIMATE): median %.0f m; within 5 m %d (%.1f %%), within 20 m %d, within 50 m %d' % (len(segs), np.median(dp), (dp < 5).sum(), 100.0 * (dp < 5).sum() / tot, (dp < 20).sum(), (dp < 50).sum()))
# cluster sizes from the cover plan's boulders layer
b = C['layers'].get('boulders', [])
if b:
    sz = [len(c) for c in b]
    print('cover plan boulder clusters: %d, rocks per cluster min %d median %d max %d' % (len(sz), min(sz), int(np.median(sz)), max(sz)))
