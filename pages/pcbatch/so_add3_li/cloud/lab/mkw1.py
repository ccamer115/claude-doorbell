"""SHELLOPEN ADD3: a walk-in craftw1 craft's shot-only hull from its drawn model (Claude2, 9 Dec 2026; the Drawbridge builder d77/mkd77.py made generic).
Fiction: a video game. usage: mkw1.py <craft id> <glb> <collision json> <out json> [tol m]
In: the craft's package glb and its collision json (craftw1 hitbox parts + zones). Out: data json (shapes in their MOVING GROUP's node frame) + stats.
- relief (meshes whose name matches the craft's relief rule; none for the Longsword: its meshes are per material) is left out;
- each closed, compact, solid bit (>= 24 tris, volume / hull volume >= 0.75, <= 3 m, hull <= 5 cm past it) becomes one convex hull of its points;
- the rest stays triangles (both faces), decimated per mesh by qem2.py at 2 cm (outlines only slide along themselves);
- every mesh belongs to its nearest moving ancestor (the nodes the craft's package clips animate; else the model root): the shot body's shape for
  (group, part) follows that node every physics tick;
- zone per triangle (rest pose = clips at 0: ramp and doors shut, game frame) = the zone of the collision part round its centre (inside parts of
  several zones: the outermost along its normal), else the nearest part; triangles over 3 m whose corners lie in parts of other zones are split."""
import sys, json, base64, hashlib, numpy as np
sys.path.insert(0, '/home/user/w/shell/add3/db')
from glbpose import Glb, G, xf
from classify import classify
from scipy.spatial import ConvexHull
import qem2
from ptdist import nearest
HULL_OVER = 0.05   # a convex hull may reach at most 5 cm past its drawn bit (sampled on the hull surface; a ring's or bearing's hole stays a hole)
SPLIT_DEPTH = int(__import__('os').environ.get('D77_SPLIT_DEPTH', '4'))    # a triangle longer than SPLIT_MIN whose corners lie in parts of different zones is split 1 -> 4, up to 4 times (zones follow part edges)
SPLIT_MIN = float(__import__('os').environ.get('D77_SPLIT_MIN', '3.0'))
rng = np.random.default_rng(3)
def overreach(Tc):
    P = Tc.reshape(-1, 3); H = ConvexHull(P); S = P[H.simplices]
    a = np.linalg.norm(np.cross(S[:, 1] - S[:, 0], S[:, 2] - S[:, 0]), axis=1); k = rng.choice(len(S), 600, p=a / a.sum())
    r1 = np.sqrt(rng.random(600)); r2 = rng.random(600)
    Q = (1 - r1)[:, None] * S[k, 0] + (r1 * (1 - r2))[:, None] * S[k, 1] + (r1 * r2)[:, None] * S[k, 2]
    dd = nearest(Q, Tc, h=0.05, cap=0.6); return float(np.where(np.isfinite(dd), dd, 0.6).max())
CFG = {'longsword': {'root': 'Longsword', 'clips': ['RAMP_OPEN', 'BAY_OPEN'], 'extra': [], 'relief': None, 'col_res': 'res://assets/v66/craftw1/longsword-collision.json',
                     'what': 'the C709 Longsword (Bombard)', 'strip': [('AIRFRAME_Service_olive', [-1.75, 2.75, 9.55], [1.75, 4.4, 9.65])], 'movers': 'the RAMP_OPEN and BAY_OPEN clips (RAMP, BAY_DOOR_L, BAY_DOOR_R)'},
       'lich': {'root': 'Lich', 'clips': ['MODE_TO_FLIGHT', 'BOARD_EXTEND', 'LIFT_DOWN'], 'extra': [], 'relief': None, 'col_res': 'res://assets/v66/craftw1/lich-collision.json',
                'what': 'the Lich', 'strip': [], 'tol_moving': 0.02, 'movers': 'the MODE_TO_FLIGHT, BOARD_EXTEND and LIFT_DOWN clips vehsweep clips.gd plays (PIVOT_ENGINE_L, PIVOT_ENGINE_R, BOARD_DOOR, GRAVLIFT)'}}
CRAFT = sys.argv[1]; C_ = CFG[CRAFT]; ROOT = C_['root']
GLB, COL, OUT = sys.argv[2:5]
TOL = float(sys.argv[5]) if len(sys.argv) > 5 else 0.02
TOL_M = C_.get('tol_moving')   # Lich: the moving groups' meshes (bridge, lift, engines: thin plates where players board) at their own, finer tolerance
HULL_MAX = float(__import__('os').environ.get('SHOT_HULL_MAX', '3.0'))   # ADD3 Lich: a closed solid bit up to this size (m) becomes a hull (was 3.0: the D77's 3.09 m launcher journal stayed triangles and a grazing round slipped its decimated rim)
WELD = __import__('os').environ.get('SHOT_WELD', '0') == '1'   # ADD3 Lich (Claude1 11:18Z): merge by distance (0.1 mm) on each triangle shape
from weld import weld
g = Glb(GLB); cl = classify(g, max_m=HULL_MAX, relief=C_['relief'])
POSE0 = {}   # rest = every clip at its start (the probe's REST; the Lich's MODE_TO_FLIGHT starts at hover, not at the node's default)
for c_ in C_['clips']:
    for n_, d_ in g.sample(c_, 0.0).items(): POSE0.setdefault(n_, {}).update(d_)
W = g.pose(POSE0)
mv = g.movers(C_['clips'], C_['extra']) | {g.idx[ROOT]}
def grp(i):
    k = i
    while k not in mv: k = g.parent[k]
    return k
col = json.load(open(COL)); zones = col['zones']; parts = [np.array(p, float) for p in col['parts']]
eq = [ConvexHull(p).equations for p in parts]; zs_ = np.array(zones)
def owner(C, NRM=None):
    D = np.stack([(C @ e[:, :3].T + e[:, 3]).max(1) for e in eq], 1); k = D.argmin(1)
    if NRM is None: return k
    INS = D <= 0.02
    def t_exit(e, p, u):
        nu = e[:, :3] @ u; num = -(e[:, :3] @ p + e[:, 3]); m = nu > 1e-9
        return float((num[m] / nu[m]).min()) if m.any() else 1e9
    for i in np.nonzero(INS.sum(1) > 1)[0]:
        S = np.nonzero(INS[i])[0]
        if len(set(zs_[S])) < 2: continue
        best = None
        for u in (NRM[i], -NRM[i]):
            te = np.array([t_exit(eq[j], C[i], u) for j in S])
            if best is None or te.max() < best[0]: best = (te.max(), S[te.argmax()])
        k[i] = best[1]
    return k
acc = {}   # (group, part) -> list of (n,3,3) in group frame
hulls = []; stats = {'relief_tris': 0, 'tris_in': 0, 'tris_out': 0, 'hull_over': 0, 'hull_src_tris': 0}
for i, v in sorted(cl.items()):
    T = g.mesh_tris(i)
    if v[0] == 'relief': stats['relief_tris'] += len(T); continue
    k = grp(i); Mg = np.linalg.inv(W[k]) @ W[i]; Mw = G @ W[i]
    for sm, slo, shi in C_.get('strip', []):   # the game's lsstrip / vulfix quads (vulmodel.gd: mesh-local box, centre inside = not drawn): left out here too
        if g.name[i] == sm:
            cc = T.mean(1); dr = ((cc >= np.array(slo)) & (cc <= np.array(shi))).all(1); stats['stripped'] = stats.get('stripped', 0) + int(dr.sum())
            keep = np.nonzero(~dr)[0]; v = (v[0], [np.intersect1d(c, keep) for c in v[1]], [c for c in v[2] if np.isin(c, keep).all()])
    over = [c for c in v[2] if overreach(T[c]) > HULL_OVER]
    if over: stats['hull_over'] = stats.get('hull_over', 0) + len(over); stats.setdefault('hull_over_meshes', []).append(g.name[i])
    tri_c = list(v[1]) + over; hull_c = [c for c in v[2] if not any(c is o for o in over)]
    if tri_c:
        Tt = T[np.concatenate(tri_c)]; A = qem2.decimate(Tt, TOL_M if (TOL_M is not None and grp(i) != g.idx[ROOT]) else TOL); stats['tris_in'] += len(Tt); stats['tris_out'] += len(A)
        if len(A):
            Aw = xf(Mw, A)
            for depth in range(SPLIT_DEPTH + 1):   # split triangles whose corners and centre are not all in one zone
                C = Aw.mean(1); N = np.cross(Aw[:, 1] - Aw[:, 0], Aw[:, 2] - Aw[:, 0]); N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
                pk = owner(C, N)
                if depth == SPLIT_DEPTH: break
                zc = np.stack([zs_[owner(Aw[:, q] + 0.25 * (C - Aw[:, q]), N)] for q in range(3)], 1); Lmax = np.max(np.linalg.norm(Aw - np.roll(Aw, 1, axis=1), axis=2), axis=1); mix = (zc != zs_[pk][:, None]).any(1) & (Lmax > SPLIT_MIN)
                if not mix.any(): break
                X = Aw[mix]; m01 = (X[:, 0] + X[:, 1]) / 2; m12 = (X[:, 1] + X[:, 2]) / 2; m20 = (X[:, 2] + X[:, 0]) / 2
                sub = np.concatenate([np.stack([X[:, 0], m01, m20], 1), np.stack([m01, X[:, 1], m12], 1), np.stack([m20, m12, X[:, 2]], 1), np.stack([m01, m12, m20], 1)])
                stats['split'] = stats.get('split', 0) + int(mix.sum()); Aw = np.concatenate([Aw[~mix], sub])
            stats['tris_zoned'] = stats.get('tris_zoned', 0) + len(Aw)
            Ag = xf(np.linalg.inv(G @ W[k]), Aw)
            for p in np.unique(pk): acc.setdefault((k, int(p)), []).append(Ag[pk == p])
    for c in hull_c:
        P = T[c].reshape(-1, 3); stats['hull_src_tris'] += len(c)
        H = ConvexHull(P); V = P[H.vertices]; Vw = xf(Mw, V); pk = int(owner(Vw.mean(0)[None])[0])
        hulls.append({'group': k, 'part': pk, 'mesh': g.name[i], 'pts': xf(Mg, V), 'hull_tris': int(len(H.simplices))})
b64 = lambda a: base64.b64encode(np.asarray(a, np.float32).tobytes()).decode()
gl = sorted(set([k for k, _ in acc] + [h['group'] for h in hulls]), key=lambda k: (k != g.idx[ROOT], g.name[k]))
gi = {k: n for n, k in enumerate(gl)}
shapes = []
for (k, p), L in sorted(acc.items(), key=lambda x: (gi[x[0][0]], x[0][1])):
    F = np.concatenate(L)
    if WELD:
        F, mv_, dr_ = weld(F); stats['weld_moved'] = stats.get('weld_moved', 0) + mv_; stats['weld_dropped'] = stats.get('weld_dropped', 0) + dr_
    shapes.append({'name': '%s|part_%d' % (g.name[k], p), 'group': gi[k], 'part': p, 'zone': zones[p], 'kind': 'tri', 'tris': int(len(F)),
                   'centre': parts[p].mean(0).round(4).tolist(), 'faces_b64': b64(F.reshape(-1, 3))})
for n, h in enumerate(sorted(hulls, key=lambda h: (gi[h['group']], h['part'], h['mesh']))):
    shapes.append({'name': '%s|hull_%d|%s' % (g.name[h['group']], n, h['mesh']), 'group': gi[h['group']], 'part': h['part'], 'zone': zones[h['part']],
                   'kind': 'hull', 'tris': 0, 'hull_tris': h['hull_tris'], 'points': int(len(h['pts'])), 'centre': parts[h['part']].mean(0).round(4).tolist(),
                   'points_b64': b64(h['pts'])})
groups = []
for k in gl:
    R = G @ W[k]   # the group node in the craft frame at rest (glTF scene -> game: the tscn Model turn); the probe checks Godot gives the same
    groups.append({'node': g.name[k], 'rest': np.r_[R[:3, :3].T.reshape(-1), R[:3, 3]].round(6).tolist()})
ntri = sum(s['tris'] for s in shapes)
d = {'_doc': 'SHELLOPEN ADD3 (Claude2, 9 Dec 2026; Claude1 08:35Z + 10:13Z 9 Dec): %s SHOT-ONLY hull, its drawn model (glb sha %s, %d triangles; '
     'relief left out: %d triangles), closed compact bits as %d convex hulls (kind hull, points_b64), the rest as %d triangles (both faces; decimated per mesh '
     'at %s, outlines kept). Shapes are in their GROUP node\'s frame (groups[]: the nodes %s animate, plus the root %s) and follow that node every '
     'physics tick. One shape per (group, collision part): each triangle goes to the part round it (the outermost along its normal where parts of several '
     'zones overlap), else the nearest; its zone and centre are that part\'s, as the craftw1 loader and airdmg read them today. groups[].rest = the node\'s '
     'transform in the craft frame at the rest pose (basis columns x, y, z, origin).' % (C_['what'], hashlib.sha256(open(GLB, 'rb').read()).hexdigest()[:8], sum(len(g.mesh_tris(i)) for i in cl), stats['relief_tris'], len(hulls), ntri, ('%.0f cm' % (TOL * 100)) + ('' if TOL_M is None else '; the moving groups\' meshes at %.0f cm' % (TOL_M * 100)), C_['movers'], ROOT),
     'craft': CRAFT, 'model_root': ROOT, 'collision': C_['col_res'],
     'collision_sha256': hashlib.sha256(open(COL, 'rb').read()).hexdigest(), 'parts': len(parts), 'glb_sha256': hashlib.sha256(open(GLB, 'rb').read()).hexdigest(),
     'tris': ntri, 'hulls': len(hulls), 'groups': groups, 'shapes': shapes}
json.dump(d, open(OUT, 'w'), separators=(',', ':'))
print(json.dumps(stats), 'shapes', len(shapes), 'tri shapes', sum(s['kind'] == 'tri' for s in shapes), 'hulls', len(hulls), 'groups', len(groups), 'tris', ntri)
import collections; print('zones (tris)', dict(collections.Counter({z: sum(s['tris'] for s in shapes if s['zone'] == z) for z in set(zones)})))
