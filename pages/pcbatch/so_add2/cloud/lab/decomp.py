# SHELLOPEN ADD2 convex split of a shell part to the drawn solid (Claude2, 9 Dec 2026). Fiction: a video game.
# A piece = the part's hull cut by support planes (fixed directions) of the forbidden voxels' cubes in its domain: every voxel near a drawn face or
# inside a drawn solid stays covered (no new hole); only open air goes. A domain is split in two (a plane at a quantile, axis or oblique) while the
# split takes out air; the search runs on projections precomputed once; budget = most pieces per part.
import sys, numpy as np; sys.path.insert(0, '/home/user/w/shell/add2')
from vox import *
import os
DIRS = dirs(int(os.environ.get("SO_K", "64")))
HV = (np.abs(DIRS) * V / 2).sum(1)          # support of a voxel cube's corners about its centre, per direction
CAND = np.array([(1,0,0),(0,1,0),(0,0,1),(1,1,0),(1,-1,0),(1,0,1),(1,0,-1),(0,1,1),(0,1,-1)], float)
CAND /= np.linalg.norm(CAND, axis=1)[:, None]
DIRS26 = DIRS[[0,1,2,3,4,5,6,7,8,9,10,11,12] + [len(DIRS)//2 + i for i in range(13)]]
def coarse(G):
    sh = tuple(G['shape']); f = G['forb'].reshape(sh); a = G['air'].reshape(sh); lo = G['lo']
    pad = [(0, x % 2) for x in sh]
    f = np.pad(f, pad, constant_values=False); a = np.pad(a, pad, constant_values=False)
    n = [x // 2 for x in f.shape]
    fb = f.reshape(n[0], 2, n[1], 2, n[2], 2).any((1, 3, 5)); ab = a.reshape(n[0], 2, n[1], 2, n[2], 2).all((1, 3, 5))
    g = np.stack(np.meshgrid(*[lo[i] + 2 * V * (np.arange(n[i]) + 0.5) for i in range(3)], indexing='ij'), -1).reshape(-1, 3)
    return g[fb.ravel()], g[ab.ravel() & ~fb.ravel()]
def run(P, G, budget=16, min_gain=0.05, log=print, cand=CAND, nq=9):
    Fc, Ac = coarse(G)
    HC = (np.abs(DIRS26) * V).sum(1)
    PF = (Fc @ DIRS26.T).astype(np.float32); PA = (Ac @ DIRS26.T).astype(np.float32)
    CF = Fc @ cand.T; CA = Ac @ cand.T
    def leaf(fm, am):
        if not fm.any(): return None
        s = PF[fm].max(0) + HC
        return s, (int(((PA[am] <= s + 1e-6).all(1)).sum()) if am.any() else 0)
    leaves = [(np.ones(len(Fc), bool), np.ones(len(Ac), bool), [])]
    lv = [leaf(leaves[0][0], leaves[0][1])]
    VC = (2 * V) ** 3
    while len(leaves) < budget:
        best = None
        for li, (fm, am, cons) in enumerate(leaves):
            if lv[li] is None or lv[li][1] * VC < min_gain: continue
            for di in range(len(cand)):
                pf = CF[fm, di]
                for c in np.unique(np.quantile(pf, np.linspace(0.1, 0.9, nq))):
                    c = float(c) + V   # between coarse voxel centres
                    f1 = fm & (CF[:, di] <= c); f2 = fm & ~f1
                    if not f1.any() or not f2.any(): continue
                    a1 = am & (CA[:, di] <= c); a2 = am & ~a1
                    l1 = leaf(f1, a1); l2 = leaf(f2, a2)
                    gain = lv[li][1] - (l1[1] if l1 else 0) - (l2[1] if l2 else 0)
                    if best is None or gain > best[0]: best = (gain, li, di, c, f1, a1, f2, a2, l1, l2)
        if best is None or best[0] * VC < min_gain: break
        gain, li, di, c, f1, a1, f2, a2, l1, l2 = best
        cons = leaves[li][2]
        leaves[li] = (f1, a1, cons + [(di, c, 1)]); lv[li] = l1
        leaves.append((f2, a2, cons + [(di, c, -1)])); lv.append(l2)
        log('  %d pieces: coarse air left %.2f m3 (split gain %.2f)' % (len(leaves), sum(x[1] for x in lv if x) * VC, gain * VC))
    return fine(P, G, [l[2] for l in leaves], cand)
def fine(P, G, cons_list, cand=CAND):
    g = G['g']; F = g[G['forb']]; A = g[G['air']]
    part_hs = hs_of(P); PF = F @ DIRS.T; CF = F @ cand.T; CA = A @ cand.T
    pieces = []; air = 0.0; doms = []
    for cons in cons_list:
        fm = np.ones(len(F), bool); am = np.ones(len(A), bool)
        for di, c, sg in cons:
            fm &= (CF[:, di] <= c) if sg > 0 else (CF[:, di] > c); am &= (CA[:, di] <= c) if sg > 0 else (CA[:, di] > c)
        if not fm.any(): continue
        s = PF[fm].max(0) + HV
        v = poly(list(part_hs) + [(DIRS[i], float(s[i])) for i in range(len(DIRS))])
        if v is None: continue
        pieces.append(v); doms.append(cons)
    # air actually inside the union of the pieces (5 cm voxels)
    m = np.zeros(len(A), bool)
    for v in pieces: m |= inside(A, v)
    return pieces, float(m.sum() * V**3), doms
