"""D77 drawn meshes: relief (dropped), convex-hull candidates (closed, compact, solid), triangles kept. Claude2 ADD3 9 Dec 2026."""
import sys, re, numpy as np
sys.path.insert(0, '/home/user/w/shell/add3/db')
from glbpose import *
from scipy.spatial import ConvexHull
from scipy.sparse.csgraph import connected_components
from scipy.sparse import coo_matrix
RELIEF = re.compile(r'Fastener|^Seam_|Stud|Stencil')
def comps(T):
    V = np.round(T.reshape(-1, 3), 5); u, inv = np.unique(V, axis=0, return_inverse=True); inv = inv.reshape(-1); F = inv.reshape(-1, 3)
    r = np.r_[F[:, 0], F[:, 1]]; c = np.r_[F[:, 1], F[:, 2]]
    n, lab = connected_components(coo_matrix((np.ones(len(r)), (r, c)), shape=(len(u), len(u))), directed=False)
    fl = lab[F[:, 0]]; return [np.nonzero(fl == k)[0] for k in range(n)], F
def closed(F):
    E = np.sort(np.r_[F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]], axis=1); _, cnt = np.unique(E, axis=0, return_counts=True)
    return bool((cnt == 2).all())
def vol(T): return abs(float(np.einsum('ij,ij->i', T[:, 0], np.cross(T[:, 1], T[:, 2])).sum()) / 6)
def classify(g, min_tris=24, solid=0.75, max_m=3.0, relief=RELIEF):
    out = {}
    for i in range(g.n):
        if 'mesh' not in g.j['nodes'][i]: continue
        nm = g.name[i]; T = g.mesh_tris(i)
        if relief is not None and relief.search(nm.split('__')[0]): out[i] = ('relief', [np.arange(len(T))]); continue
        cs, F = comps(T); hull_c = []; tri_c = []
        for c in cs:
            ok = False
            if len(c) >= min_tris and closed(F[c]):
                P = T[c].reshape(-1, 3)
                try:
                    h = ConvexHull(P); v = vol(T[c]); ext = P.max(0) - P.min(0)
                    ok = h.volume > 1e-9 and v / h.volume >= solid and ext.max() <= max_m
                except Exception: ok = False
            (hull_c if ok else tri_c).append(c)
        out[i] = ('mixed', tri_c, hull_c)
    return out
if __name__ == '__main__':
    g = Glb(sys.argv[1]); cl = classify(g)
    rel = sum(len(g.mesh_tris(i)) for i, v in cl.items() if v[0] == 'relief')
    tri = sum(sum(len(c) for c in v[1]) for v in cl.values() if v[0] == 'mixed'); hul = sum(sum(len(c) for c in v[2]) for v in cl.values() if v[0] == 'mixed')
    nh = sum(len(v[2]) for v in cl.values() if v[0] == 'mixed')
    print('relief tris', rel, 'kept as triangles', tri, 'as hulls', hul, 'in', nh, 'hulls')
    big = sorted(((sum(len(c) for c in v[1]), g.name[i]) for i, v in cl.items() if v[0] == 'mixed'), reverse=True)[:25]
    print(big)
