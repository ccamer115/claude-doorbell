"""Lich: candidate points aboard (clearance to the drawn model at REST, enclosed = rays in 6 axis directions meet it). Claude2 9 Dec 2026."""
import sys, numpy as np
sys.path.insert(0, '/home/user/w/shell/add3/db')
from glbpose import Glb, G, xf
from ptdist import pt_tri
g = Glb(sys.argv[1]); W = g.pose()
T = np.concatenate([xf(G @ W[i], g.mesh_tris(i)) for i in range(g.n) if 'mesh' in g.j['nodes'][i]])
def hit(o, d):
    e1 = T[:, 1] - T[:, 0]; e2 = T[:, 2] - T[:, 0]; p = np.cross(d, e2); det = (e1 * p).sum(1); ok = np.abs(det) > 1e-12
    inv = np.where(ok, 1 / np.where(ok, det, 1), 0); s = o - T[:, 0]; u = (s * p).sum(1) * inv; q = np.cross(s, e1); v = (q * d).sum(1) * inv; t = (e2 * q).sum(1) * inv
    m = ok & (u >= 0) & (v >= 0) & (u + v <= 1) & (t > 1e-6); return t[m].min() if m.any() else np.inf
C = [[x, y, z] for x in range(-15, 16, 3) for y in (15.9, 16.6) for z in range(2, 31, 2)] + [[x, y, z] for x in (-1.5, 0.0, 1.5) for y in (15.9, 16.6) for z in range(-30, 1, 3)] + \
    [[x, y, z] for x in (-3.0, -1.5, 0.0, 1.5, 3.0) for y in (17.2, 17.9) for z in (-37.0, -39.0, -41.0, -43.0, -44.5)]
C = np.array(C, float)
d = np.array([pt_tri(np.repeat(c[None], len(T), 0), T[:, 0], T[:, 1], T[:, 2]).min() for c in C])
D = np.array([[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]], float)
for c, dd in zip(C, d):
    if dd < 0.4: continue
    hs = [hit(c, u) for u in D]
    print(np.round(c, 2).tolist(), round(float(dd), 2), 'enclosed' if np.isfinite(hs).all() else 'OPEN', np.round(hs, 1).tolist())
