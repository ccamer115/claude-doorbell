"""SHELLOPEN ADD3 craftw1 probe lines (craft frame = game frame, metres; front -Z). Claude2 9 Dec 2026. Fiction: a video game.
usage: gen_w1_lines.py <craft> <glb> <out json>. Lich: mouth = from over the extended boarding bridge through the left-wall doorway into the
troop bay; lift = up the grav-lift shaft through the bridge. Longsword sets: mouth (from behind and below the belly ramp into the ramp well under the drawn well ceiling (y 3.6), the stair and the hall), bombbay (from
below into the bomb bay), bay (between points aboard), eye (from points aboard outward, 40 directions, 30 m), out (1500 seeded random lines through
the craft's box + 1500 aimed at seeded points on the drawn surface, 60 m long), own (bomb muzzles down, the cockpit outward). Points aboard were
picked enclosed (rays in 6 directions meet the drawn model) with 0.4-1.15 m clearance. Truth classes are decided in Godot from the full drawn model
at each pose (the probe), not here."""
import json, sys, numpy as np
sys.path.insert(0, '/home/user/w/shell/add3/db')
from glbpose import Glb, G, xf
CR, GLB, OUT = sys.argv[1:4]
rng = np.random.default_rng(68)
r = lambda a: np.round(np.asarray(a, float), 3).tolist()
CFG = {'longsword': {
    'bay': [[0, 3.15, 0.5], [0, 4.4, -1.0], [0, 4.4, 2.0], [0.4, 4.4, 4.0], [0, 4.6, -3.5], [0, 5.0, -6.5], [0, 5.9, -11.5], [0, 5.9, -15.5], [0, 5.9, -19.5], [0.6, 6.4, -13.5],
            [0, 5.6, -24.5], [0.6, 5.6, -24.5], [-0.6, 5.6, -24.5]],
    'mouth_from': [[x, y, z] for x in (-1.2, -0.6, 0.0, 0.6, 1.2) for y in (0.3, 1.0, 1.7, 2.4) for z in (8.0, 11.0)],
    'mouth_to': [[0, 3.1, -1.5], [0, 3.1, 0.5], [0, 3.2, 2.5], [0.6, 3.1, -1.0], [-0.6, 3.1, -1.0], [0, 3.2, 4.0], [0, 4.6, -3.5], [0, 5.9, -11.5]],
    'bomb_to': [[x, 3.55, z] for x in (-1.2, -0.4, 0.4, 1.2) for z in (-19.5, -17.0, -14.5, -12.0, -10.5)],
    'bomb_from_y': -3.0,
    'own': [[[0.82, 3.0, -12.4], [0.82, -20.0, -12.4]], [[-0.82, 3.0, -12.4], [-0.82, -20.0, -12.4]], [[0.82, 3.0, -17.6], [0.82, -20.0, -17.6]],
            [[-0.82, 3.0, -17.6], [-0.82, -20.0, -17.6]], [[0, 5.6, -24.5], [0, 5.6, -80.0]], [[0, 5.6, -24.5], [40.0, 5.6, -24.5]],
            [[0, 5.6, -24.5], [-40.0, 5.6, -24.5]], [[0, 5.6, -24.5], [0, 40.0, -24.5]]]},
    'lich': {   # the boarding bridge slides 8 m out of the left-wall doorway (x -17.5, z 13.8-19.4, y 14.9-18.4); the grav lift in it drops 14.9 m to the ground
    'bay': [[-12, 16.6, 4], [-12, 16.6, 16], [-12, 16.6, 28], [-6, 16.6, 10], [0, 16.6, 4], [0, 16.6, 16], [0, 16.6, 28], [6, 16.6, 22], [12, 16.6, 4], [12, 16.6, 16],
            [12, 16.6, 28], [0, 15.9, -3], [0, 16.6, -15], [0, 16.6, -27], [0, 17.9, -39], [1.5, 17.2, -43], [-1.5, 17.2, -43]],
    'mouth_from': [[x, y, z] for x in (-24.0, -28.5, -33.0) for y in (15.7, 16.5, 17.3) for z in (14.6, 16.6, 18.6)],
    'mouth_to': [[-12, 16.0, 15.5], [-12, 16.8, 17.5], [-6, 16.4, 16.6], [0, 16.4, 16.6], [-12, 16.4, 16.6]],
    'lift': [[[x, 0.8, z], [x, 21.0, z]] for x in (-33.5, -31.75, -30.0) for z in (15.2, 16.6, 18.0)] +
            [[[x, 0.8, z], [x + 1.2, 21.0, z + 0.6]] for x in (-33.5, -31.75) for z in (15.2, 16.6)],
    'own': [[[0, 11.0, -51.3], [0, -10.0, -100.0]], [[19.2, 17.0, 9.8], [70.0, 17.0, 9.8]], [[-19.2, 17.0, 9.8], [-70.0, 17.0, 9.8]],
            [[15.0, 15.4, -21.31], [15.0, 15.4, -80.0]], [[-15.0, 15.4, -21.31], [-15.0, 15.4, -80.0]], [[0.45, 10.45, 13.61], [0.45, -40.0, 13.61]],
            [[0, 17.44, -40.0], [0, 17.44, -100.0]], [[0, 17.44, -40.0], [0, 60.0, -40.0]]]}}
c = CFG[CR]
bay = c['bay']
mouth = [[a, b] for a in c['mouth_from'] for b in c['mouth_to']]
bomb = [[[p[0] + dx, c['bomb_from_y'], p[2] + dz], p] for p in c['bomb_to'] for dx in (-0.3, 0.3) for dz in (-1.0, 1.0)] if 'bomb_to' in c else []
bayl = [[bay[i], bay[j]] for i in range(len(bay)) for j in range(i + 1, len(bay))]
k = np.arange(40) + 0.5; phi = np.arccos(1 - 2 * k / 40); th = np.pi * (1 + 5 ** 0.5) * k
D = np.c_[np.cos(th) * np.sin(phi), np.cos(phi), np.sin(th) * np.sin(phi)]
eye = [[b, (np.array(b) + 30 * d).tolist()] for b in bay[::2] for d in D]
g = Glb(GLB); W = g.pose(); T = np.concatenate([xf(G @ W[i], g.mesh_tris(i)) for i in range(g.n) if 'mesh' in g.j['nodes'][i]])
lo = T.reshape(-1, 3).min(0) - 1.0; hi = T.reshape(-1, 3).max(0) + 1.0
P = lo + rng.random((1500, 3)) * (hi - lo); U = rng.normal(size=(1500, 3)); U /= np.linalg.norm(U, axis=1, keepdims=True)
out = [[(p - 30 * u).tolist(), (p + 30 * u).tolist()] for p, u in zip(P, U)]
A = np.linalg.norm(np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]), axis=1); kk = rng.choice(len(T), 1500, p=A / A.sum())
r1 = np.sqrt(rng.random(1500)); r2 = rng.random(1500)
S = (1 - r1)[:, None] * T[kk, 0] + (r1 * (1 - r2))[:, None] * T[kk, 1] + (r1 * r2)[:, None] * T[kk, 2]
U = rng.normal(size=(1500, 3)); U /= np.linalg.norm(U, axis=1, keepdims=True)
out += [[(p - 30 * u).tolist(), (p + 30 * u).tolist()] for p, u in zip(S, U)]
d = {'_doc': __doc__, 'craft': CR, 'bay_points': r(bay), 'mouth': r(mouth), 'bombbay': r(bomb), 'bay': r(bayl), 'eye': r(eye), 'out': r(out), 'own': r(c['own'])}
if 'lift' in c: d['lift'] = r(c['lift'])   # Lich: the grav-lift shaft through the bridge (open with the lift down)
if not bomb: del d['bombbay']
json.dump(d, open(OUT, 'w'), separators=(',', ':'))
print({k: len(v) for k, v in d.items() if isinstance(v, list)})
