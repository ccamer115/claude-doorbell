# SHELLOPEN ADD2 pods = ADD2 merge pieces intersected with ADD1's pod pieces (Claude2, 9 Dec 2026). Fiction: a video game.
# union of the pairwise intersections = (union ADD1) n (union ADD2): nothing ADD1 lets through is stopped, nothing either keeps covered is lost.
import sys, json, pickle, numpy as np; sys.path.insert(0, '/home/user/w/shell/add2')
from vox import hs_of, poly
from scipy.spatial import ConvexHull
D1 = json.load(open('/home/user/w/shell/add1/vulture_e2_open_v68.json'))
for part in (22, 23):
    A = [np.array(q, float) for q in [r for r in D1['replace'] if r['part'] == part][0]['pieces']]
    B = [np.array(q, float) for q in pickle.load(open('/tmp/pods_%d_K16_0.3_48.pkl' % part, 'rb'))]
    out = []; vol = 0.0
    for b in B:
        hb = hs_of(b); bl, bh = b.min(0), b.max(0)
        for a in A:
            if (a.max(0) < bl - 1e-6).any() or (a.min(0) > bh + 1e-6).any(): continue
            v = poly(hb + hs_of(a))
            if v is None or len(v) < 4: continue
            h = ConvexHull(v)
            if h.volume < 2e-5: continue
            out.append(v); vol += h.volume
    print('part %d: %d pieces (ADD2 %d x ADD1 %d), volume %.1f m3, verts mean %.0f max %d' % (part, len(out), len(B), len(A), vol, np.mean([len(v) for v in out]), max(len(v) for v in out)))
    pickle.dump([v.tolist() for v in out], open('/tmp/pods_%d_x.pkl' % part, 'wb'))
