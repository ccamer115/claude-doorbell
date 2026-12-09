# first hit of many lines on a set of convex pieces, vectorised (Claude2 ADD2). Fiction: a video game.
import numpy as np
from scipy.spatial import ConvexHull
def eqs(pieces): return [ConvexHull(np.asarray(q, float)).equations for q in pieces]
def first_hits(O, D, EQ, tmax=1e9):
    O = np.asarray(O, float); D = np.asarray(D, float); best = np.full(len(O), np.inf); who = np.full(len(O), -1)
    for k, eq in enumerate(EQ):
        nd = D @ eq[:, :3].T; no = O @ eq[:, :3].T + eq[:, 3]
        with np.errstate(divide='ignore', invalid='ignore'):
            tt = -no / nd
        par = np.abs(nd) < 1e-12
        t0 = np.where(nd < -1e-12, tt, -np.inf).max(1); t1 = np.where(nd > 1e-12, tt, np.inf).min(1)
        miss = (par & (no > 0)).any(1) | (t0 > t1) | (t1 < 0) | (t0 < 0)   # a line that starts inside a piece passes it (Godot: hit_from_inside off)
        t = t0.copy(); t[miss] = np.inf
        m = t < best; best[m] = t[m]; who[m] = k
    return best, who
