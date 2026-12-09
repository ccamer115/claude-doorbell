"""today's convex shell (the E2 collision json's 31 parts): the first part a ray enters, its zone and entry point"""
import json, numpy as np
from scipy.spatial import ConvexHull
class Today:
    def __init__(self, colp):
        col = json.load(open(colp)); self.z = col['zones']; self.eq = [ConvexHull(np.array(p, float)).equations for p in col['parts']]
    def first(self, o, d, skip=()):
        best = (np.inf, -1)
        for k, e in enumerate(self.eq):
            if k in skip: continue
            n = e[:, :3]; c = e[:, 3]; nd = n @ d; no = n @ o + c; t0, t1 = 0.0, np.inf; ok = True
            for a, b in zip(nd, no):
                if abs(a) < 1e-12:
                    if b > 0: ok = False; break
                    continue
                t = -b / a
                if a < 0: t0 = max(t0, t)
                else: t1 = min(t1, t)
                if t0 > t1: ok = False; break
            if ok and t0 < best[0]: best = (t0, k)
        return best
