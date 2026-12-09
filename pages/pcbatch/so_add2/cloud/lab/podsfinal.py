# SHELLOPEN ADD2 side pods: bottom-up convex pieces for part 22 or 23 (Claude2, 9 Dec 2026). Fiction: a video game. env SO_K = directions.
import sys, time, pickle, os, numpy as np; sys.path.insert(0, '/home/user/w/shell/add2')
from merge import *
part = int(sys.argv[1]); cell = float(sys.argv[2]); bud = int(sys.argv[3]); K = os.environ.get('SO_K', '64')
G = dict(np.load('/tmp/g%d.npz' % part)); P = np.array(COL['parts'][part], float)
t = time.time(); groups, c = build(P, G, cell=cell, budget=bud, log=lambda s: None); pcs, air, lost = fine_pieces(P, G, groups, c)
print('part %d K %s cell %.2f budget %d: pieces %d air %.2f m3 lost %d verts mean %.0f max %d (%.0fs)' % (part, K, cell, bud, len(pcs), air, lost, np.mean([len(p) for p in pcs]), max(len(p) for p in pcs), time.time() - t), flush=True)
pickle.dump([p.tolist() for p in pcs], open('/tmp/pods_%d_K%s_%s_%d.pkl' % (part, K, cell, bud), 'wb'))
