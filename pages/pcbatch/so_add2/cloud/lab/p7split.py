# SHELLOPEN ADD2: split ADD1 pieces 7.27 (cockpit stair) and 7.28 (under the hinge) on 2.5 cm voxels (Claude2, 9 Dec 2026). Fiction: a video game.
import os; os.environ['SO_V'] = '0.025'
import sys, json, pickle, time, numpy as np; sys.path.insert(0, '/home/user/w/shell/add2')
from splitpiece import *
D1 = json.load(open('/home/user/w/shell/add1/vulture_e2_open_v68.json')); p7 = [r for r in D1['replace'] if r['part'] == 7][0]['pieces']
for k in (27, 28):
    G = dict(np.load('/tmp/g7_%d_fine.npz' % k))
    for b in (4, 8, 12):
        t = time.time(); pcs, air, lost = split_piece(p7[k], G, b, cell=0.2)
        print('7.%d budget %d: pieces %d, air left %.2f m3, lost %d, verts mean %.0f max %d (%.0fs)' % (k, b, len(pcs), air, lost, np.mean([len(p) for p in pcs]), max(len(p) for p in pcs), time.time() - t), flush=True)
        pickle.dump([p.tolist() for p in pcs], open('/tmp/p7_%d_%d.pkl' % (k, b), 'wb'))
