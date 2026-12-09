# SHELLOPEN ADD2: part 7's ramp-down pieces (ADD1) each split to the drawn faces where it holds open air; part 9 (the cockpit wrap) cut for the ramp-down
# set (Claude2, 9 Dec 2026). Fiction: a video game. A sub-piece lies inside its ADD1 piece, so no line ADD1 lets through is stopped now; every voxel
# near a drawn face stays covered (no new hole). 7.27 / 7.28 use the 2.5 cm splits (p7split.py).
import sys, json, pickle, time, numpy as np; sys.path.insert(0, '/home/user/w/shell/add2')
from splitpiece import *
D1 = json.load(open('/home/user/w/shell/add1/vulture_e2_open_v68.json')); p7 = [r for r in D1['replace'] if r['part'] == 7][0]['pieces']
G = dict(np.load('/tmp/g7o.npz')); A = G['g'][G['air']]
out = []; t0 = time.time()
for k, q in enumerate(p7):
    if k == 27: out.append(('stair', pickle.load(open('/tmp/p7_27_8.pkl', 'rb')))); continue
    if k == 28: out.append(('hinge', pickle.load(open('/tmp/p7_28_8.pkl', 'rb')))); continue
    a = inside(A, np.array(q, float), 1e-6).sum() * V**3
    if a < 0.1: out.append(('keep', [q])); continue
    b = int(min(12, max(2, round(a / 1.0) + 2)))
    pcs, air, lost = split_piece(q, G, b, cell=0.3)
    print('7.%d air %.2f -> %d pieces, air %.2f (lost %d)' % (k, a, len(pcs), air, lost), flush=True)
    out.append(('split', [p.tolist() for p in pcs]))
pickle.dump(out, open('/tmp/p7_refined.pkl', 'wb'))
print('part 7 ramp-down: %d pieces (ADD1 29) in %.0fs' % (sum(len(x[1]) for x in out), time.time() - t0))
