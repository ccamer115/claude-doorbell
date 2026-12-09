import sys, json; sys.path.insert(0, '/home/user/w/shell/add2'); sys.path.insert(0, '/home/user/w/shell/pods')
from vox import *; from lines import *
from halfcut import minus
G = dict(np.load('/tmp/g8r.npz')); g = G['g']; F = g[G['forb']]; A = g[G['air']]
P8 = np.array(COL['parts'][8], float); P4 = np.array(COL['parts'][4], float)
in4 = inside(F, P4, 0.03)   # forbidden voxels part 4 covers (3 cm)
def notch(xr, top_off=0.0, z0=-2.76, z1=8.76):
    return [((1, 0, 0), xr), ((-1, 0, 0), xr), ((0, 0.997, -0.08), 4.152 + top_off), ((0, 0, -1), -z0), ((0, 0, 1), z1)]
def inN(X, N):
    m = np.ones(len(X), bool)
    for a, b in N: m &= X @ np.array(a, float) <= b
    return m
d = json.load(open('/home/user/w/shell/add1/so_plate_68.json'))
parts = [np.array(p, float) for p in COL['parts']]
for xr in [float(a) for a in sys.argv[1:]]:
    N = notch(xr); m8 = inside(F, P8, 1e-6) & inN(F, N)
    bad = m8 & ~in4
    pcs = minus(P8, N)
    EQ = eqs([q for i, q in enumerate(parts) if i != 8] + pcs); idx = [i for i in range(len(parts)) if i != 8] + ['8.%d' % k for k in range(len(pcs))]
    early = []; who = {}
    for L in d['up']:
        o = np.array(L['from']); dd = np.array(L['dir']); h = np.array(L['hit'])
        t, k = first_hit(o, dd, EQ); early.append(np.linalg.norm(h - o) - t); who[idx[k]] = who.get(idx[k], 0) + 1
    e = np.array(early)
    am = inside(A, P8, 1e-6) & inN(A, N)
    print('xr %.2f: forbidden voxels in the notch not covered by part 4: %d (at %s); air removed %.2f m3; pieces %d; up lines early >5cm %d, max %.2f m, by %s'
          % (xr, bad.sum(), (F[bad][:3].round(2).tolist() if bad.any() else '-'), am.sum() * V**3, len(pcs), (e > 0.05).sum(), e.max(), who))
def samples(T, lo, hi, step=0.0004):
    rng = np.random.default_rng(1); pts = []; ids = []
    for i, t in enumerate(T):
        if (t.max(0) < lo).any() or (t.min(0) > hi).any(): continue
        a = np.linalg.norm(np.cross(t[1] - t[0], t[2] - t[0])) / 2; k = int(min(5000, max(3, a / step)))
        r1 = rng.random(k); r2 = rng.random(k); f = r1 + r2 > 1; r1[f] = 1 - r1[f]; r2[f] = 1 - r2[f]
        pts.append(t[0] + r1[:, None] * (t[1] - t[0]) + r2[:, None] * (t[2] - t[0])); ids.append(np.full(k, i))
    return np.concatenate(pts), np.concatenate(ids)
if __name__ == '__main__' and len(sys.argv) == 1:
    pass
