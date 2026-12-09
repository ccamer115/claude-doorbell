"""max relief height: each relief vertex (Fastener/Seam_/Stud/Stencil meshes) -> distance to the nearest kept drawn surface (non-relief), rest pose."""
import sys, time, re, collections; sys.path.insert(0, '/home/user/w/shell/add3/db')
from glbpose import *; from classify import RELIEF; from ptdist import nearest, pt_tri
g = Glb(sys.argv[1]); W = g.pose(); KT = []; RP = []; RN = []
for i in range(g.n):
    if 'mesh' not in g.j['nodes'][i]: continue
    T = xf(G @ W[i], g.mesh_tris(i))
    if RELIEF.search(g.name[i].split('__')[0]):
        P = np.unique(np.round(T.reshape(-1, 3), 5), axis=0); RP.append(P); RN += [g.name[i]] * len(P)
    else: KT.append(T)
KT = np.concatenate(KT); RP = np.concatenate(RP); RN = np.array(RN); t0 = time.time()
d = nearest(RP, KT, h=0.1, cap=0.15); far = d >= 0.149
print('relief verts', len(RP), 'p50', np.median(d).round(4), 'p99', np.percentile(d, 99).round(4), 'p999', np.percentile(d, 99.9).round(4), 'beyond 0.15', far.sum(), collections.Counter(RN[far]).most_common(6))
for k in np.nonzero(far)[0][::max(1, far.sum() // 3000)]:
    pass
F = RP[far]; best = np.full(len(F), np.inf)
lo = F.min(0) - 1.2; hi = F.max(0) + 1.2; m = ((KT.max(1) >= lo) & (KT.min(1) <= hi)).all(1); T = KT[m]
for k in range(0, len(T), 400):
    t = T[k:k + 400]; I = np.repeat(np.arange(len(F)), len(t)); J = np.tile(np.arange(len(t)), len(F))
    best = np.minimum(best, pt_tri(F[I], t[J, 0], t[J, 1], t[J, 2]).reshape(len(F), len(t)).min(1))
for nm in sorted(set(RN[far])):
    s = RN[far] == nm; print(' ', nm, s.sum(), 'max', best[s].max().round(3), 'p50', np.median(best[s]).round(3))
print('secs', round(time.time() - t0))
ok = ~far; print('others: max', d[ok].max().round(4), 'p99', np.percentile(d[ok], 99).round(4), 'p999', np.percentile(d[ok], 99.9).round(4))
o = np.argsort(-np.where(ok, d, -1))[:400]; print(collections.Counter(RN[o]).most_common(8))
nw = ~np.isin(RN, ['PlateFasteners__PIVOT_WING_L', 'PlateFasteners__PIVOT_WING_R'])
print('without wing plate fasteners: verts', nw.sum(), 'max', d[nw].max().round(4), 'p99', np.percentile(d[nw], 99).round(4), 'p999', np.percentile(d[nw], 99.9).round(4))
for nm in ['Stencils', 'PylonFasteners__PIVOT_WING_L']:
    s = RN == nm; print(' ', nm, s.sum(), 'max', d[s].max().round(3), 'p99', np.percentile(d[s], 99).round(3))
