"""offline ZONES (the probe's row at REST): OUT lines; today's first convex part vs the shot data's first hit (rest pose); same zone where both hit within 0.30 m"""
import sys, json, base64, numpy as np
sys.path.insert(0, '/home/user/w/shell/add3/e2tail')
from raycheck import hit; from today import Today
from scipy.spatial import ConvexHull
def load(p):
    d = json.load(open(p)); T = []; Z = []; S = []
    R = []
    for gr in d['groups']:
        r = gr['rest']; M = np.eye(4); M[:3, :3] = np.array(r[:9]).reshape(3, 3).T; M[:3, 3] = r[9:12]; R.append(M)
    for si, s in enumerate(d['shapes']):
        M = R[s['group']]
        if s['kind'] == 'hull':
            P = np.frombuffer(base64.b64decode(s['points_b64']), '<f4').astype(float).reshape(-1, 3); t = P[ConvexHull(P).simplices]
        else:
            t = np.frombuffer(base64.b64decode(s['faces_b64']), '<f4').astype(float).reshape(-1, 3, 3)
        t = t @ M[:3, :3].T + M[:3, 3]; T.append(t); Z += [s['zone']] * len(t); S += [si] * len(t)
    return np.concatenate(T), np.array(Z), np.array(S)
T, Z, S = load(sys.argv[1]); td = Today(sys.argv[2]); L = json.load(open(sys.argv[3]))['out']
n = same = 0; bad = []
for a, b in L:
    a = np.array(a); b = np.array(b); dv = (b - a) / np.linalg.norm(b - a)
    i, h = hit(T, a, dv)
    t0, k = td.first(a, dv)
    if i is None or k < 0 or np.linalg.norm(h - (a + t0 * dv)) > 0.30: continue
    n += 1
    if Z[i] == td.z[k]: same += 1
    else: bad.append((Z[i], td.z[k], h.round(2).tolist(), int(S[i])))
print('ZONES offline: %d of %d same (%.1f%%)' % (same, n, 100 * same / max(n, 1)))
import collections; print(collections.Counter((b[0], b[1]) for b in bad)); print(bad[:8])
