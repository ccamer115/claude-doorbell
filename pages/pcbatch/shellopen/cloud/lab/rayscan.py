import sys, numpy as np
d = np.load(sys.argv[1]); T = d['tris']; N = d['names']
v0, v1, v2 = T[:, 0], T[:, 1], T[:, 2]; e1 = v1 - v0; e2 = v2 - v0
def hits(o, dr):
    o = np.array(o, float); dr = np.array(dr, float); dr /= np.linalg.norm(dr)
    p = np.cross(dr, e2); det = (e1 * p).sum(1); ok = np.abs(det) > 1e-12
    inv = np.where(ok, 1.0 / np.where(ok, det, 1), 0); s = o - v0
    u = (s * p).sum(1) * inv; q = np.cross(s, e1); v = (q * dr).sum(1) * inv; t = (e2 * q).sum(1) * inv
    m = ok & (u >= 0) & (v >= 0) & (u + v <= 1) & (t > 1e-6)
    idx = np.nonzero(m)[0]; order = np.argsort(t[idx])
    return [(round(float(t[i]), 3), str(N[i])) for i in idx[order]]
mode = sys.argv[2]
if mode == 'up':
    for z in [-4.0, -3.4, -3.0, -2.5, -2.0, -1.0, 0.0, 1.0, 1.5, 2.5, 3.5, 5.0, 7.0, 9.0, 11.0]:
        row = []
        for x in [0.0, 1.2]:
            h = hits((x, -0.5, z), (0, 1, 0))
            ys = []
            for t, n in h:
                y = round(t - 0.5, 2)
                if not ys or abs(ys[-1][0] - y) > 0.02: ys.append((y, n))
            row.append('x%.1f: ' % x + ' '.join('%.2f%s' % (y, n[:6]) for y, n in ys[:9]))
        print('UP z %.1f | %s' % (z, ' | '.join(row)))
elif mode == 'side':
    for z in [-3.0, -2.0, -1.0, 0.0, 1.0, 1.5, 2.5, 3.5, 5.0]:
        row = []
        for y in [3.0, 3.6, 4.2, 4.8, 5.4, 6.0]:
            h = hits((0, y, z), (1, 0, 0))
            row.append('y%.1f:%s' % (y, ('%.2f' % h[0][0]) + h[0][1][:5] if h else '-'))
        print('SIDE +x z %.1f: %s' % (z, ' '.join(row)))
elif mode == 'back':
    for y in [3.0, 3.6, 4.2, 4.8, 5.4, 5.8, 6.2]:
        h = hits((0, y, -6.0), (0, 0, 1))
        print('BACK from (0,%.1f,-6) +z: %s' % (y, ' '.join('%.2f%s' % (t - 6.0, n[:6]) for t, n in h[:6])))
