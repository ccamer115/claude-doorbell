import sys, json, numpy as np
from scipy import ndimage
d = np.load(sys.argv[1]); T = d['tris']; N = d['names']
cuts = json.load(open(sys.argv[2]))['cuts']
def inside_of(P, hs, m=0.01):
    ok = np.ones(len(P), bool)
    for a, b in hs:
        a = np.array(a, float); n = np.linalg.norm(a); ok &= (P @ a) / n <= b / n - m
    return ok
rng = np.random.default_rng(1)
for name, hs in cuts.items():
    lo = np.array([-9e9] * 3); hi = -lo
    for a, b in hs:   # box bounds from axis planes
        a = np.array(a, float)
        if (np.abs(a) == 1).sum() == 1 and (a != 0).sum() == 1:
            k = int(np.nonzero(a)[0][0]);
            if a[k] > 0: hi[k] = b
            else: lo[k] = -b
    cand = np.nonzero(((T.max(1) >= lo).all(1)) & ((T.min(1) <= hi).all(1)))[0]
    pts = []; nm = []
    for i in cand:
        t = T[i]; area = np.linalg.norm(np.cross(t[1] - t[0], t[2] - t[0])) / 2
        k = int(min(4000, max(20, area / 0.0005)))
        r1 = rng.random(k); r2 = rng.random(k); f = r1 + r2 > 1; r1[f] = 1 - r1[f]; r2[f] = 1 - r2[f]
        P = t[0] + r1[:, None] * (t[1] - t[0]) + r2[:, None] * (t[2] - t[0])
        P = P[inside_of(P, hs)]
        if len(P): pts.append(P); nm += [str(N[i])] * len(P)
    if not pts: print('==', name, 'clean'); continue
    P = np.concatenate(pts); nm = np.array(nm)
    o = P.min(0) - 0.1; g = np.zeros(tuple(((P.max(0) - o) / 0.05).astype(int) + 3), bool)
    vi = ((P - o) / 0.05).astype(int); g[tuple(vi.T)] = True
    lab, n = ndimage.label(g, np.ones((3, 3, 3)))
    L = lab[tuple(vi.T)]
    print('==', name, n, 'objects')
    for k in range(1, n + 1):
        Q = P[L == k]; names = sorted(set(nm[L == k]))
        sz = Q.max(0) - Q.min(0)
        print('   %s .. %s size %s %s' % (Q.min(0).round(2), Q.max(0).round(2), sz.round(2), names))
