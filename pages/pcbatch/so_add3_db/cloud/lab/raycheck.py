"""offline: the first hit (both faces) of rays against a shot json's triangle shapes; zone at the hit. usage: raycheck.py <shot json> (rays inline)"""
import sys, json, base64, numpy as np
def load(p):
    d = json.load(open(p)); T = []; Z = []
    for s in d['shapes']:
        if s.get('kind') == 'hull' or s['pose'] == 'down': continue
        t = np.frombuffer(base64.b64decode(s['faces_b64']), '<f4').astype(float).reshape(-1, 3, 3); T.append(t); Z += [s['zone']] * len(t)
    return np.concatenate(T), np.array(Z)
def hit(T, o, dvec):
    e1 = T[:, 1] - T[:, 0]; e2 = T[:, 2] - T[:, 0]; p = np.cross(dvec, e2); det = (e1 * p).sum(1); ok = np.abs(det) > 1e-12
    inv = np.where(ok, 1 / np.where(ok, det, 1), 0); s = o - T[:, 0]; u = (s * p).sum(1) * inv; q = np.cross(s, e1); v = (q * dvec).sum(1) * inv; t = (e2 * q).sum(1) * inv
    m = ok & (u >= 0) & (v >= 0) & (u + v <= 1) & (t > 0)
    if not m.any(): return None, None
    i = np.nonzero(m)[0][t[m].argmin()]; return i, o + t[i] * dvec
if __name__ == '__main__':
    RAYS = [((0.0, 10.0, 30.0), (0.0, 6.47, 7.34)), ((9.058666, 10.0, 28.8074), (-9.7, 3.43, -11.49)), ((-9.058666, 10.0, 28.8074), (4.35, 5.43, 2.49)), ((9.058666, 10.0, 28.8074), (-4.35, 5.43, 2.49))]
    for p in sys.argv[1:]:
        T, Z = load(p)
        for o, a in RAYS:
            o = np.array(o); dv = np.array(a) - o; dv /= np.linalg.norm(dv); i, h = hit(T, o, dv)
            print(p.split('/')[-1][:30], 'from', o, '->', None if i is None else (Z[i], h.round(2)))
