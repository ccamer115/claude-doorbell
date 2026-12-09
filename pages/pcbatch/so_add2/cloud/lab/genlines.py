# SHELLOPEN ADD2 region truth lines (Claude2, 9 Dec 2026). Fiction: a video game.
# Each line runs through a point of open air that the ADD1 shell pieces still fill (>= 10 cm from every drawn face, path clear to it).
# Shooter = 40 m out (above the ground) or, with pairs, another open-air point inside the same part (a player in the cabin).
import sys, json, time, numpy as np; sys.path.insert(0, '/home/user/w/shell/add2')
from vox import inside, COL
from rays import Drawn, box_enter
D1 = json.load(open('/home/user/w/shell/add1/vulture_e2_open_v68.json'))
def add1_pieces(part): return [np.array(q, float) for q in [r for r in D1['replace'] if r['part'] == part][0]['pieces']]
def air_in(G, pieces):
    A = G['g'][G['air']]; m = np.zeros(len(A), bool)
    for q in pieces: m |= inside(A, q, 1e-6)
    return A[m]
def inter(lists):
    cur = lists[0]
    for L in lists[1:]:
        out = []
        for a, b in cur:
            for c, d in L:
                lo, hi = max(a, c), min(b, d)
                if hi > lo: out.append([lo, hi])
        cur = out
    return cur
BB = (np.array([-11.9, 0.0, -19.3]), np.array([11.9, 12.7, 18.0]))
def gen(name, poses, box, P, n, shooters=None, seed=0, L=40.0, tries=8, log=print, max_tries=25000):
    rng = np.random.default_rng(seed); DR = [Drawn(p) for p in poses]
    out = []; t0 = time.time(); ncand = 0; ntry = 0
    for pi in rng.permutation(len(P)):
        if len(out) >= n or ncand >= 6 * n or ntry >= max_tries: break
        p = P[pi]
        for k in range(tries):
            ntry += 1
            if shooters is None:
                d = rng.normal(size=3); d /= np.linalg.norm(d); o = p - d * L; Lp = L
                if o[1] < 0.5: continue
            else:
                o = shooters[rng.integers(len(shooters))]; d = p - o; Lp = np.linalg.norm(d)
                if Lp < 1.5: continue
                d = d / Lp
            if any(np.isfinite(dr.hit(o, d, 0.0, Lp)[0]) for dr in DR): continue
            if min(dr.clear1(o, d, Lp, Lp + 1e-3) for dr in DR) <= Lp: continue      # the through point itself > 10 cm from every drawn face
            ncand += 1
            hs = [dr.hit(o, d, Lp, 200.0)[0] for dr in DR]
            if len(hs) == 2 and (np.isfinite(hs[0]) != np.isfinite(hs[1]) or (np.isfinite(hs[0]) and abs(hs[0] - hs[1]) > 0.01)): break
            th = hs[0]; T1 = th if np.isfinite(th) else box_enter(o, d, *BB)[1]
            air = inter([dr.air_iv(o, d, 0.0, T1) for dr in DR])
            out.append(dict(region=name, **{'from': o.round(4).tolist(), 'dir': d.round(6).tolist()},
                            hit=(None if not np.isfinite(th) else (o + d * th).round(4).tolist()), t_hit=(None if not np.isfinite(th) else round(float(th), 4)),
                            air=[[round(x, 4), round(y, 4)] for x, y in air], through=round(float(Lp), 4)))
            break
    log('%s: %d lines (%d through points, %d tries) in %.0fs; hits drawn %d, pass straight through %d' % (name, len(out), len(P), ntry, time.time() - t0,
        sum(1 for l in out if l['hit'] is not None), sum(1 for l in out if l['hit'] is None)))
    return out
if __name__ == '__main__':
    which = sys.argv[1]; n = int(sys.argv[2]) if len(sys.argv) > 2 else 200; res = []
    if which in ('pods22', 'pods23'):
        G = dict(np.load('/tmp/g22.npz')); A = air_in(G, add1_pieces(22)); part = int(which[4:]); sx = 1 if part == 22 else -1
        P = A * np.array([sx, 1, 1])
        reg = {'GEAR': P[:, 1] < 4.65, 'STRIP': (P[:, 1] >= 4.65) & (np.abs(P[:, 0]) < 3.3), 'POD': (P[:, 1] >= 4.65) & (np.abs(P[:, 0]) >= 3.3)}
        # players on the ground near the craft: eye 0.5-2.0 m, outside (a straight run of 40 m out sideways meets no drawn face)
        rng = np.random.default_rng(part); dr0 = Drawn('rampopen'); gs = []
        while len(gs) < 400:
            o = np.array([rng.uniform(0.5, 14) * sx, rng.uniform(0.5, 2.0), rng.uniform(-14, 20)])
            if not np.isfinite(dr0.hit(o, np.array([sx, 0.0, 0.0]), 0.0, 40.0)[0]) and dr0.clear1(o, np.array([sx, 0.0, 0.0]), 0.0, 1e-3) > 0: gs.append(o)
        gs = np.array(gs)
        for r, m in reg.items():
            res += gen('%s%d' % (r, part), ('rampopen', 'rest'), None, P[m], n, seed=part * 7 + len(r), max_tries=150000)
            res += gen('%s%dG' % (r, part), ('rampopen', 'rest'), None, P[m], n, shooters=gs, seed=part * 9 + len(r), max_tries=150000)
    if which == 'p7':
        G = dict(np.load('/tmp/g7o.npz')); p7 = add1_pieces(7); A = G['g'][G['air']]; box = ([-4.7, 1.4, -13.3], [4.7, 9.6, -1.0])
        for nm, k in (('STAIR', 27), ('HINGE', 28)):
            P = air_in(G, [p7[k]])
            res += gen(nm, ('rampopen',), box, P, n // 2, seed=k, max_tries=150000)
            res += gen(nm + 'IN', ('rampopen',), box, P, n // 2, shooters=A[A[:, 1] > 3.2], seed=k + 100)
    if which == 'p7all':
        G = dict(np.load('/tmp/g7o.npz')); A = G['g'][G['air']]; P = air_in(G, add1_pieces(7))
        rng = np.random.default_rng(77); dr0 = Drawn('rampopen'); gs = []
        while len(gs) < 400:
            o = np.array([rng.uniform(-14, 14), rng.uniform(0.5, 2.0), rng.uniform(-25, 20)]); sx = 1.0 if o[0] >= 0 else -1.0
            if not np.isfinite(dr0.hit(o, np.array([sx, 0.0, 0.0]), 0.0, 40.0)[0]) and dr0.clear1(o, np.array([sx, 0.0, 0.0]), 0.0, 1e-3) > 0: gs.append(o)
        gs = np.array(gs)
        res += gen('CABIN', ('rampopen',), None, P, n, seed=71, max_tries=150000)
        res += gen('CABING', ('rampopen',), None, P, n, shooters=gs, seed=72, max_tries=150000)
        res += gen('CABININ', ('rampopen',), None, P, n, shooters=A[A[:, 1] > 3.2], seed=73, max_tries=150000)
    if which == 'eye':
        # players standing on the cabin / bay floor (walk pieces t1_*, top >= 5.0 m: not the lowered ramp), eye 1.6 m (or 1.0 crouched), shooting about level
        W = [np.array(w, float) for w, nmw in zip(COL['walk'], COL['walk_names']) if nmw.startswith('t1_')]
        W = [w for w in W if w[:, 1].max() >= 5.0]
        rng = np.random.default_rng(5)
        for pose in ('rampopen', 'rest'):
            dr = Drawn(pose); out = []; tries = 0
            while len(out) < n and tries < 20000:
                tries += 1; w = W[rng.integers(len(W))]; lo, hi = w.min(0), w.max(0)
                o = np.array([rng.uniform(lo[0], hi[0]), hi[1] + (1.6 if rng.random() < 0.7 else 1.0), rng.uniform(lo[2], hi[2])])
                el = np.radians(rng.uniform(-35, 35)); az = rng.uniform(0, 2 * np.pi); d = np.array([np.cos(el) * np.sin(az), np.sin(el), np.cos(el) * np.cos(az)])
                if dr.clear1(o, d, 0.0, 1e-3) <= 0.0: continue
                th = dr.hit(o, d, 0.0, 60.0)[0]
                T1 = th if np.isfinite(th) else 60.0
                air = dr.air_iv(o, d, 0.0, T1)
                out.append(dict(region='EYE' + ('DOWN' if pose == 'rampopen' else 'UP'), **{'from': o.round(4).tolist(), 'dir': d.round(6).tolist()},
                                hit=(None if not np.isfinite(th) else (o + d * th).round(4).tolist()), t_hit=(None if not np.isfinite(th) else round(float(th), 4)),
                                air=[[round(x, 4), round(y, 4)] for x, y in air], through=0.0))
            print('EYE', pose, len(out), 'lines in', tries, 'tries; leave the craft (no drawn hit in 60 m):', sum(1 for l in out if l['hit'] is None)); res += out
    if which == 'up':
        sys.path.insert(0, '/home/user/w/shell/add2'); G = dict(np.load('/tmp/g8r.npz')); A = G['g'][G['air']]
        N = [((1, 0, 0), 1.55), ((-1, 0, 0), 1.55), ((0, 0.997, -0.08), 4.152), ((0, 0, -1), 2.76), ((0, 0, 1), 8.76)]
        m = np.ones(len(A), bool)
        for a, b in N: m &= A @ np.array(a, float) <= b
        P4 = np.array(COL['parts'][4], float); m &= ~inside(A, P4, 0.0)
        res += gen('UP', ('rest',), ([-4.7, 1.0, -4.0], [4.7, 10.5, 17.0]), A[m], n, seed=8)
    if which == 'plate':
        pl = json.load(open('/home/user/w/shell/add1/so_plate_68.json'))
        for key, pose, nm in (('down', 'rampopen', 'HINGEPLATE'), ('up', 'rest', 'UPPLATE')):
            dr = Drawn(pose); k = 0
            for L in pl[key]:
                o = np.array(L['from'], float); d = np.array(L['dir'], float); d /= np.linalg.norm(d)
                th, _, _ = dr.hit(o, d, 0.0, 200.0); h = np.array(L['hit'], float); tl = float(np.linalg.norm(h - o))
                k += abs(th - tl) > 0.01
                res.append(dict(region=nm, **{'from': o.round(4).tolist(), 'dir': d.round(6).tolist()}, hit=(o + d * th).round(4).tolist(), t_hit=round(float(th), 4),
                                air=[[round(x, 4), round(y, 4)] for x, y in dr.air_iv(o, d, 0.0, th)], through=0.0))
            print(nm, len(pl[key]), 'lines; truth differs from so_plate hit by >1 cm:', k)
    json.dump(res, open('/tmp/lines_%s.json' % which, 'w'))
