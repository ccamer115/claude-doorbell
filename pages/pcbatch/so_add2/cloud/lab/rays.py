# SHELLOPEN ADD2 truth rays on the drawn E2 mesh (Claude2, 9 Dec 2026). Fiction: a video game.
# hit  = first drawn triangle the line meets (exact, Moller-Trumbore).
# clear = how far the line runs before it first comes within 10 cm of any drawn face (exact: entry into the union of the 10 cm prisms, edge
#         capsules and vertex balls of the drawn triangles; checked against a 8 mm lattice to 0.1 mm). A shell collider that stops the line
#         before 'clear' stops it in open air more than 10 cm from the model.
import numpy as np
from scipy.spatial import cKDTree
H = 0.02; THR = 0.10
class Drawn:
    def __init__(self, pose, box=None):
        self.T = np.load('/home/user/w/shell/drawn_%s.npz' % pose)['tris'].astype(float)
        T = self.T; self.C = T.mean(1); self.R = np.linalg.norm(T - self.C[:, None], axis=2).max(1)
        self.E1 = T[:, 1] - T[:, 0]; self.E2 = T[:, 2] - T[:, 0]; self.cache = {}
    def lat(self, i):
        if i not in self.cache:
            t = self.T[i]; e1 = t[1] - t[0]; e2 = t[2] - t[0]; n1 = max(1, int(np.ceil(np.linalg.norm(e1) / H))); n2 = max(1, int(np.ceil(np.linalg.norm(e2) / H)))
            a, b = np.meshgrid(np.arange(n1 + 1) / n1, np.arange(n2 + 1) / n2, indexing='ij'); m = a + b <= 1 + 1e-9
            e3 = t[2] - t[1]; n3 = max(1, int(np.ceil(np.linalg.norm(e3) / H)))
            self.cache[i] = np.concatenate([t[0] + a[m][:, None] * e1 + b[m][:, None] * e2, t[1] + (np.arange(n3 + 1) / n3)[:, None] * e3])
        return self.cache[i]
    def hit(self, o, d, tmin=0.0, tmax=1e9):
        w = self.C - o; along = w @ d; dist = np.linalg.norm(np.cross(w, d), axis=1)
        m = (dist <= self.R + 1e-6) & (along + self.R >= tmin) & (along - self.R <= tmax); idx = np.nonzero(m)[0]
        if not len(idx): return np.inf, -1, None
        e1 = self.E1[idx]; e2 = self.E2[idx]; p = np.cross(d, e2); det = (e1 * p).sum(1)
        ok = np.abs(det) > 1e-12; inv = np.where(ok, 1.0 / np.where(ok, det, 1), 0)
        s = o - self.T[idx, 0]; u = (s * p).sum(1) * inv; q = np.cross(s, e1); v = (q @ d) * inv; t = (e2 * q).sum(1) * inv
        ok &= (u >= -1e-9) & (v >= -1e-9) & (u + v <= 1 + 1e-9) & (t > tmin) & (t < tmax)
        if not ok.any(): return np.inf, -1, None
        k = np.argmin(np.where(ok, t, np.inf)); return float(t[k]), int(idx[k]), None
    def clear1(self, o, d, t0, t1, r=THR):
        # exact: first t in [t0, t1] where the line comes within r of a drawn triangle (entry into the union of r-prisms, edge
        # capsules and vertex balls of the triangles near the line); t1 if never
        w = self.C - o; along = w @ d; dist = np.linalg.norm(np.cross(w, d), axis=1)
        idx = np.nonzero((dist - self.R < r + 1e-3) & (along + self.R + r >= t0) & (along - self.R - r <= t1))[0]
        if not len(idx): self.last_iv = np.zeros((0, 2)); return float(t1)
        A = self.T[idx, 0]; B = self.T[idx, 1]; Cc = self.T[idx, 2]; best = np.inf; IV = []
        def take(te, tx):
            nonlocal best
            m = (tx >= t0) & (te <= tx) & (te <= t1)
            if m.any(): best = min(best, float(np.maximum(te[m], t0).min())); IV.append(np.stack([np.maximum(te[m], t0), np.minimum(tx[m], t1)], 1))
        # vertex balls
        for P in (A, B, Cc):
            q = P - o; al = q @ d; pp = (q * q).sum(1) - al * al; m = pp <= r * r; h = np.sqrt(np.maximum(r * r - pp, 0))
            take(np.where(m, al - h, np.inf), np.where(m, al + h, -np.inf))
        # edge capsules (finite cylinders)
        for P, Q in ((A, B), (B, Cc), (Cc, A)):
            e = Q - P; L = np.linalg.norm(e, axis=1); ok = L > 1e-9; e = e / np.where(ok, L, 1)[:, None]
            wv = o - P; de = e @ d; we = (wv * e).sum(1); dp = d - de[:, None] * e; wp = wv - we[:, None] * e
            AA = (dp * dp).sum(1); BB = 2 * (wp * dp).sum(1); CC = (wp * wp).sum(1) - r * r; disc = BB * BB - 4 * AA * CC
            m = ok & (AA > 1e-12) & (disc >= 0); sq = np.sqrt(np.maximum(disc, 0)); AA = np.where(AA > 1e-12, AA, 1)
            te = (-BB - sq) / (2 * AA); tx = (-BB + sq) / (2 * AA)
            # clip to the axial range 0..L (s = we + t*de)
            with np.errstate(divide='ignore', invalid='ignore'):
                s0 = (0 - we) / de; s1 = (L - we) / de
            lo_ = np.where(np.abs(de) > 1e-12, np.minimum(s0, s1), np.where((we >= 0) & (we <= L), -np.inf, np.inf))
            hi_ = np.where(np.abs(de) > 1e-12, np.maximum(s0, s1), np.where((we >= 0) & (we <= L), np.inf, -np.inf))
            te = np.maximum(te, lo_); tx = np.minimum(tx, hi_)
            take(np.where(m, te, np.inf), np.where(m, tx, -np.inf))
        # r-prisms over the faces
        n = np.cross(B - A, Cc - A); nl = np.linalg.norm(n, axis=1); ok = nl > 1e-12; n = n / np.where(ok, nl, 1)[:, None]
        dn = n @ d; wn = ((o - A) * n).sum(1)
        with np.errstate(divide='ignore', invalid='ignore'):
            ta = (r - wn) / dn; tb = (-r - wn) / dn
        par = np.abs(dn) < 1e-12
        lo = np.where(par, np.where(np.abs(wn) <= r, -np.inf, np.inf), np.minimum(ta, tb)); hi = np.where(par, np.where(np.abs(wn) <= r, np.inf, -np.inf), np.maximum(ta, tb))
        for P, Q in ((A, B), (B, Cc), (Cc, A)):
            mvec = np.cross(n, Q - P); base = ((o - P) * mvec).sum(1); dm = mvec @ d
            with np.errstate(divide='ignore', invalid='ignore'):
                tt = -base / dm
            lo = np.where(dm > 1e-12, np.maximum(lo, tt), lo); hi = np.where(dm < -1e-12, np.minimum(hi, tt), hi)
            bad = (np.abs(dm) <= 1e-12) & (base < 0); hi = np.where(bad, -np.inf, hi)
        take(np.where(ok, lo, np.inf), np.where(ok, hi, -np.inf))
        self.last_iv = np.concatenate(IV) if IV else np.zeros((0, 2))
        return float(min(best, t1))
    def air_iv(self, o, d, t0, t1, r=THR):
        # the stretches of [t0, t1] where the line is MORE than r from every drawn triangle (merged), as [[a, b], ...]
        self.last_iv = np.zeros((0, 2)); self.clear1(o, d, t0, t1, r); iv = self.last_iv
        if len(iv) == 0: return [[float(t0), float(t1)]]
        iv = iv[np.argsort(iv[:, 0])]; out = []; cur = float(t0)
        for a, b in iv:
            if a > cur: out.append([cur, float(a)])
            cur = max(cur, float(b))
        if cur < t1: out.append([cur, float(t1)])
        return out
    def clear(self, O, D, T0, T1):
        return np.array([self.clear1(o, d, a, b) for o, d, a, b in zip(O, D, T0, T1)])
def box_enter(o, d, lo, hi):
    with np.errstate(divide='ignore', invalid='ignore'):
        a = (lo - o) / d; b = (hi - o) / d
    t0 = np.nanmax(np.minimum(a, b)); t1 = np.nanmin(np.maximum(a, b)); return max(t0, 0.0), t1
