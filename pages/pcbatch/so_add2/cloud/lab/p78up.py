import sys, json; sys.path.insert(0, '/home/user/w/shell/add2'); sys.path.insert(0, '/home/user/w/shell/pods')
from vox import *; from lines import *
from halfcut import minus
exec('def samples' + open('/home/user/w/shell/add2/p8notch.py').read().split('def samples')[1].split("if __name__")[0])
P4 = np.array(COL['parts'][4], float)
def notch(xr, z0=-2.76, z1=8.76):
    return [((1, 0, 0), xr), ((-1, 0, 0), xr), ((0, 0.997, -0.08), 4.152), ((0, 0, -1), -z0), ((0, 0, 1), z1)]
def inN(X, N):
    m = np.ones(len(X), bool)
    for a, b in N: m &= X @ np.array(a, float) <= b
    return m
T = tris('rest'); parts = [np.array(p, float) for p in COL['parts']]
d = json.load(open('/home/user/w/shell/add1/so_plate_68.json'))
S, ids = samples(T, np.array([-4, 2, -13.]), np.array([4, 10, 17.]))
def test(xr, show=True):
    N = notch(xr); new = {}
    bad = 0
    for p in (7, 8):
        m = inside(S, parts[p], 1e-6) & inN(S, N) & ~inside(S, P4, 0.03); bad += int(m.sum())
        new[p] = minus(parts[p], N) or [parts[p]]
    allp = []; idx = []
    for i, q in enumerate(parts):
        if i in new: allp += new[i]; idx += ['%d.%d' % (i, k) for k in range(len(new[i]))]
        else: allp.append(q); idx.append(str(i))
    EQ = eqs(allp); early = []; who = {}
    for L in d['up']:
        o = np.array(L['from']); dd = np.array(L['dir']); h = np.array(L['hit'])
        t, k = first_hit(o, dd, EQ); early.append(np.linalg.norm(h - o) - t); who[idx[k]] = who.get(idx[k], 0) + 1
    e = np.array(early)
    if show: print('xr %.2f: drawn samples in the notch off part 4: %d; pieces part 7 %d, part 8 %d; up lines early >5 cm %d, max %.3f m; first hit by %s' % (xr, bad, len(new[7]), len(new[8]), (e > 0.05).sum(), e.max(), who))
    return new, e
if __name__ == '__main__':
    for xr in [float(a) for a in sys.argv[1:]]: test(xr)
