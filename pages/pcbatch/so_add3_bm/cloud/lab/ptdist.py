"""exact point-to-triangle distance against a triangle set via a uniform grid (cell h)."""
import numpy as np
from collections import defaultdict
def pt_tri(P, A, B, C):   # P (n,3) vs one triangle each row (n,3): Ericson's closest point
    ab = B - A; ac = C - A; ap = P - A
    d1 = (ab * ap).sum(1); d2 = (ac * ap).sum(1)
    bp = P - B; d3 = (ab * bp).sum(1); d4 = (ac * bp).sum(1)
    cp = P - C; d5 = (ab * cp).sum(1); d6 = (ac * cp).sum(1)
    va = d3 * d6 - d5 * d4; vb = d5 * d2 - d1 * d6; vc = d1 * d4 - d3 * d2
    den = va + vb + vc; den = np.where(np.abs(den) < 1e-18, 1e-18, den)
    v = vb / den; w = vc / den; Q = A + ab * v[:, None] + ac * w[:, None]
    m = (d1 <= 0) & (d2 <= 0); Q[m] = A[m]
    m = (d3 >= 0) & (d4 <= d3); Q[m] = B[m]
    m = (d6 >= 0) & (d5 <= d6); Q[m] = C[m]
    m = (vc <= 0) & (d1 >= 0) & (d3 <= 0); t = d1 / np.where(np.abs(d1 - d3) < 1e-18, 1e-18, d1 - d3); Q[m] = (A + ab * t[:, None])[m]
    m = (vb <= 0) & (d2 >= 0) & (d6 <= 0); t = d2 / np.where(np.abs(d2 - d6) < 1e-18, 1e-18, d2 - d6); Q[m] = (A + ac * t[:, None])[m]
    m = (va <= 0) & ((d4 - d3) >= 0) & ((d5 - d6) >= 0); t = (d4 - d3) / np.where(np.abs((d4 - d3) + (d5 - d6)) < 1e-18, 1e-18, (d4 - d3) + (d5 - d6)); Q[m] = (B + (C - B) * t[:, None])[m]
    return np.linalg.norm(P - Q, axis=1)
def nearest(P, T, h=0.25, cap=1.0):
    lo = T.min(1); hi = T.max(1); grid = defaultdict(list)
    for i in range(len(T)):
        a = np.floor((lo[i] - cap) / h).astype(int); b = np.floor((hi[i] + cap) / h).astype(int)
        assert np.prod(b - a + 1) <= 400000, "a triangle spans too many cells"
        for x in range(a[0], b[0] + 1):
            for y in range(a[1], b[1] + 1):
                for z in range(a[2], b[2] + 1): grid[(x, y, z)].append(i)
    out = np.full(len(P), np.inf); cells = np.floor(P / h).astype(int)
    byc = defaultdict(list)
    for k, c in enumerate(map(tuple, cells)): byc[c].append(k)
    for c, ks in byc.items():
        ts = grid.get(c)
        if not ts: continue
        ks = np.array(ks); ts = np.array(ts)
        I = np.repeat(ks, len(ts)); J = np.tile(ts, len(ks))
        d = pt_tri(P[I], T[J, 0], T[J, 1], T[J, 2])
        np.minimum.at(out, I, d)
    return out
