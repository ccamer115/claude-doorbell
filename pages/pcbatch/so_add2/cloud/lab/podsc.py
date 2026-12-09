# SHELLOPEN ADD2 pods = ADD2 merge pieces minus ADD1's 4 pod cuts (Claude2, 9 Dec 2026). Fiction: a video game.
# so every line ADD1's pod cut opened stays open; the drawn faces both keep covered stay covered.
import sys, json, pickle, numpy as np; sys.path.insert(0, '/home/user/w/shell/add2'); sys.path.insert(0, '/home/user/w/shell/pods')
from halfcut import minus
from scipy.spatial import ConvexHull
D1 = json.load(open('/home/user/w/shell/add1/vulture_e2_open_v68.json'))
for part in (22, 23):
    cur = [np.array(q, float) for q in pickle.load(open('/tmp/pods_%d_K16_0.3_48.pkl' % part, 'rb'))]
    for cn in [r for r in D1['replace'] if r['part'] == part][0]['cuts']:
        c = [(tuple(a), b) for a, b in D1['cuts'][cn]]; nxt = []
        for q in cur:
            r = minus(q, c); nxt += [q] if r is None else r
        cur = nxt
    cur = [np.asarray(q, float) for q in cur if ConvexHull(np.asarray(q, float)).volume >= 2e-5]
    print('part %d: %d pieces, volume %.1f m3, verts mean %.0f max %d' % (part, len(cur), sum(ConvexHull(q).volume for q in cur), np.mean([len(v) for v in cur]), max(len(v) for v in cur)))
    pickle.dump([q.tolist() for q in cur], open('/tmp/pods_%d_c.pkl' % part, 'wb'))
