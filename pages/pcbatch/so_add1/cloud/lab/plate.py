# the lowered ramp plate's shot collider: part 4 (the shut ramp, collision file) carried by the drawn RAMP mesh's rest -> open rigid motion, shrunk
import sys, json, numpy as np
sys.path.insert(0, '/home/user/w/shell/pods')
from trycut import hs_of_points, solve, ConvexHull
R0 = np.load('/home/user/w/shell/drawn_rest.npz'); R1 = np.load('/home/user/w/shell/drawn_rampopen.npz')
m = R0['names'] == 'RAMP'; assert (R1['names'] == R0['names']).all()
A = R0['tris'][m].reshape(-1, 3).astype(float); B = R1['tris'][m].reshape(-1, 3).astype(float)
ca, cb = A.mean(0), B.mean(0); H = (A - ca).T @ (B - cb); U, S, Vt = np.linalg.svd(H); D = np.diag([1, 1, np.sign(np.linalg.det(Vt.T @ U.T))])
Rm = Vt.T @ D @ U.T; t = cb - Rm @ ca
res = np.linalg.norm((A @ Rm.T + t) - B, axis=1)
print('RAMP tris %d, rigid fit residual max %.5f m, rotation %.2f deg about %s' % (m.sum(), res.max(), np.degrees(np.arccos((np.trace(Rm) - 1) / 2)), str(np.round(Vt[0], 3))))
col = json.load(open('/home/user/w/shell/lab/tree/assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json'))
P4 = np.array(col['parts'][4], float)
print('part 4 bbox', P4.min(0).round(3), P4.max(0).round(3), 'drawn RAMP rest bbox', A.min(0).round(3), A.max(0).round(3))
Q = P4 @ Rm.T + t
shrink = float(sys.argv[1]) if len(sys.argv) > 1 else 0.025
hs = [(a, b - shrink) for a, b in hs_of_points(Q)]
V = solve(hs)
print('plate (shrunk %.3f): %d points, bbox %s %s, volume %.3f m3 (part 4 %.3f); drawn RAMP open bbox %s %s' % (shrink, len(V), V.min(0).round(3), V.max(0).round(3), ConvexHull(V).volume, ConvexHull(P4).volume, B.min(0).round(3), B.max(0).round(3)))
# the drawn details part 4 leaves out (rest pose: RAMP triangles with a vertex > 1 cm outside part 4): the 18 cross cleats (4 cm) and the 2 side rails,
# each one convex group (connected triangles), carried the same way, as drawn (no shrink: they are 4-6 cm details on the plate's top)
from scipy.sparse.csgraph import connected_components
from scipy.sparse import coo_matrix
eq4 = ConvexHull(P4).equations
TR = R0['tris'][m].astype(float)
out = np.array([(tr @ eq4[:, :3].T + eq4[:, 3]).max() for tr in TR])
sel = np.where(out > 0.01)[0]; VV = TR[sel].reshape(-1, 3).round(5); u, inv = np.unique(VV, axis=0, return_inverse=True); inv = inv.reshape(-1, 3)
rows = np.concatenate([inv[:, 0], inv[:, 1], inv[:, 0]]); cols = np.concatenate([inv[:, 1], inv[:, 2], inv[:, 2]])
nf, lab = connected_components(coo_matrix((np.ones(len(rows)), (rows, cols)), shape=(len(u), len(u))), directed=False)
feats = []
for k in range(nf):
    pts = u[lab == k] @ Rm.T + t
    h = ConvexHull(pts); feats.append(np.round(pts[h.vertices], 4).tolist())
print('details: %d convex groups (cleats + rails), %d to %d points each' % (nf, min(len(f) for f in feats), max(len(f) for f in feats)))
json.dump({'R': Rm.tolist(), 't': t.tolist(), 'points': np.round(V, 4).tolist(), 'details': feats, 'shrink': shrink, 'fit_residual_max': float(res.max())}, open('plate.json', 'w'))
