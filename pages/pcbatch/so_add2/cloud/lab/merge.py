# SHELLOPEN ADD2 bottom-up convex pieces (Claude2, 9 Dec 2026). Fiction: a video game.
# The part's hull is cut into cells (0.4 m); each cell's piece = the part's hull cut by the support planes (152 fixed directions) of the forbidden
# voxels' cubes in that cell (every voxel near a drawn face or inside a drawn solid stays covered: no new hole). Neighbouring pieces merge, cheapest
# first (the open air a merged piece adds), down to a piece budget. Search on 10 cm voxels; the final pieces from the 5 cm voxels.
import sys, heapq, numpy as np; sys.path.insert(0, '/home/user/w/shell/add2')
from vox import *
from decomp import DIRS, HV, coarse
def build(P, G, cell=0.4, budget=24, max_cost=None, log=print, keep_air=None):
    Fc, Ac = coarse(G)
    if keep_air is not None: Ac = Ac[~keep_air(Ac)]
    HC = (np.abs(DIRS) * V).sum(1)
    PF = Fc @ DIRS.T
    PA = (Ac @ DIRS.T).astype(np.float32)
    part_hs = hs_of(P); lo = G['lo']
    key = np.floor((Fc - lo) / cell).astype(int)
    cells = {}
    for i, k in enumerate(map(tuple, key)): cells.setdefault(k, []).append(i)
    ids = list(cells); idx = {k: n for n, k in enumerate(ids)}
    sup = [PF[cells[k]].max(0) + HC for k in ids]
    def air(s):
        m = np.ones(len(Ac), bool)
        for ax in range(3):   # axis planes first (cheap box filter): DIRS[ax] = +axis, DIRS[ax + half] = -axis
            m &= (Ac[:, ax] <= s[ax] + 1e-6) & (-Ac[:, ax] <= s[ax + len(DIRS) // 2] + 1e-6)
        if not m.any(): return 0
        return int((PA[m] <= s + 1e-6).all(1).sum())
    grp = {n: {n} for n in range(len(ids))}; gs = {n: sup[n] for n in range(len(ids))}; ga = {n: air(sup[n]) for n in range(len(ids))}
    nb = {n: set() for n in range(len(ids))}
    for k, n in idx.items():
        for d in [(1,0,0),(0,1,0),(0,0,1),(1,1,0),(1,-1,0),(1,0,1),(1,0,-1),(0,1,1),(0,1,-1),(1,1,1),(1,1,-1),(1,-1,1),(1,-1,-1)]:
            m = idx.get((k[0]+d[0], k[1]+d[1], k[2]+d[2]))
            if m is not None: nb[n].add(m); nb[m].add(n)
    VC = (2 * V) ** 3
    h = []; ver = {n: 0 for n in grp}
    def push(a, b):
        s = np.maximum(gs[a], gs[b]); c = air(s) - ga[a] - ga[b]
        heapq.heappush(h, (c, a, b, ver[a], ver[b]))
    for a in nb:
        for b in nb[a]:
            if a < b: push(a, b)
    log('  %d cells, air in the cell pieces %.2f m3 (10 cm voxels)' % (len(grp), sum(ga.values()) * VC))
    nxt = len(ids)
    while len(grp) > budget and h:
        c, a, b, va, vb = heapq.heappop(h)
        if a not in grp or b not in grp or ver[a] != va or ver[b] != vb: continue
        if max_cost is not None and c * VC > max_cost: break
        n = nxt; nxt += 1
        grp[n] = grp.pop(a) | grp.pop(b); gs[n] = np.maximum(gs.pop(a), gs.pop(b)); ga[n] = air(gs[n]); ga.pop(a); ga.pop(b)
        nb[n] = (nb.pop(a) | nb.pop(b)) - {a, b}; ver[n] = 0
        for m in nb[n]:
            nb[m].discard(a); nb[m].discard(b); nb[m].add(n); push(n, m)
    log('  %d pieces, air in the pieces %.2f m3 (10 cm voxels, overlaps counted once per piece)' % (len(grp), sum(ga.values()) * VC))
    return [sorted(ids[c] for c in grp[g]) for g in grp], cell
def fine_pieces(P, G, groups, cell):
    g = G['g']; F = g[G['forb']]; A = g[G['air']]; lo = G['lo']
    key = np.floor((F - lo) / cell).astype(int)
    lut = {}
    for gi, cl in enumerate(groups):
        for k in cl: lut[tuple(k)] = gi
    gid = np.array([lut.get(tuple(k), -1) for k in key])
    part_hs = hs_of(P); PF = F @ DIRS.T; pieces = []
    for gi in range(len(groups)):
        m = gid == gi
        if not m.any(): continue
        s = PF[m].max(0) + HV
        v = poly(list(part_hs) + [(DIRS[i], float(s[i])) for i in range(len(DIRS))])
        if v is not None: pieces.append(v)
    cov = np.zeros(len(A), bool)
    for v in pieces: cov |= inside(A, v)
    lost = (gid < 0).sum()
    return pieces, float(cov.sum() * V**3), int(lost)
