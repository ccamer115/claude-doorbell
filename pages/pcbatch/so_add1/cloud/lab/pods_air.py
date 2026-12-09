# air inside a convex shell part: voxels (5 cm) inside the part that are >= 4 cm from every drawn surface sample and connected to the outside
import sys, json, numpy as np
from scipy.spatial import ConvexHull
from scipy import ndimage
npz, colf, part = sys.argv[1], sys.argv[2], int(sys.argv[3])
d = np.load(npz); T = d['tris']
col = json.load(open(colf)); P = np.array(col['parts'][part]); eq = ConvexHull(P).equations
V = 0.05; lo = P.min(0) - 0.3; hi = P.max(0) + 0.3
rng = np.random.default_rng(0); pts = []
for t in T:
    if (t.max(0) < lo).any() or (t.min(0) > hi).any(): continue
    a = np.linalg.norm(np.cross(t[1] - t[0], t[2] - t[0])) / 2; k = int(min(20000, max(6, a / 0.0001)))
    r1 = rng.random(k); r2 = rng.random(k); f = r1 + r2 > 1; r1[f] = 1 - r1[f]; r2[f] = 1 - r2[f]
    pts.append(t[0] + r1[:, None] * (t[1] - t[0]) + r2[:, None] * (t[2] - t[0]))
S = np.concatenate(pts); S = S[((S >= lo) & (S <= hi)).all(1)]
shape = tuple(np.ceil((hi - lo) / V).astype(int) + 1)
occ = np.zeros(shape, bool); ij = np.floor((S - lo) / V).astype(int); occ[ij[:, 0], ij[:, 1], ij[:, 2]] = True
near = ndimage.binary_dilation(occ, iterations=1)   # within ~1 voxel (5 cm) of a drawn surface
g = np.stack(np.meshgrid(*[lo[i] + V * (np.arange(shape[i]) + 0.5) for i in range(3)], indexing='ij'), -1)
inh = ((g.reshape(-1, 3) @ eq[:, :3].T + eq[:, 3]) <= 0).all(1).reshape(shape)
free = ~near
lab, n = ndimage.label(free)
border = set(np.unique(np.concatenate([lab[0].ravel(), lab[-1].ravel(), lab[:, 0].ravel(), lab[:, -1].ravel(), lab[:, :, 0].ravel(), lab[:, :, -1].ravel()]))) - {0}
outside = np.isin(lab, list(border))
air = outside & inh
print('part %d: hull %.2f m3, air (connected to outside, >= 5 cm from drawn) %.2f m3, enclosed free %.2f m3' % (part, ConvexHull(P).volume, air.sum() * V**3, (free & ~outside & inh).sum() * V**3))
np.savez(sys.argv[4], air=air, lo=lo, V=V, inh=inh, near=near)
