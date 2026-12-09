"""ADD2b probe truth add-on (Claude2, 9 Dec 2026). Fiction: a video game. The shot hull (vulture_e2_shot_v68.json) = the drawn triangles minus the ramp-top
quads and thin fittings (the truth leaves those out too) plus convex hulls for the gear pieces and fan rotors. Per ramp state, from that hull:
skip = truth 'b' lines (and region lines with a drawn hit) that the hull lets past (no hull face within 12 cm past the drawn hit / before the aim point):
the probe reports them instead of calling them holes; over = 'c'/'e' truth lines the hull stops (a hull bigger than the drawn piece). Out: so_shottri_68.json."""
import sys, json, base64, numpy as np
from scipy.spatial import ConvexHull
W = '/home/user/w/shell'; LAB = W + '/lab/tree'
SH = json.load(open(sys.argv[2] if len(sys.argv) > 2 else W + '/add2b/src/data/v68/shottri/vulture_e2_shot_v68.json'))
def tris(pose):
    out = []; nm = []
    for s in SH['shapes']:
        if s['pose'] not in ('both', pose): continue
        if s.get('kind') == 'hull':
            V = np.frombuffer(base64.b64decode(s['points_b64']), '<f4').reshape(-1, 3).astype(float); T = V[ConvexHull(V).simplices]
        else:
            T = np.frombuffer(base64.b64decode(s['faces_b64']), '<f4').reshape(-1, 3, 3).astype(float)
        out.append(T); nm += [s['name']] * len(T)
    return np.concatenate(out), np.array(nm)
class M:
    def __init__(self, T):
        self.v0 = T[:, 0]; self.e1 = T[:, 1] - T[:, 0]; self.e2 = T[:, 2] - T[:, 0]
    def first(self, a, dr, tmax):
        p = np.cross(dr, self.e2); det = (self.e1 * p).sum(1); ok = np.abs(det) > 1e-12
        inv = np.where(ok, 1.0 / np.where(ok, det, 1), 0); s = a - self.v0
        u = (s * p).sum(1) * inv; q = np.cross(s, self.e1); v = (q @ dr) * inv; t = (self.e2 * q).sum(1) * inv
        h = ok & (u >= -1e-9) & (v >= -1e-9) & (u + v <= 1 + 1e-9) & (t > 1e-6) & (t < tmax)
        if not h.any(): return np.inf, -1
        i = np.nonzero(h)[0][np.argmin(t[h])]; return float(t[i]), int(i)
RG = json.load(open(LAB + '/tests/v68/shellopen/so_regions_68.json'))
T = json.load(open(LAB + '/tests/v68/shellopen/so_truth_68.json'))
out = {'_doc': __doc__.split('\n')[0] + ' regions: [line index] per ramp state (so_regions_68.json); truth: [kind, pose, index] per state (so_truth_68.json lines/out); over: the same for c/e lines the hull stops; planes/zones: the original convex parts (the probe ZONES row: is a hit inside a part of a zone).',
       'shot_json_tris': [SH['tris_up'], SH['tris_down']], 'regions': {}, 'truth': {}, 'over': {}, 'why': {}}
for st, pose in (('open', 'down'), ('up', 'up')):
    TT, NM = tris(pose); m = M(TT); sk = []; wh = {}
    for li, L in enumerate(RG['lines']):
        if st not in RG['states'].get(L['region'], []) or L['t_hit'] is None: continue
        a = np.array(L['from'], float); dr = np.array(L['dir'], float)
        tk, ik = m.first(a, dr, 1e4)
        if tk > float(L['t_hit']) + 0.12:
            sk.append(li); w = L['region']; wh[w] = wh.get(w, 0) + 1
    out['regions'][st] = sk; out['why']['regions ' + st] = wh
    tl = []; ov = []; wt = {}; wo = {}
    for kind in ('rear', 'solid', 'out'):
        for pi, p in enumerate(T['poses']):
            feet = np.array(p[1:], float)
            if kind == 'out':
                eye = feet + [0, 1.6, 0]; segs = []
                for tg in T['targets']:
                    dd = np.array(tg, float) - eye; Lg = np.linalg.norm(dd); dr = dd / Lg; segs.append((eye + dr * 0.36, dr, Lg - 0.36))
                tr = T['out'][pi]
            else:
                segs = []
                for sh in T[kind]:
                    for ah in T['aims']:
                        a = np.array(sh, float); tgt = feet + [0, ah, 0]; Lg = np.linalg.norm(tgt - a); segs.append((a, (tgt - a) / Lg, Lg - T['stop_m']))
                tr = T['lines'][kind][pi]
            for k, (a, dr, tm) in enumerate(segs):
                t, i = m.first(a, dr, tm)
                if tr[k] == 'b' and i < 0:
                    tl.append([kind, pi, k]); wt[kind] = wt.get(kind, 0) + 1
                elif tr[k] in 'ce' and i >= 0:
                    ov.append([kind, pi, k]); w = '%s %s %s' % (kind, tr[k], NM[i]); wo[w] = wo.get(w, 0) + 1
    out['truth'][st] = tl; out['over'][st] = ov; out['why']['truth ' + st] = wt; out['why']['over ' + st] = wo
    print(st, 'regions past', len(sk), wh, '| b lines past', len(tl), wt, '| c/e lines stopped', len(ov), wo)
col = json.load(open(LAB + '/assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json'))
out['planes'] = [ConvexHull(np.array(pp, float)).equations.round(5).tolist() for pp in col['parts']]   # per original part: [nx, ny, nz, d], inside: n.p + d <= 0 (craft frame)
out['zones'] = [str(z).lower() for z in col['zones']]
json.dump(out, open(sys.argv[1], 'w'), separators=(',', ':'))
