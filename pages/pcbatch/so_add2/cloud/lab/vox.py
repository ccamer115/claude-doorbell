# SHELLOPEN ADD2 voxel tools (Claude2, 9 Dec 2026). Fiction: a video game. Same air definition as ADD1 (pods/air.py): 5 cm voxels, a voxel is
# "near" if within 1 voxel (6-neighbour dilation) of a drawn-surface sample, "air" = not near, connected to the grid border (the outside) and inside the part.
import json, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy import ndimage
from scipy.optimize import linprog
COL = json.load(open('/home/user/w/shell/lab/tree/assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json'))
import os
V = float(os.environ.get("SO_V", "0.05"))
def tris(pose): return np.load('/home/user/w/shell/drawn_%s.npz' % pose)['tris']
def grid(T, P, pad=0.3):
    eq = ConvexHull(P).equations; lo = P.min(0) - pad; hi = P.max(0) + pad
    rng = np.random.default_rng(0); pts = []
    for t in T:
        if (t.max(0) < lo).any() or (t.min(0) > hi).any(): continue
        a = np.linalg.norm(np.cross(t[1] - t[0], t[2] - t[0])) / 2; k = int(min(20000, max(6, a / 0.0001)))
        r1 = rng.random(k); r2 = rng.random(k); f = r1 + r2 > 1; r1[f] = 1 - r1[f]; r2[f] = 1 - r2[f]
        pts.append(t[0] + r1[:, None] * (t[1] - t[0]) + r2[:, None] * (t[2] - t[0]))
    S = np.concatenate(pts); S = S[((S >= lo) & (S <= hi)).all(1)]
    shape = tuple(np.ceil((hi - lo) / V).astype(int) + 1)
    occ = np.zeros(shape, bool); ij = np.floor((S - lo) / V).astype(int); occ[ij[:, 0], ij[:, 1], ij[:, 2]] = True
    near = ndimage.binary_dilation(occ, iterations=1)
    g = np.stack(np.meshgrid(*[lo[i] + V * (np.arange(shape[i]) + 0.5) for i in range(3)], indexing='ij'), -1).reshape(-1, 3)
    inh = ((g @ eq[:, :3].T + eq[:, 3]) <= 1e-9).all(1).reshape(shape)
    free = ~near; lab, n = ndimage.label(free)
    border = set(np.unique(np.concatenate([lab[0].ravel(), lab[-1].ravel(), lab[:, 0].ravel(), lab[:, -1].ravel(), lab[:, :, 0].ravel(), lab[:, :, -1].ravel()]))) - {0}
    outside = np.isin(lab, list(border))
    air = outside & inh
    forb = inh & ~air
    return dict(lo=lo, shape=shape, g=g, air=air.ravel(), forb=forb.ravel(), inh=inh.ravel())
def inside(pts, P, tol=1e-9):
    eq = ConvexHull(P).equations; return ((pts @ eq[:, :3].T + eq[:, 3]) <= tol).all(1)
def hs_of(P):
    h = ConvexHull(P); return [(e[:3].copy(), -e[3]) for e in h.equations]
def poly(hs):   # vertices of {x: a.x <= b}
    A = np.array([a for a, b in hs], float); b = np.array([bb for a, bb in hs], float)
    n = np.linalg.norm(A, axis=1); A = A / n[:, None]; b = b / n
    res = linprog([0, 0, 0, -1], A_ub=np.hstack([A, np.ones((len(A), 1))]), b_ub=b, bounds=[(None, None)] * 3 + [(0, None)], method='highs')
    if not res.success or res.x[3] < 0.005: return None
    hi = HalfspaceIntersection(np.hstack([A, -b[:, None]]), res.x[:3]); v = hi.intersections; h = ConvexHull(v)
    return v[h.vertices]
def dirs(k=64):
    D = [np.array(v, float) for v in [(1,0,0),(0,1,0),(0,0,1)]]
    for a in (1, -1):
        D += [np.array(v, float) for v in [(1,a,0),(1,0,a),(0,1,a)]]
    for a in (1, -1):
        for b in (1, -1): D.append(np.array((1, a, b), float))
    i = np.arange(k) + 0.5; phi = np.arccos(1 - 2 * i / k); th = np.pi * (1 + 5 ** 0.5) * i
    D += list(np.stack([np.cos(th) * np.sin(phi), np.sin(th) * np.sin(phi), np.cos(phi)], 1))
    D = np.array([d / np.linalg.norm(d) for d in D]); return np.concatenate([D, -D])
CORN = np.array([[x, y, z] for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)]) * V
