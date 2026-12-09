# floor of the cell method: one piece per 0.3 m cell (no merging), part 22 (Claude2 ADD2 test)
import sys, json, time, numpy as np; sys.path.insert(0, '/home/user/w/shell/add2')
from merge import *; from evalshell import *
cell = float(sys.argv[1]) if len(sys.argv) > 1 else 0.3
G = dict(np.load('/tmp/g22.npz')); P = np.array(COL['parts'][22], float); g = G['g']; F = g[G['forb']]; lo = G['lo']
key = np.floor((F - lo) / cell).astype(int); _, inv = np.unique(key, axis=0, return_inverse=True); inv = inv.ravel()
part_hs = hs_of(P); PF = F @ DIRS.T; pcs = []; t = time.time()
for gi in range(inv.max() + 1):
    m = inv == gi; s = PF[m].max(0) + HV
    v = poly(list(part_hs) + [(DIRS[i], float(s[i])) for i in range(len(DIRS))])
    if v is not None: pcs.append(v)
print('cell %.2f: %d pieces (%.0fs)' % (cell, len(pcs), time.time() - t))
L = json.load(open('/tmp/lines_pods22.json'))
for reg in ('GEAR22', 'GEAR22G', 'POD22', 'POD22G'):
    ls = [l for l in L if l['region'] == reg]; evaluate(ls, *shell('up', pods={22: pcs}), reg)
