"""SHELLOPEN ADD2b: the E2's shot-only trimesh from the drawn hull (Claude2, 9 Dec 2026). Fiction: a video game.
Keeps every drawn triangle except the landing gear and the fan rotors (each of those becomes convex hulls: gear = one per closed bit of each drawn piece, rotor = its spinning disc); RAMP in both poses.
Zone per triangle = the zone of the original convex part (collision json 69eb44ca) that contains its centre (inside parts of several zones: the one that
reaches furthest out along the triangle's normal, as a round coming in meets today), else the nearest part.
Out: data json (base64 float32 faces per shape) + stats."""
import sys, json, base64, hashlib, numpy as np
from scipy.spatial import ConvexHull
W = '/home/user/w/shell'
COL = W + '/lab/tree/assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json'
rest = np.load(W + '/drawn_rest.npz'); opn = np.load(W + '/drawn_rampopen.npz')
TU, TD, N = rest['tris'], opn['tris'], rest['names']
assert (N == opn['names']).all()
same = np.all(np.abs(TU - TD) < 1e-6, axis=(1, 2))
print('tris', len(N), 'differ between poses', int((~same).sum()), 'names of those', sorted(set(str(n) for n in N[~same])))
gear = np.array([str(n).startswith(('OLEO', 'GEAR_', 'TORQUE_LINK')) for n in N]); rot = np.array([str(n).startswith('FAN_ROTOR') for n in N])
ramp = np.array([str(n) == 'RAMP' for n in N])
# as the probe truth (truth/gen_lines.py): the two flat quads across the ramp top (the intended open doorway) and the thin fittings the shell never
# had (the 5 cm strip across the doorway, the bay's 5 cm ceiling light rails) are not in the shot hull either
C0 = TD.mean(1); AR = np.linalg.norm(np.cross(TD[:, 1] - TD[:, 0], TD[:, 2] - TD[:, 0]), axis=1) / 2
quad = (N == 'AIRFRAME') & (AR > 3.0) & (np.abs(C0[:, 0]) <= 1.5) & (C0[:, 1] >= 4.2) & (C0[:, 1] <= 6.7) & (C0[:, 2] >= -3.05) & (C0[:, 2] <= -2.75)
FIT = [((-1.56, 4.75, 0.77), (1.56, 4.86, 1.16)), ((-2.16, 6.14, -10.05), (-2.04, 6.26, -3.0)), ((2.04, 6.14, -10.05), (2.16, 6.26, -3.0))]
fit = np.zeros(len(TD), bool)
for lo_, hi_ in FIT:
    fit |= ((TD >= np.array(lo_)) & (TD <= np.array(hi_))).all(2).all(1)
keep = ~gear & ~rot & ~quad & ~fit
assert not (keep & ~same & ~ramp).any(), 'a kept non-ramp triangle moves between poses'
col = json.load(open(COL)); zones = col['zones']; parts = [np.array(p, float) for p in col['parts']]
csha = hashlib.sha256(open(COL, 'rb').read()).hexdigest()
eq = [ConvexHull(p).equations for p in parts]
def zone_of(pts):
    # signed distance to each part (max over its planes); inside = <= 0; pick the part with the smallest value
    d = np.stack([(pts @ e[:, :3].T + e[:, 3]).max(1) for e in eq], 1)
    k = d.argmin(1); return k, d[np.arange(len(pts)), k]
C = TU.mean(1); k, dk = zone_of(C)
# a triangle inside several overlapping parts of different zones: the part a round coming in along the triangle's normal meets first today (the part
# that reaches furthest out along that side; the side = the normal direction that leaves those parts soonest)
Dall = np.stack([(C @ e[:, :3].T + e[:, 3]).max(1) for e in eq], 1); INS = Dall <= 0.02
NRM = np.cross(TU[:, 1] - TU[:, 0], TU[:, 2] - TU[:, 0]); NRM /= np.maximum(np.linalg.norm(NRM, axis=1, keepdims=True), 1e-12)
def t_exit(e, p, u):
    nu = e[:, :3] @ u; num = -(e[:, :3] @ p + e[:, 3]); m = nu > 1e-9
    return float((num[m] / nu[m]).min()) if m.any() else 1e9
zs_ = np.array(zones); n_multi = 0
for i in np.nonzero(INS.sum(1) > 1)[0]:
    S = np.nonzero(INS[i])[0]
    if len(set(zs_[S])) < 2: continue
    n_multi += 1; best = None
    for u in (NRM[i], -NRM[i]):
        te = np.array([t_exit(eq[j], C[i], u) for j in S])
        if best is None or te.max() < best[0]: best = (te.max(), S[te.argmax()])
    k[i] = best[1]
print('triangles inside parts of more than one zone (zone = the outermost part along the normal):', n_multi)
pz = np.array([zones[i] for i in k], dtype=object)
pz[ramp] = zones[4]
pid = k.copy(); pid[ramp] = 4
shapes = []
def add(name, part, zone, pose, T):
    f = T.reshape(-1, 3).astype('<f4')
    cen = parts[part].mean(0)   # the original part's centre (airdmg piece_local: the centre of its points)
    shapes.append({'name': name, 'part': int(part), 'zone': zone, 'pose': pose, 'tris': int(len(T)), 'centre': cen.round(4).tolist(),
                   'faces_b64': base64.b64encode(f.tobytes()).decode('ascii')})
for p_ in range(len(parts)):
    m = keep & ~ramp & (pid == p_)
    if m.any(): add('part_%d' % p_, p_, zones[p_], 'both', TU[m])
add('ramp_up', 4, zones[4], 'up', TU[keep & ramp]); add('ramp_down', 4, zones[4], 'down', TD[keep & ramp])
# the landing gear and the fan rotors as convex hulls (one per drawn piece; Godot ConvexPolygonShape3D, not triangles): today's convex shell has 4
# gear-foot boxes (zone '' = hull) and the engine parts round the rotors; the shot body keeps a drawn-size stand-in for each (a spinning rotor = its disc)
from scipy.sparse.csgraph import connected_components
from scipy.sparse import coo_matrix
def comps(P):   # a drawn gear piece's separate closed bits (shared vertices = one bit)
    u, inv = np.unique(np.round(P, 5), axis=0, return_inverse=True); t = inv.ravel().reshape(-1, 3)
    r = np.r_[t[:, 0], t[:, 1], t[:, 2]]; c = np.r_[t[:, 1], t[:, 2], t[:, 0]]
    n, lab = connected_components(coo_matrix((np.ones(len(r)), (r, c)), shape=(len(u), len(u))), directed=False)
    return [u[lab == k] for k in range(n)]
hulls = []
for nm in sorted(set(str(n) for n in N[gear | rot])):
    m = N == nm
    assert np.all(np.abs(TU[m] - TD[m]) < 1e-6), nm + ' moves between ramp poses'
    P = TU[m].reshape(-1, 3)
    is_gear = nm.startswith(('OLEO', 'GEAR_', 'TORQUE_LINK'))
    for j, Q in enumerate(comps(P) if is_gear else [P]):   # gear: a hull per closed bit (tight); rotor: one hull = its spinning disc
        H = ConvexHull(Q, qhull_options='QJ' if len(Q) < 6 else ''); V = Q[np.unique(H.simplices)]
        kk, _ = zone_of(V.mean(0)[None])
        zn = '' if is_gear else zones[kk[0]]
        hulls.append({'name': 'hull_' + nm.lower() + ('_%d' % j if is_gear else ''), 'part': -1 if zn == '' else int(kk[0]), 'zone': zn, 'pose': 'both', 'kind': 'hull',
                      'tris': 0, 'hull_tris': int(len(H.simplices)), 'points': int(len(V)), 'centre': V.mean(0).round(4).tolist(),
                      'points_b64': base64.b64encode(V.astype('<f4').tobytes()).decode('ascii')})
shapes += hulls
tot_up = sum(s['tris'] for s in shapes if s['pose'] in ('both', 'up')); tot_dn = sum(s['tris'] for s in shapes if s['pose'] in ('both', 'down'))
lo = TU[keep].reshape(-1, 3).min(0); hi = TU[keep].reshape(-1, 3).max(0)
out = {'_doc': 'SHELLOPEN_V68 ADD2b (Claude2, 9 Dec 2026; Claude1 07:17Z/07:38Z 9 Dec): the Trebuchet E2\'s SHOT-ONLY hull, the drawn E2 mesh as triangles in the craft frame '
       '(both faces), the landing gear pieces and the 4 fan rotors as convex hulls (kind hull, points_b64; gear zone empty = hull as today\'s gear-foot boxes, a rotor its engine part\'s zone), without the two flat quads across the ramp top (the intended open doorway) and the thin fittings the shell never had (the doorway strip, the bay\'s ceiling light rails), as the probe truth. One shape per original convex part (each triangle goes to the part round it, the outermost along its normal where parts of several zones overlap, else the nearest; '
       'its zone and centre are that part\'s, as airdmg reads them today), the ramp in its shut and lowered poses (swapped with the shell at the ramp clip\'s midpoint). '
       'faces_b64 = little-endian float32 x,y,z per vertex, 3 vertices per triangle. Built by mkmesh.py from the drawn mesh.',
       'craft': 'trebuchet_e2', 'collision_sha256': csha, 'tris_up': tot_up, 'tris_down': tot_dn, 'aabb': [lo.round(3).tolist(), (hi - lo).round(3).tolist()],
       'hulls': {'count': len(hulls), 'points': sum(h['points'] for h in hulls), 'faces': sum(h['hull_tris'] for h in hulls)}, 'left_out': {'gear': int(gear.sum()), 'fan_rotors': int(rot.sum()), 'ramp_top_quads': int(quad.sum()), 'thin_fittings': int((fit & ~gear & ~rot & ~quad).sum())}, 'shapes': shapes}
json.dump(out, open(sys.argv[1], 'w'), separators=(',', ':'))
print(len(shapes), 'shapes', len(hulls), 'hulls', {s['name']: s['tris'] for s in shapes if s.get('kind') != 'hull'}, 'up', tot_up, 'down', tot_dn, 'left out', out['left_out'])
print('zone inside-part fraction', float((dk[keep] <= 0.02).mean()).__round__(3), 'max dist to part', float(dk[keep].max()).__round__(2))
