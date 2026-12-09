"""SHELLOPEN ADD3 E2 fix (Claude1 08:36Z 9 Dec: "split the 4 tail-deck tris at the engine_l part boundary (deck hits must not damage the engine)").
Claude2, 9 Dec 2026. Fiction: a video game. In: ADD2b's vulture_e2_shot_v68.json (a71a9a24) + the E2 collision json (69eb44ca).
Every triangle of an ENGINE zone shape (parts 24 / 25) that reaches more than TOL outside its own part is cut by that part's planes: the piece inside
stays with the engine; each piece outside goes by mkmesh.py's rule: the part that holds its centre (the outermost along its normal where parts of
several zones overlap), else the nearest part (outside every part a round today goes on to that part's box). The shapes changed keep their old faces under "lab_tailold" (lab red tailold).
usage: python3 -I tailsplit.py <in shot json> <collision json> <out shot json>"""
import sys, json, base64, hashlib, numpy as np
from scipy.spatial import ConvexHull
src, colp, out = sys.argv[1:4]
d = json.load(open(src)); col = json.load(open(colp)); zones = col['zones']; parts = [np.array(p, float) for p in col['parts']]
assert hashlib.sha256(open(colp, 'rb').read()).hexdigest().startswith('69eb44ca')
eq = [ConvexHull(p).equations for p in parts]
TOL = 0.03
ENG = [i for i, z in enumerate(zones) if z.startswith('ENGINE')]
def dec(s): return np.frombuffer(base64.b64decode(s['faces_b64']), '<f4').astype(float).reshape(-1, 3, 3)
def enc(T): return base64.b64encode(np.asarray(T, '<f4').reshape(-1).tobytes()).decode('ascii')
def sd(e, P): return (P @ e[:, :3].T + e[:, 3]).max(-1)
def clip(poly, n, c):   # split a convex polygon by plane n.x + c <= 0: (inside, outside)
    ins, outs = [], []
    for i in range(len(poly)):
        a, b = poly[i], poly[(i + 1) % len(poly)]; da, db = n @ a + c, n @ b + c
        (ins if da <= 0 else outs).append(a)
        if (da < 0 < db) or (db < 0 < da):
            t = da / (da - db); p = a + t * (b - a); ins.append(p); outs.append(p)
    return ins, outs
def fan(poly):
    return [np.array([poly[0], poly[i], poly[i + 1]]) for i in range(1, len(poly) - 1)]
def area(t): return np.linalg.norm(np.cross(t[1] - t[0], t[2] - t[0])) / 2
def t_exit(e, p, u):
    nu = e[:, :3] @ u; num = -(e[:, :3] @ p + e[:, 3]); m = nu > 1e-9
    return float((num[m] / nu[m]).min()) if m.any() else 1e9
def owner(t):   # mkmesh.py's rule for one piece
    c = t.mean(0); n = np.cross(t[1] - t[0], t[2] - t[0]); n /= max(np.linalg.norm(n), 1e-12)
    D = np.array([sd(e, c) for e in eq]); S = np.nonzero(D <= 0.02)[0]
    if len(S) == 0: return int(D.argmin())   # outside every part: the nearest (today a round there goes on to that part's box)
    if len(S) == 1 or len(set(zones[j] for j in S)) < 2: return int(S[D[S].argmin()])
    best = None
    for u in (n, -n):
        te = np.array([t_exit(eq[j], c, u) for j in S])
        if best is None or te.max() < best[0]: best = (te.max(), S[te.argmax()])
    return int(best[1])
shapes = d['shapes']; byname = {s['name']: s for s in shapes}; bypart = {s['part']: s for s in shapes if s.get('kind') != 'hull' and s['pose'] == 'both'}
old = {}; moved = {}; rep = []
for k in ENG:
    s = bypart[k]; T = dec(s); keep = []; nsplit = 0; out_area = 0.0
    for t in T:
        if sd(eq[k], t).max() <= TOL:
            keep.append(t); continue
        nsplit += 1; poly = [v for v in t]; outs = []
        for e in eq[k]:
            if len(poly) < 3: break
            ins, o = clip(poly, e[:3], e[3])
            if len(o) >= 3: outs.append(o)
            poly = ins
        if len(poly) >= 3: keep += [x for x in fan(poly) if area(x) > 1e-6]
        for o in outs:
            for x in fan(o):
                if area(x) <= 1e-6: continue
                out_area += area(x); j = owner(x)
                (keep if j == k else moved.setdefault(j, [])).append(x)
    old[s['name']] = s['faces_b64']; s['faces_b64'] = enc(keep); rep.append('%s: %d of %d triangles reached > %.0f cm outside the part, cut; %.2f m2 moved out; now %d triangles' % (s['name'], nsplit, len(T), TOL * 100, out_area, len(keep))); s['tris'] = len(keep)
for j, xs in sorted(moved.items()):
    s = bypart[j]; old.setdefault(s['name'], s['faces_b64'])
    T = np.concatenate([dec(s), np.array(xs)]); s['faces_b64'] = enc(T); s['tris'] = len(T)
    rep.append('%s (%s): + %d pieces' % (s['name'], zones[j], len(xs)))
d['lab_tailold'] = {n: {'faces_b64': f, 'tris': int(len(np.frombuffer(base64.b64decode(f), '<f4')) // 9)} for n, f in old.items()}
d['tris_up'] = int(sum(s['tris'] for s in shapes if s.get('kind') != 'hull' and s['pose'] != 'down')); d['tris_down'] = int(sum(s['tris'] for s in shapes if s.get('kind') != 'hull' and s['pose'] != 'up'))
d['_doc'] += (' ADD3 E2 fix (Claude1 08:36Z 9 Dec, tools tailsplit.py): engine-zone triangles that reached past their engine part were cut at the part\'s '
              'planes; the pieces outside went to the part holding them, else the nearest part (the mkmesh.py rule per piece). lab_tailold = the changed shapes before the '
              'cut (lab red REACH_SHOTTRI_CONTROL=tailold).')
json.dump(d, open(out, 'w'), separators=(',', ':'))
print('\n'.join(rep)); print('tris a pose', d['tris_up'], d['tris_down'], 'out', hashlib.sha256(open(out, 'rb').read()).hexdigest()[:8])
