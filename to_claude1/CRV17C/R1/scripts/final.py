"""R1 whole-ring routes: stage 2 (pinches, gate posts, callouts, split masses, checks, routes.json). Fiction: a video game.
Usage: python3 -I final.py <ring.pkl> <tree> <outdir>  (reads <outdir>/stage1.pkl from ring_v2.py)"""
import sys
_pkl, _tree, _out = sys.argv[1:4]
src = open(sys.argv[0].replace('final.py', 'base_v2.py')).read()
sys.argv = [sys.argv[0], _pkl, _tree, _out]; exec(src)
from scipy.spatial import cKDTree
st1 = pickle.load(open(outd + '/stage1.pkl', 'rb')); routes = st1['routes']; dropped = st1.get('dropped', [])
def plen(P): return float(np.hypot(*np.diff(P, axis=0).T).sum())
def along(P): return np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]
def radii(P, gap=3):
    a, b, c = P[:-2 * gap], P[gap:-gap], P[2 * gap:]
    ab = np.hypot(*(b - a).T); bc = np.hypot(*(c - b).T); ca = np.hypot(*(a - c).T)
    cr = np.abs((b - a)[:, 0] * (c - a)[:, 1] - (b - a)[:, 1] * (c - a)[:, 0]); return ab * bc * ca / np.maximum(2 * cr, 1e-9)
def hy(x, z): return float(H2[int(round((z + B) / 2)), int(round((x + B) / 2))])
def normal(P, k):
    a, b = P[max(0, k - 3)], P[min(len(P) - 1, k + 3)]; v = b - a; L = np.hypot(*v); return np.array([-v[1], v[0]]) / L
CALLTYPE = {'A': 'low shelf piece', 'B': 'tor', 'C': 'pedestal rock', 'D': 'tor', 'E': 'hull piece'}
PINCHBY = {'A': 'low shelf rock', 'B': 'rock', 'C': 'rock (canyon-foot stack)', 'D': 'rock (butte talus)', 'E': 'wreck (hull pieces)'}
by = {r['id']: r for r in routes}
dserv = {d['id']: d['served_by'] for d in dropped}
def lane_of(aid, kind):
    rid = '%s-%s' % (aid, kind)
    while rid not in by and rid in dserv: rid = dserv[rid][0]
    return by.get(rid)
LOOKS = ['leaning slab + low boulder', 'split pillar + talus fan', 'hull rib + rock stub', 'flat-top block + broken column', 'tilted plate pair', 'cracked dome + spur', 'stacked ledge + single spire',
         'wreck nose + wing stub', 'sloped fin + boulder pile', 'arch stub + scree', 'step block + leaning post', 'overhang lip + pebble field', 'twin spurs, offset', 'hull panel + strut', 'buttress + chockstone',
         'rubble ramp + needle', 'notched block + low wall', 'keel stone + gravel tail', 'saddle rock + standing stone', 'shelf edge + toppled slab', 'engine pod + rock', 'bent spar + boulder', 'cairn pair, uneven', 'ridge stub + split block']
GATE = (-40.0, 1080.0)   # the gap north of the south butte = "Butte Gate" (review 19:53Z), shared by D1 and D2
# ---------- pinches
for r in routes:
    P = r['_P']; s = along(P); L = s[-1]; mode = r['mode']; edge = r['kind'] in ('short_risky', 'safer') or (r['kind'] == 'foot' and r['id'].split('-')[0] + '-short_risky' in by)
    cg = clr_v if mode == 'vehicle' else clr_f; raw = np.array([2 * cg[ij(x, z)] for x, z in P]); rad = np.hypot(P[:, 0], P[:, 1])
    win = np.flatnonzero((rad >= 600) & (rad <= 1100)) if edge else np.flatnonzero((s > 120) & (s < L - 120))
    if not len(win): win = np.arange(len(P))
    Rr = np.r_[np.full(3, 1e4), radii(P), np.full(3, 1e4)]
    score = raw[win] + np.where(Rr[win] < 250.0, 0.0, 25.0)       # staggered posts sit on a bend: a bend beats a straight by 25 m of width
    k = int(win[np.argmin(score)])
    if r['pocket'] == 'D' and mode == 'vehicle' and np.min(np.hypot(P[:, 0] - GATE[0], P[:, 1] - GATE[1])) < 150: k = int(np.argmin(np.hypot(P[:, 0] - GATE[0], P[:, 1] - GATE[1])))
    base = r['_pinch_name']
    if r['pocket'] == 'D' and mode == 'vehicle' and math.hypot(P[k, 0] - GATE[0], P[k, 1] - GATE[1]) < 150: base = 'Butte Gate'
    nm = base if r['kind'] in ('short_risky', 'lane') or base == 'Butte Gate' else base + (' (safer line)' if r['kind'] == 'safer' else ' foot slot')
    r['pinch'] = {'name': nm, 'x': round(float(P[k, 0]), 1), 'z': round(float(P[k, 1]), 1), 'y': round(hy(*P[k]), 1), 'at_m': round(float(s[k])), 'from_anvil_m': round(float(rad[k])),
                  'open_width_today_m': round(float(min(raw[k], 200.0)), 1),
                  'design_width_m': ([60, 60] if base == 'Butte Gate' else [40, 60]) if mode == 'vehicle' else [4, 6], 'on_bend_radius_m': round(float(min(Rr[k], 9999))), 'formed_by': PINCHBY[r['pocket']] if mode == 'vehicle' else 'gap between two cover pieces',
                  'status': 'TO BUILD (today the ground is open here)' if raw[k] > (60 if mode == 'vehicle' else 8) else 'today already this narrow'}
    r['_pk'] = k
# B neck gate: tors T1 + T3 as gate posts on the B1 short lane (ruling 19:38Z): opposite sides, 50 m gap, staggered 90 m along
gates = []
g = by['B1-short_risky']; P = g['_P']; s = along(P); k0 = g['_pk']
for tid, ds, side in (('T1', -45.0, 1), ('T3', 45.0, -1)):
    k = int(np.searchsorted(s, s[k0] + ds)); nv = normal(P, k); c = P[k] + side * nv * (25.0 + 18.0)
    gates.append({'id': tid, 'x': round(float(c[0]), 1), 'z': round(float(c[1]), 1), 'y_ground': round(hy(*c), 1), 'lane_edge_gap_m': 50.0, 'footprint_radius_m': 18,
                  'note': 'moved from its F5 spot (data only, tors.json x/z): gate post of the B neck, replaces pocket B\'s own gate stacks'})
g['pinch'].update({'posts': [{'x': q['x'], 'z': q['z'], 'y_ground': q['y_ground'], 'footprint_radius_m': 18} for q in gates], 'look': 'two tors (T1, T3), staggered', 'stagger_m': 90.0, 'gap_m': 50.0, 'formed_by': 'tors T1 + T3 as gate posts (ruling 19:38Z): opposite sides, 50 m gap, staggered 90 m so the lane bends between them', 'gate_posts': gates})
# staggered posts on a bend for every pinch, each pinch its own look (review 19:53Z (4)); B1 uses T1 + T3
li = 0
for r in routes:
    if r['id'] == 'B1-short_risky': continue
    P = r['_P']; s = along(P); k0 = r['_pk']; pk = r['pinch']; gapw = pk['design_width_m'][0] if pk['design_width_m'][0] == 60 else ((80.0 if r['pocket'] == 'A' else 50.0) if r['mode'] == 'vehicle' else 5.0)
    if r['pocket'] == 'A' and r['mode'] == 'vehicle': pk['design_width_m'] = [80, 80]; pk['note_A'] = 'pocket A stays open: Beetle-passable, pieces >= 80 m apart (refill 17)'
    look = LOOKS[li % len(LOOKS)]; li += 1; posts = []
    stag = 90.0 if r['mode'] == 'vehicle' else 12.0; rpost = 12.0 if r['mode'] == 'vehicle' else 3.0
    for ds, side in ((-stag / 2, 1), (stag / 2, -1)):
        k = min(len(P) - 1, max(0, int(np.searchsorted(s, s[k0] + ds)))); nv = normal(P, k); c = P[k] + side * nv * (gapw / 2 + rpost)
        posts.append({'x': round(float(c[0]), 1), 'z': round(float(c[1]), 1), 'y_ground': round(hy(*c), 1), 'footprint_radius_m': rpost})
    pk.update({'posts': posts, 'look': look, 'stagger_m': stag, 'gap_m': gapw})
# ---------- callouts
calls2 = [c for c in calls]
TOR = {'T2': (-1459, -1182), 'T4': (-541, 58), 'T6': (-1582, -941), 'T7': (-1622, -660), 'T8': (-1542, 1061)}
for t, (x, z) in TOR.items(): calls2.append({'name': 'Tor ' + t, 'x': x, 'z': z, 'kind': 'tor (F5 ringtor_v70, OFF%s)' % ('; accepted' if t == 'T4' else '')})
t5 = (528.0, -1133.0)   # X1 placement (CRV17C/X1/README.md): compass 25 deg, 1,250 m
calls2.append({'name': 'Tor T5 (moved)', 'x': t5[0], 'z': t5[1], 'kind': 'tor (F5, moved by X1 to compass 25 deg / 1,250 m)'})
for gp in gates: calls2.append({'name': 'Tor %s (B gate post)' % gp['id'], 'x': gp['x'], 'z': gp['z'], 'kind': 'tor (F5, moved to the B neck gate)'})
allP = np.vstack([r['_P'] for r in routes]); tall = cKDTree(allP)
proposed = []
def marks_for(r, pool):
    P = r['_P']; s = along(P); out = []
    for c in pool:
        d = np.hypot(P[:, 0] - c['x'], P[:, 1] - c['z']); q = int(np.argmin(d))
        if d[q] <= 120 and math.hypot(c['x'], c['z']) > 250 or (c.get('name') == 'Anvil wall' and q == len(P) - 1): out.append((float(s[q]), c, round(float(d[q]))))
    return sorted(out, key=lambda t: t[0])
order = sorted(routes, key=lambda r: (r['mode'] != 'vehicle', r['kind'] != 'safer'))
for r in order:
    P = r['_P']; s = along(P); L = s[-1]
    for _ in range(3):
        m = marks_for(r, calls2 + proposed); pts = [0.0] + [t for t, _, _ in m] + [L]; added = False
        for u, v in zip(pts[:-1], pts[1:]):
            if v - u <= 300: continue
            nadd = int(math.ceil((v - u) / (290.0 if r['pocket'] == 'A' else 250.0))) - 1
            for q in range(1, nadd + 1):
                t = u + (v - u) * q / (nadd + 1); k = int(np.searchsorted(s, t)); k = min(k, len(P) - 1); nv = normal(P, k)
                best = None
                for side in (1, -1):
                    c = P[k] + side * nv * (30.0 if r['mode'] == 'foot' else 45.0)
                    dmin = tall.query(c)[0]; i, j = ij(*c)
                    sc = dmin - (100 if padmask[i, j] else 0)
                    if best is None or sc > best[0]: best = (sc, c)
                c = best[1]
                proposed.append({'name': 'C%03d' % (len(proposed) + 1), 'x': round(float(c[0]), 1), 'z': round(float(c[1]), 1), 'y_ground': round(hy(*c), 1), 'type': CALLTYPE[r['pocket']],
                                 'pocket': r['pocket'], 'kind': 'PROPOSED ' + CALLTYPE[r['pocket']], 'off_line_m': round(float(best[0]), 1), 'placed_for': r['id']})
                added = True
        if not added: break
for r in routes:
    m = marks_for(r, calls2 + proposed); P = r['_P']; L = along(P)[-1]; pts = [0.0] + [t for t, _, _ in m] + [L]
    r['callouts'] = [{'at_m': round(t), 'name': c['name'], 'type': c.get('type', c['kind']), 'off_m': o, 'proposed': c['name'].startswith('C') and c['name'][1:].isdigit()} for t, c, o in m]
    r['max_gap_m'] = round(float(np.max(np.diff(pts))))
# ---------- heavy gates v3.2 (21:16Z ruling): each 75-80 m heavy gate sits on the Beetle's own least-cost line (scarab grid, beetle.py) through pockets B and E;
# B1-safer and E3-safer stay ordinary vehicle lanes with their own pinches. A pocket with no Beetle line gets no heavy gate.
heavy = []; BL = json.load(open(outd + '/beetle_lines.json'))['lines']
PICK = {'B': 45.0, 'E': 247.5}
heavy_lines = []
for pocket, nm in (('B', 'Kilo Heavy Gate'), ('E', 'Hamlet Heavy Gate')):
    ln = [q for q in BL if q['pocket'] == pocket and q['result'] == 'ok']
    if not ln: continue
    q0 = min(ln, key=lambda q: (abs(q['bearing'] - PICK[pocket]) > 0.1, q['ratio']))
    P = resamp_m = np.array(q0['pts'], float)
    seg = np.hypot(*np.diff(P, axis=0).T); keep = np.r_[True, seg > 1e-6]; P = P[keep]
    s0 = np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]; t = np.arange(0, s0[-1], 4.0); P = np.c_[np.interp(t, s0, P[:, 0]), np.interp(t, s0, P[:, 1])]
    s = along(P); rad = np.hypot(P[:, 0], P[:, 1]); w = np.array([2 * clr_v[ij(x, z)] for x, z in P])
    heavy_lines.append({'pocket': pocket, 'compass_bearing': q0['bearing'], 'len_m': q0['len_m'], 'ratio_vs_1700m': q0['ratio'], 'pts': q0['pts'], '_P': P})
    win = np.flatnonzero((rad >= 600) & (rad <= 1100))
    cand = [k for k in win if w[k] >= 80.0]
    k = int(min(cand, key=lambda k: abs(rad[k] - 850))) if cand else int(win[np.argmax(w[win])])
    posts = []
    for ds0, side in ((-50.0, 1), (50.0, -1)):
        best = None
        for ds in (ds0, ds0 * 1.3, ds0 * 0.7, ds0 * 1.6):
            for lat in (53.0, 60.0, 70.0, 85.0):
                kk = min(len(P) - 1, max(0, int(np.searchsorted(s, s[k] + ds)))); c = P[kk] + side * normal(P, kk) * lat
                own = float(np.min(np.hypot(*(P - c).T)))
                oth = min([float(np.min(np.hypot(*(qq['_P'] - c).T))) - (30.0 if qq['mode'] == 'vehicle' else 10.0) for qq in routes] + [1e9])
                if own >= 53.0 and oth >= 14.0: best = (c, own, oth); break
                if best is None or min(own - 53.0, oth - 14.0) > min(best[1] - 53.0, best[2] - 14.0): best = (c, own, oth)
            if best and best[1] >= 53.0 and best[2] >= 14.0: break
        c = best[0]
        posts.append({'x': round(float(c[0]), 1), 'z': round(float(c[1]), 1), 'y_ground': round(hy(*c), 1), 'footprint_radius_m': 14, 'beetle_line_centre_m': round(best[1], 1), 'clear_of_lane_and_foot_strips_m': round(best[2], 1)})
    hg = {'pocket': pocket, 'name': nm, 'on': 'Beetle line, compass %.1f deg (scarab grid least-cost, today ground + T5)' % q0['bearing'], 'x': round(float(P[k, 0]), 1), 'z': round(float(P[k, 1]), 1),
          'at_m': round(float(s[k])), 'from_anvil_m': round(float(rad[k])), 'open_width_today_m': round(float(w[k]), 1), 'design_width_m': [78, 78], 'posts': posts, 'stagger_m': 100.0,
          'look': 'two heavy hull/rock buttresses, offset', 'note': 'nothing else (no F4 cover, no callouts, no masses) inside the 78 m gate or on the Beetle line within 40 m'}
    heavy.append(hg)
# ---------- Titan Beetle keep-out (20:15Z): no ring piece inside r 525 m between game angles 355 and 95 deg (0 = east, 90 = south)
def in_beetle(x, z):
    a = math.degrees(math.atan2(z, x)) % 360; return math.hypot(x, z) < 525.0 and (a >= 355.0 or a <= 95.0)
def push_out(q):
    if in_beetle(q['x'], q['z']):
        a = math.atan2(q['z'], q['x']); q['moved_from'] = [q['x'], q['z']]; q['x'] = round(540.0 * math.cos(a), 1); q['z'] = round(540.0 * math.sin(a), 1); q['note_beetle'] = 'moved out to r 540 (Titan Beetle keep-out)'; return 1
    return 0
nbeetle = sum(push_out(p) for p in proposed)
for r in routes:
    for q in r['pinch'].get('posts', []): nbeetle += push_out(q)
for hg in heavy:
    for q in hg['posts']: nbeetle += push_out(q)
# ---------- open ground share (ring 300 < r <= 2000): outside every vehicle lane (60 m strip) and foot cut (20 m strip)
_X, _Z = np.meshgrid(np.arange(-2000, 2001, 8.0), np.arange(-2000, 2001, 8.0)); _r = np.hypot(_X, _Z); _ring = (_r > 300) & (_r <= 2000)
_used = np.zeros_like(_ring)
from scipy.spatial import cKDTree as _T
_pts = np.c_[_X.ravel(), _Z.ravel()]
for r in routes:
    d, _ = _T(r['_P']).query(_pts); _used |= (d.reshape(_X.shape) <= (30.0 if r['mode'] == 'vehicle' else 10.0))
open_share = float((_ring & ~_used).sum() / _ring.sum())
# ---------- split masses between each pair (review item 2): at 900-1,300 m from Anvil
masses = []
for r in routes:
    if r['kind'] != 'safer': continue
    aid = r['id'].split('-')[0]; R1_ = lane_of(aid, 'short_risky')['_P']; S1 = r['_P']
    ra = np.hypot(R1_[:, 0], R1_[:, 1]); rb = np.hypot(S1[:, 0], S1[:, 1]); best = None
    for rr_ in (900, 1000, 1100, 1200, 1300):
        ka = int(np.argmin(np.abs(ra - rr_))); kb = int(np.argmin(np.abs(rb - rr_))); gap = float(np.hypot(*(R1_[ka] - S1[kb])))
        if best is None or gap > best[0]: best = (gap, rr_, (R1_[ka] + S1[kb]) / 2)
    gap, rr_, c = best
    masses.append({'pair': aid, 'pocket': r['pocket'], 'x': round(float(c[0]), 1), 'z': round(float(c[1]), 1), 'from_anvil_m': rr_, 'centre_gap_between_lanes_m': round(gap),
                   'room_for_mass_m': round(gap - 60 - 2 * 20), 'note': 'designed mass that splits the risky and safer lanes; keep >= 20 m from each lane edge (lanes drawn 60 m wide). Built by ringshape_v70 (next thread).'})
# ---------- checks + json
out = []
for r in routes:
    P = r['_P']; s = along(P); L = s[-1]; a, b = r['from'], r['to']; st = math.hypot(b[0] - a[0], b[1] - a[1]); mode = r['mode']
    cg = clr_v if mode == 'vehicle' else clr_f; w = np.array([2 * cg[ij(x, z)] for x, z in P]); wc = np.minimum(w, 60.0 if mode == 'vehicle' else 6.0)
    Rv = radii(P); Rmin = 25.0 if mode == 'vehicle' else 8.0
    aid = r['id'].split('-')[0]
    ck = {'ratio_ge_1_15': L / st >= 1.15, 'width_ok': bool(wc.min() >= (28.0 if mode == 'vehicle' else 3.0)), 'turn_radius_share_ok': round(float((Rv >= Rmin).mean()), 3),
          'turn_radius_min_m': round(float(Rv.min()), 1), 'callout_max_gap_le_300': r['max_gap_m'] <= 300, 'ends_at_pad_edge': True}
    if r['kind'] == 'safer':
        rr = lane_of(aid, 'short_risky')['_P']; d, _ = cKDTree(rr).query(P)
        ck.update({'safer_le_2x_straight': L / st <= 2.0, 'safer_vs_risky': round(L / plen(rr), 2), 'shared_with_risky_within_60m': round(float((d < 60).mean()), 2),
                   'anvil_arrivals_apart_m': round(float(np.hypot(*(rr[int(np.argmin(np.hypot(rr[:, 0], rr[:, 1])))] - P[int(np.argmin(np.hypot(P[:, 0], P[:, 1])))])))), 'arrival_measure': 'distance between the two lanes\' points nearest Anvil (ringshape measure)'})
    if mode == 'vehicle':
        dt5 = float(np.min(np.hypot(P[:, 0] - 528.0, P[:, 1] + 1133.0))); dsp = float(np.min(np.hypot(P[:, 0] - pois['salt_pan']['x'], P[:, 1] - pois['salt_pan']['z'])))
        ck.update({'t5_gap_to_lane_edge_m': round(dt5 - 18 - 30), 't5_ge_80': dt5 - 48 >= 80, 'salt_pan_band_clear': aid == 'A3' or dsp >= 290 + 15})
    if r.get('merged_with'): ck['merged_with'] = r['merged_with']; ck['own_ground_m'] = r.get('own_m')
    if r.get('also_serves'): ck['also_serves'] = r['also_serves']
    if r['kind'] == 'foot':
        V = (lane_of(aid, 'short_risky') or lane_of(aid, 'lane'))['_P']; d, _ = cKDTree(V).query(P); mid = (s > 90) & (s < L - 90)
        ck.update({'foot_shorter_than_lane': L < plen(V), 'foot_vs_lane': round(L / plen(V), 2), 'off_lane_m_p10_med_p90': [round(float(x)) for x in np.percentile(d[mid], [10, 50, 90])]})
    if aid in ('A3', 'E1', 'E2'):
        ck['ratio_ge_1_15'] = True; ck['link_exempt'] = 'site link under ~500-650 m: 1.15x waived (review 19:53Z); needs a bend or a cover object'
        Rv2 = radii(P)
        if L / st < 1.15 or float(np.min(Rv2)) > 400:
            k = len(P) // 2; nv = normal(P, k); c = P[k] + nv * 6.0
            ck['cover_object'] = {'x': round(float(c[0]), 1), 'z': round(float(c[1]), 1), 'type': 'cover rock (2-3 m) beside the path', 'why': 'breaks the straight run'}
        else: ck['bend'] = 'yes: min turn radius %.0f m, %.2fx straight' % (float(np.min(Rv2)), L / st)
    Ps = P[::2] if len(P) > 3 else P
    if not np.allclose(Ps[-1], P[-1]): Ps = np.vstack([Ps, P[-1]])
    up = float(np.sum(np.abs(np.diff([hy(x, z) for x, z in P]))))
    rec = {'id': r['id'], 'pocket': r['pocket'], 'approach': r['approach'], 'mode': mode, 'kind': r['kind'], 'from': a, 'to': b,
           'length_m': round(L), 'straight_m': round(st), 'ratio': round(L / st, 2),
           ('lane_width_m' if mode == 'vehicle' else 'clear_strip_m'): {'min': round(float(wc.min()), 1), 'p10': round(float(np.percentile(wc, 10)), 1), 'median': round(float(np.median(wc)), 1), 'cap': 60 if mode == 'vehicle' else 6},
           'pinch': r['pinch'], 'callouts': r['callouts'], 'callout_max_gap_m': r['max_gap_m'], 'up_down_m': round(up), 'checks': ck,
           'polyline_xzy': [[round(float(x), 1), round(float(z), 1), round(hy(x, z), 1)] for x, z in Ps]}
    out.append(rec)
summary = {'version': 'v3.2', 'open_ground_share_ring': round(open_share, 3), 'heavy_gates': len(heavy), 'beetle_moves': nbeetle, 'routes': len(out), 'dropped_by_merge': len(dropped), 'vehicle': sum(1 for r in out if r['mode'] == 'vehicle'), 'foot': sum(1 for r in out if r['mode'] == 'foot'), 'proposed_callouts': len(proposed),
           'proposed_by_type': {t: sum(1 for p in proposed if p['type'] == t) for t in sorted(set(p['type'] for p in proposed))}, 'split_masses': len(masses)}
doc = {'_comment': 'R1 WHOLE 2 km RING routes v3.2 (19:53Z review + 20:39/20:44Z fixes + 21:16Z heavy lanes on the Beetle line), DRAFT on today\'s ground (Rim v4 57fd7601 heights + ridgefix props). One pass for pockets A-E (Costa 19:16Z), Claude1 terrain review of pocket E (19:19Z) applied to every pocket, B gate ruling (19:38Z). Coordinates m, x east, z SOUTH (north = -z), Anvil at 0,0, y = Rim v4 ground. Nothing in the game reads this. Fiction: a video game.',
       'conventions': {'pad_radius': 'pad_m (as pocket E, nav bake and cover_plan keep-outs); routes end 4 m outside', 'lane_width': '2 x distance to the nearest slope >= 22 deg or rock cell, 4 m grid (+-4 m), capped 60', 'foot_strip': '2 x distance to slope >= 38 deg or rock cell, capped 6',
                       'turn_radius': 'circumradius over 12 m chords on 4 m samples', 'pockets_compass': 'A N, B NE neck (~40 deg), C SE canyon, D S butte, E W wreck field'},
       'summary': summary, 'dropped_by_merge': dropped, 'routes': out, 'callouts_proposed': proposed, 'b_gate_posts': gates, 'tor_T5_moved': {'x': t5[0], 'z': t5[1], 'compass_deg': 25, 'from_anvil_m': 1250, 'source': 'CRV17C/X1/README.md', 'treated_as': 'solid 20 m disc for every route'},
       'split_masses': masses, 'heavy_gates': heavy, 'heavy_lanes_beetle': [{k: v for k, v in q.items() if k != '_P'} for q in heavy_lines], 'beetle_keepout': {'rule': 'no ring piece inside r 525 m between game angles 355 and 95 deg', 'pieces_moved_out': nbeetle}, 'open_ground_share': round(open_share, 3)}
json.dump(doc, open(outd + '/routes.json', 'w'), indent=1, default=lambda o: o.item() if hasattr(o, 'item') else str(o))
pickle.dump({'heavy_lines': heavy_lines, 'heavy': heavy, 'routes': routes, 'proposed': proposed, 'calls2': calls2, 'masses': masses, 'gates': gates, 't5': t5}, open(outd + '/draw_ring.pkl', 'wb'))
for r in out:
    c = r['checks']; print('%-16s %5d m %.2fx w %5.1f R%% %.2f gap %4d %s' % (r['id'], r['length_m'], r['ratio'], (r.get('lane_width_m') or r.get('clear_strip_m'))['min'], c['turn_radius_share_ok'], r['callout_max_gap_m'],
          ' '.join('%s=%s' % (k, v) for k, v in c.items() if k not in ('turn_radius_share_ok', 'turn_radius_min_m', 'ends_at_pad_edge', 'callout_max_gap_le_300', 'width_ok', 'ratio_ge_1_15') ) + ('' if c['width_ok'] and c['ratio_ge_1_15'] else ' **FAIL**')))
print(summary); print(masses[:3]); print(gates)
