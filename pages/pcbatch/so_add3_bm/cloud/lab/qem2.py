"""quadric edge-collapse decimation (numpy + heapq; Claude2 ADD3 9 Dec 2026). Non-manifold edges and their vertices are locked. Open (boundary)
edges carry constraint planes (through the edge, normal to its face, weight BW), so a boundary vertex may only slide along a straight outline
(a T-junction outline keeps covering the same line, no gap opens); interior edges joining two boundary vertices never collapse; an edge collapses only if the quadric error at the new point stays under tol^2 (distance to the original faces' planes), the
link condition holds and no face turns over. In: (n,3,3) triangles. Out: (m,3,3)."""
import heapq, numpy as np
BW = 1.0e4   # boundary planes weigh 10,000 x: an outline vertex may slide along its straight outline but leave it by at most tol / 100 (no slit opens at a T-junction)
def decimate(T, tol=0.02, target=0):
    V0 = np.round(T.reshape(-1, 3), 6); V, inv = np.unique(V0, axis=0, return_inverse=True); V = V.astype(float).copy()
    F = inv.reshape(-1, 3); ok = (F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2]); F = [list(f) for f in F[ok]]
    nv = len(V); vf = [set() for _ in range(nv)]
    for fi, f in enumerate(F):
        for v in f: vf[v].add(fi)
    alive = [True] * len(F)
    Q = np.zeros((nv, 4, 4))
    for f in F:
        a, b, c = V[f[0]], V[f[1]], V[f[2]]; n = np.cross(b - a, c - a); ar = np.linalg.norm(n)
        if ar < 1e-12: continue
        n /= ar; p = np.r_[n, -n @ a]; K = np.outer(p, p) * max(ar / 2, 1e-6)
        for v in f: Q[v] += K
    # normalise quadrics to distance^2 (area-weighted sum / total area per vertex)
    wsum = np.zeros(nv)
    for f in F:
        a, b, c = V[f[0]], V[f[1]], V[f[2]]; ar = np.linalg.norm(np.cross(b - a, c - a)) / 2
        for v in f: wsum[v] += max(ar, 1e-6)
    Q /= wsum[:, None, None]
    from collections import Counter
    ec = Counter()
    for f in F:
        for i in range(3): ec[tuple(sorted((f[i], f[(i + 1) % 3])))] += 1
    locked = np.zeros(nv, bool); bnd = np.zeros(nv, bool); bedge = set()
    ef = {}
    for fi, f in enumerate(F):
        for i in range(3): ef.setdefault(tuple(sorted((f[i], f[(i + 1) % 3]))), fi)
    for (a, b), c in ec.items():
        if c > 2: locked[a] = locked[b] = True
        elif c == 1:
            bnd[a] = bnd[b] = True; bedge.add((a, b)); f = F[ef[(a, b)]]
            P = V[f]; fn = np.cross(P[1] - P[0], P[2] - P[0]); e = V[b] - V[a]; n = np.cross(e, fn); ln = np.linalg.norm(n)
            if ln < 1e-12: locked[a] = locked[b] = True; continue
            n /= ln; p = np.r_[n, -n @ V[a]]; K = np.outer(p, p) * BW; Q[a] += K; Q[b] += K
    def err(Qm, p): h = np.r_[p, 1.0]; return float(h @ Qm @ h)
    def best(a, b):
        Qm = Q[a] + Q[b]; cands = [V[a], V[b], (V[a] + V[b]) / 2]
        if locked[a]: cands = [V[a]]
        elif locked[b]: cands = [V[b]]
        e = [err(Qm, p) for p in cands]; k = int(np.argmin(e)); return e[k], cands[k]
    stamp = [0] * nv; heap = []
    def push(a, b):
        if locked[a] and locked[b]: return
        if bnd[a] and bnd[b] and (min(a, b), max(a, b)) not in bedge: return
        e, p = best(a, b)
        if e <= tol * tol: heapq.heappush(heap, (e, a, b, stamp[a], stamp[b]))
    for (a, b) in ec:
        push(a, b)
    nf = len(F)
    while heap:
        e, a, b, sa, sb = heapq.heappop(heap)
        if stamp[a] != sa or stamp[b] != sb: continue
        if target and nf <= target: break
        e, p = best(a, b)
        if e > tol * tol: continue
        na = set(v for fi in vf[a] for v in F[fi]) - {a}; nb = set(v for fi in vf[b] for v in F[fi]) - {b}
        shared = [fi for fi in vf[a] if fi in vf[b]]
        isb = (min(a, b), max(a, b)) in bedge
        if bnd[a] and bnd[b] and not isb: continue
        if isb:
            if len(na & nb) != 1 or len(shared) != 1: continue
        elif len(na & nb) != 2 or len(shared) != 2: continue
        flip = False
        for v, other in ((a, b), (b, a)):
            for fi in vf[v]:
                if fi in shared: continue
                f = F[fi]; P0 = [V[x] for x in f]; n0 = np.cross(P0[1] - P0[0], P0[2] - P0[0])
                P1 = [p if x == v else V[x] for x in f]; n1 = np.cross(P1[1] - P1[0], P1[2] - P1[0])
                if n0 @ n1 <= 1e-3 * (np.linalg.norm(n0) * np.linalg.norm(n1) + 1e-18): flip = True; break
            if flip: break
        if flip: continue
        for fi in shared: alive[fi] = False; nf -= 1
        for fi in shared:
            for v in F[fi]: vf[v].discard(fi)
        for fi in list(vf[b]):
            F[fi] = [a if x == b else x for x in F[fi]]; vf[a].add(fi)
        vf[b] = set(); V[a] = p; Q[a] = Q[a] + Q[b]; locked[a] = locked[a] or locked[b]; bnd[a] = bnd[a] or bnd[b]
        nbe = set()
        for (x, y) in list(bedge):
            if b in (x, y):
                bedge.discard((x, y)); o = y if x == b else x
                if o != a: nbe.add((min(a, o), max(a, o)))
        bedge |= nbe
        stamp[a] += 1; stamp[b] += 1
        for v in set(x for fi in vf[a] for x in F[fi]) - {a}:
            push(a, v) if a < v else push(v, a)
    out = np.array([[V[x] for x in F[fi]] for fi in range(len(F)) if alive[fi]])
    return out if len(out) else np.zeros((0, 3, 3))
