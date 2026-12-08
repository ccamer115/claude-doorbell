"""EDGECAPS_V68 95e: walk-only CylinderShape3D caps laid along the bay-floor crease lines of the #95 Rear95Ramp walk surface
(hull frame columns), so a crouched body riding a crease on the 22 deg cross slope rests on a smooth round top instead of the
crease's vertex row. Fiction (a video game).
Usage: python3 -I crease95.py <dump.json> <pelsite95_in.json> <spec> <r> <lift> <out_dump.json> <out_pelsite95.json> [report.txt]
  spec  = columns "x:z0,z1,..,zn[;...]" in hull frame. Each column = straight cylinders between the knots whose tops run at least `lift`
          above the highest walk surface (Rear95Ramp shapes, caps included) along the crease, plus a short lead-in at each end that dips
          5 mm under the surface (so no end disc stands proud); joints overlap by r*tan(bend/2) + 3 mm.
Prints per cylinder: length, top lift min/max over the walk surface along the crease (hull frame), and how far the cylinder stands
proud of the drawn floor (Rear95Ramp shape 0) anywhere on its top half (the NO INVISIBLE WALLS check: <= 0.04 m)."""
import sys, json, numpy as np
sys.path.insert(0, '/tmp')
D = json.load(open(sys.argv[1]))
P = json.load(open(sys.argv[2]))
spec, R, L = sys.argv[3], float(sys.argv[4]), float(sys.argv[5])
def M(x):
    return np.array(x[:9]).reshape(3, 3).T, np.array(x[9:12])
hb = [s for s in D['shapes'] if s['node'].endswith('hull/Body')][0]
HB, Ho = M(hb['body_xf'])
rr = [s for s in D['shapes'] if s['node'].endswith('/Rear95Ramp')]
RB, Ro = M(rr[0]['body_xf'])
TT = {}
for s in rr:
    Bs, os_ = M(s['shape_xf'])
    W = (np.array(s['faces']).reshape(-1, 3) @ Bs.T + os_) @ RB.T + Ro
    T = ((W - Ho) @ HB).reshape(-1, 3, 3)
    TT[s['shape_i']] = T
def yhits(T, x, z):
    a, b, c = T[:, 0], T[:, 1], T[:, 2]
    v0 = c - a; v1 = b - a; v2 = np.array([x, 0, z]) - a
    d00 = v0[:, 0]**2 + v0[:, 2]**2; d01 = v0[:, 0]*v1[:, 0] + v0[:, 2]*v1[:, 2]; d11 = v1[:, 0]**2 + v1[:, 2]**2
    d02 = v0[:, 0]*v2[:, 0] + v0[:, 2]*v2[:, 2]; d12 = v1[:, 0]*v2[:, 0] + v1[:, 2]*v2[:, 2]
    den = d00*d11 - d01*d01; ok = np.abs(den) > 1e-12; den[~ok] = 1
    u = (d11*d02 - d01*d12)/den; v = (d00*d12 - d01*d02)/den
    m = ok & (u >= -1e-6) & (v >= -1e-6) & (u + v <= 1 + 1e-6)
    return a[m, 1] + u[m]*v0[m, 1] + v[m]*v1[m, 1]
def ytop(x, z, shapes=None, lo=0.5, hi=3.0):
    ys = [y for k, T in TT.items() if shapes is None or k in shapes for y in yhits(T, x, z) if lo < y < hi]
    return max(ys) if ys else None
def frame(d):
    d = d/np.linalg.norm(d)
    xa = np.cross(d, [0, 1, 0]); xa /= np.linalg.norm(xa)
    za = np.cross(xa, d)
    return np.stack([xa, d, za], 1)   # columns: x, y (= axis), z
cyl = []   # (centre hull, basis hull, h)
rep = []
def knot_tops(x, zk):   # piecewise-linear top line through the knots, >= walk surface + L everywhere along it (raised until it holds)
    h = np.array([ytop(x, z) + L for z in zk])
    zs = np.arange(zk[0], zk[-1] + 1e-9, 0.01)
    need = np.array([ytop(x, z) + L for z in zs])
    for it in range(400):
        line = np.interp(zs, zk, h)
        bad = need - line
        j = int(np.argmax(bad))
        if bad[j] <= 1e-4: break
        i = min(max(np.searchsorted(zk, zs[j]) - 1, 0), len(zk) - 2)
        t = (zs[j] - zk[i])/(zk[i+1] - zk[i])
        h[i] += bad[j]*(1 - t) + 1e-4; h[i+1] += bad[j]*t + 1e-4
    line = np.interp(zs, zk, h)
    return h, (line - need + L)
for col in spec.split(';'):
    xs_, ks = col.split(':', 1)
    x = float(xs_); zk = [float(t) for t in ks.split(',')]
    h, lifts = knot_tops(x, zk)
    zin = zk[0] - 0.14; zout = zk[-1] + 0.14
    P2_ = [(zin, ytop(x, zin) - 0.005)] + list(zip(zk, h)) + [(zout, ytop(x, zout) - 0.005)]
    dirs = [np.array([0, q[1] - p[1], q[0] - p[0]]) for p, q in zip(P2_[:-1], P2_[1:])]
    dirs = [d/np.linalg.norm(d) for d in dirs]
    bends = []
    for i in range(len(dirs)):
        p, q = P2_[i], P2_[i+1]; d = dirs[i]
        B = frame(np.array([0.0, d[1], d[2]]))
        up = B[:, 2] if B[1, 2] > 0 else -B[:, 2]
        a0 = np.array([x, p[1], p[0]]) - up*R; a1 = np.array([x, q[1], q[0]]) - up*R
        ext0 = ext1 = 0.0
        if i > 0:
            th = np.arccos(np.clip(np.dot(dirs[i-1], d), -1, 1)); ext0 = R*np.tan(th/2) + 0.003
        if i < len(dirs) - 1:
            th = np.arccos(np.clip(np.dot(dirs[i+1], d), -1, 1)); ext1 = R*np.tan(th/2) + 0.003; bends.append(np.degrees(th))
        a0 = a0 - d*ext0; a1 = a1 + d*ext1
        cyl.append(((a0 + a1)/2, B, float(np.linalg.norm(a1 - a0))))
    rep.append('column x %+.3f knots z %s: top lift over the walk surface %.3f..%.3f m, bends %s deg (lead-ins from z %.2f and to z %.2f, 5 mm under)' % (x, ','.join('%.2f' % z for z in zk), lifts.min(), lifts.max(), ','.join('%.0f' % b for b in bends), zin, zout))
# proud check: sample the top half of each cylinder; how far it stands over the drawn floor (shape 0) and over the walk surface
# it is added to (all Rear95Ramp shapes: the drawn floor + the approved 95d caps)
worst = [0.0, None]; worst_all = [0.0, None]
for ci, (cen, B, h) in enumerate(cyl):
    for t in np.linspace(-h/2, h/2, 25):
        for ang in np.linspace(-80, 80, 17):
            a = np.radians(ang)
            p = cen + B[:, 1]*t + (B[:, 2]*np.cos(a) + B[:, 0]*np.sin(a))*R * (1 if B[1, 2] > 0 else -1)
            y0 = ytop(p[0], p[2], shapes=[0], lo=0.3)
            ya = ytop(p[0], p[2], lo=0.3)
            if y0 is not None and p[1] - y0 > worst[0]: worst = [p[1] - y0, (ci, np.round(p, 3))]
            if ya is not None and p[1] - ya > worst_all[0]: worst_all = [p[1] - ya, (ci, np.round(p, 3))]
rep.append('cylinders %d, r %.3f, lift %.3f; most proud of the drawn floor (shape 0): %.3f m at cylinder %s; of the walk surface with the 95d caps: %.3f m at %s (rule: <= 0.04)' % (len(cyl), R, L, worst[0], worst[1], worst_all[0], worst_all[1]))
# out: lab dump with the cylinders on the ramp body, and the 95e cap file (cylinders in the ramp body's frame)
maxi = max(s['shape_i'] for s in rr)
caps = []
for i, (cen, B, h) in enumerate(cyl):
    Bw = HB @ B; cw = HB @ cen + Ho
    Bb = RB.T @ Bw; cb = RB.T @ (cw - Ro)
    xf = [round(float(v), 6) for v in list(Bb[:, 0]) + list(Bb[:, 1]) + list(Bb[:, 2]) + list(cb)]
    rec = dict(rr[0]); rec.pop('faces', None)
    rec.update(type='cylinder', radius=R, height=round(h, 5), shape_i=maxi + 1 + i, shape_xf=xf)
    D['shapes'].append(rec)
    caps.append({'kind': 'cylinder', 'node': P['caps'][0]['node'], 'r': R, 'h': round(h, 5), 'xf': xf, 'crease95': True})
D['tag'] = D.get('tag', '') + '+crease95e'
json.dump(D, open(sys.argv[6], 'w'))
P2 = dict(P); P2['caps'] = list(P['caps']) + caps
P2['_comment'] = P['_comment'] + ' #95e (Claude1 12:29Z 8 Dec, PC 01f lip stops): plus %d walk-only CylinderShape3D caps (r %.2f) laid along the bay-floor crease lines at hull x %s (tools/crease95.py), tops %.0f mm over the walk surface: a crouched body riding a crease on the 22 deg cross slope stopped dead at its vertex row (hull (-0.78,1.77,-8.25)).' % (len(caps), R, ', '.join(c.split(':')[0] for c in spec.split(';')), L*1000)
json.dump(P2, open(sys.argv[7], 'w'), indent=1)
txt = '\n'.join(rep)
print(txt)
if len(sys.argv) > 8: open(sys.argv[8], 'w').write(txt + '\n')
