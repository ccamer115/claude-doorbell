# SHELLOPEN_V68 probe truth table (cloud lab): which shot lines does the DRAWN E2 (ramp down, gear down; the two flat quads across the ramp top
# left out = the intended open doorway) leave clear? Game frame = craft frame (the bare probe's stand-in sits at the origin, yaw 0).
import sys, json, hashlib, numpy as np
npz, out = sys.argv[1], sys.argv[2]
d = np.load(npz); T = d['tris'].astype(float); N = d['names']
C = T.mean(1)
AR = np.linalg.norm(np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]), axis=1) / 2
quad = (N == 'AIRFRAME') & (AR > 3.0) & (np.abs(C[:, 0]) <= 1.5) & (C[:, 1] >= 4.2) & (C[:, 1] <= 6.7) & (C[:, 2] >= -3.05) & (C[:, 2] <= -2.75)
print('ramp-top quads left out:', int(quad.sum()), 'triangles, area %.2f m2' % sum(np.linalg.norm(np.cross(t[1]-t[0], t[2]-t[0]))/2 for t in T[quad]))
# thin fittings the cut leaves without collision (as the shell never had them): the 5 cm strip hanging across the doorway (y 4.78-4.83, z 0.8-1.13)
# and the 5 cm ceiling light rails in the bay (|x| 2.08-2.12, y 6.18-6.22)
FIT = [((-1.56, 4.75, 0.77), (1.56, 4.86, 1.16)), ((-2.16, 6.14, -10.05), (-2.04, 6.26, -3.0)), ((2.04, 6.14, -10.05), (2.16, 6.26, -3.0))]
fit = np.zeros(len(T), bool)
for lo, hi in FIT:
    fit |= ((T >= np.array(lo)) & (T <= np.array(hi))).all(2).all(1)
print('thin fittings left out:', int(fit.sum()), 'triangles')
T = T[~(quad | fit)]; N = N[~(quad | fit)]
v0 = T[:, 0]; e1 = T[:, 1] - v0; e2 = T[:, 2] - v0
def first_hit(a, b):
    a = np.asarray(a, float); b = np.asarray(b, float); dd = b - a; L = np.linalg.norm(dd); dr = dd / L
    p = np.cross(dr, e2); det = (e1 * p).sum(1); ok = np.abs(det) > 1e-12
    inv = np.where(ok, 1.0 / np.where(ok, det, 1), 0); s = a - v0
    u = (s * p).sum(1) * inv; q = np.cross(s, e1); v = (q * dr).sum(1) * inv; t = (e2 * q).sum(1) * inv
    m = ok & (u >= 0) & (v >= 0) & (u + v <= 1) & (t > 1e-6) & (t < L)
    if not m.any(): return None
    i = np.nonzero(m)[0][np.argmin(t[m])]
    return float(t[i]), str(N[i])
S = 0.34526
def ramp_y(z): return 3.84 - S * (z + 2.5)
mouth = [[x, round(ramp_y(z), 3), z] for z in (-2.4, -1.3, 0.0, 1.5, 3.0, 5.0, 7.0) for x in (0.0, -1.0, 1.0)]
bay = [[0.0, 4.0, -3.6], [0.0, 4.0, -5.0], [1.5, 4.0, -6.5], [-1.5, 4.0, -4.5], [0.0, 4.0, -8.0], [-1.8, 4.0, -8.6]]
poses = [['mouth'] + p for p in mouth] + [['bay'] + p for p in bay]
rear = []
for ang in range(-60, 61, 15):
    for h in (1.6, 5.0):
        a = np.radians(ang); rear.append([round(30 * np.sin(a), 3), h, round(4 + 30 * np.cos(a), 3)])
rear += [[0.0, 10.0, 60.0], [-20.0, 1.6, 45.0]]
solid = [[25.0, 5.0, -6.0], [-25.0, 5.0, -6.0], [25.0, 1.6, -4.0], [-25.0, 1.6, -8.0], [0.0, 25.0, -6.0], [4.0, 20.0, -9.0], [0.0, 1.6, -40.0], [10.0, 6.0, -35.0]]
aims = [1.6, 1.25, 0.9, 0.5]
STOP = 0.30   # the line is judged up to 0.30 m short of the aim point (the capsule's radius is 0.35: the round meets the body first)
EDGE = 0.04  # a line clear by less than 4 cm of a drawn face is 'e' (edge): the NO INVISIBLE WALLS tolerance (caps within 4 cm of a visible edge)
def _perp(dr):
    u = np.cross(dr, [0, 1, 0]); u = u / np.linalg.norm(u) if np.linalg.norm(u) > 1e-6 else np.array([1.0, 0, 0])
    return u, np.cross(dr, u)
def judge(a, tgt, stop=STOP):
    a = np.asarray(a, float); tgt = np.asarray(tgt, float); L = np.linalg.norm(tgt - a); dr = (tgt - a) / L
    b = a + dr * (L - stop)
    h = first_hit(a, b)
    if h is not None:
        return 'r' if h[1] == 'RAMP' else 'b'
    u, w = _perp(dr)
    for o in (u * EDGE, -u * EDGE, w * EDGE, -w * EDGE):
        if first_hit(a + o, b + o) is not None:
            return 'e'
    return 'c'
lines = {}
for kind, shooters in (('rear', rear), ('solid', solid)):
    row = []
    for p in poses:
        feet = np.array(p[1:]); s = ''
        for sh in shooters:
            for ah in aims:
                s += judge(sh, feet + [0, ah, 0])
        row.append(s)
    lines[kind] = row
# the player's own rounds out: from the eye (feet + 1.6) to boards behind the craft (z 35) and beside it (x +-30)
targets = [[x, y, 35.0] for x in range(-12, 13, 3) for y in (0.5, 2.0, 3.5, 5.0, 6.5, 8.0)] + [[s * 30.0, y, z] for s in (-1, 1) for y in (1.0, 3.0) for z in (2.0, 6.0)]
outs = []
for p in poses:
    eye = np.array(p[1:]) + [0, 1.6, 0]; s = ''
    for t in targets:
        t = np.array(t, float); dd = t - eye; L = np.linalg.norm(dd)
        s += judge(eye + dd / L * 0.36, t, 0.0)
    outs.append(s)
sha = hashlib.sha256(open(npz, 'rb').read()).hexdigest()
doc = ("SHELLOPEN_V68 probe truth (Claude2, 9 Dec 2026): for each pose (feet, craft frame) and each shooter x aim height (feet + 1.6/1.25/0.9/0.5), "
       "'c' = the drawn E2 (ramp down, gear down, the two flat quads across the ramp top left out: the intended open doorway; the thin strip across the doorway and the bay's ceiling light rails left out: no collision for them) leaves the line clear up to 0.30 m short "
       "of the aim point (and so do 4 lines 4 cm beside it), 'e' = clear but within 4 cm of a drawn face (edge: not gated), 'b' = drawn hull in the way, 'r' = only the drawn ramp plate in the way (it has no shot collider, before or after). out: the player's eye "
       "(feet + 1.6) to each target. Model trebuchet_e2.glb (TRB_E2_GR) posed by tools/glbtris.py RAMP_OPEN,GEAR_DEPLOY at the last key.")
json.dump({'_doc': doc, 'model_npz_sha256': sha, 'stop_m': STOP, 'poses': poses, 'rear': rear, 'solid': solid, 'aims': aims, 'lines': lines,
           'targets': targets, 'out': outs}, open(out, 'w', newline='\n'), indent=0)
for kind in ('rear', 'solid'):
    for gname in ('mouth', 'bay'):
        rows = [r for p, r in zip(poses, lines[kind]) if p[0] == gname]; allc = ''.join(rows)
        print(kind, gname, 'lines', len(allc), 'clear', allc.count('c'), 'edge', allc.count('e'), 'hull', allc.count('b'), 'ramp only', allc.count('r'))
for gname in ('mouth', 'bay'):
    allc = ''.join(r for p, r in zip(poses, outs) if p[0] == gname)
    print('out', gname, 'lines', len(allc), 'clear', allc.count('c'), 'edge', allc.count('e'), 'hull', allc.count('b'), 'ramp only', allc.count('r'))
