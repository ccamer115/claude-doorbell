"""Merge by distance on a triangle soup (Claude2, SHELLOPEN ADD3 Lich, 9 Dec 2026; Claude1 11:18Z: weld shared vertices after decimation).
weld(F (n,3,3), eps) -> (F2, vertices moved, triangles dropped as degenerate). Vertices closer than eps join one cluster (union-find over a KD-tree's
pairs) and take its first member's position, so neighbours share bit-identical corners; triangles left with a repeated corner or ~no area go."""
import numpy as np
from scipy.spatial import cKDTree
def weld(F, eps=1e-4):
    V = F.reshape(-1, 3).astype(np.float32).astype(float); n = len(V)
    par = np.arange(n)
    def find(i):
        while par[i] != i:
            par[i] = par[par[i]]; i = par[i]
        return i
    for i, j in cKDTree(V).query_pairs(eps):
        a, b = find(i), find(j)
        if a != b: par[max(a, b)] = min(a, b)
    rep = np.array([find(i) for i in range(n)])
    moved = int((np.linalg.norm(V[rep] - V, axis=1) > 0).sum())
    W = V[rep].reshape(-1, 3, 3); R = rep.reshape(-1, 3)
    ar = np.linalg.norm(np.cross(W[:, 1] - W[:, 0], W[:, 2] - W[:, 0]), axis=1)
    keep = (R[:, 0] != R[:, 1]) & (R[:, 1] != R[:, 2]) & (R[:, 0] != R[:, 2]) & (ar > 1e-10)
    return W[keep], moved, int((~keep).sum())
