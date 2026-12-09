# SHELLOPEN ADD2: refine existing pieces (Claude2, 9 Dec 2026). Fiction: a video game. piece' = piece cut by the support planes (152 directions) of the
# forbidden voxels' cubes whose centres lie in the piece: same piece count, only open air taken out, every forbidden voxel in it stays covered.
import sys, numpy as np; sys.path.insert(0, '/home/user/w/shell/add2')
from vox import *
from decomp import DIRS, HV
def refine(pieces, G, part_pts=None):
    g = G['g']; F = g[G['forb']]; A = g[G['air']]; PF = F @ DIRS.T
    out = []; rep = []
    for q in pieces:
        q = np.array(q, float); m = inside(F, q, 1e-6)
        a0 = inside(A, q, 1e-6).sum() * V**3
        if not m.any(): rep.append((a0, 0.0, 'dropped (no drawn face or solid in it)')); continue
        s = PF[m].max(0) + HV
        v = poly(hs_of(q) + [(DIRS[i], float(s[i])) for i in range(len(DIRS))])
        if v is None: rep.append((a0, 0.0, 'empty')); continue
        a1 = inside(A, v, 1e-6).sum() * V**3
        out.append(v); rep.append((a0, a1, ''))
    return out, rep
