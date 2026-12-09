# first hit of a ray on convex pieces (Claude2 ADD2). Fiction: a video game.
import numpy as np
from scipy.spatial import ConvexHull
def eqs(pieces): return [ConvexHull(np.array(q, float)).equations for q in pieces]
def first_hit(o, d, EQ, tmax=200.0):
    best = (tmax, -1)
    for k, eq in enumerate(EQ):
        t0, t1 = 0.0, tmax; ok = True
        nd = eq[:, :3] @ d; no = eq[:, :3] @ o + eq[:, 3]
        for a, b in zip(nd, no):
            if abs(a) < 1e-12:
                if b > 0: ok = False; break
            elif a > 0: t1 = min(t1, -b / a)
            else: t0 = max(t0, -b / a)
            if t0 > t1: ok = False; break
        if ok and t0 < best[0]: best = (t0, k)
    return best
