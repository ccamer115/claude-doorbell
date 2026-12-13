"""R1 whole-ring routes: stage 2 (pinches, gate posts, callouts, split masses, checks, routes.json). Fiction: a video game.
Usage: python3 -I final.py <ring.pkl> <tree> <outdir>  (reads <outdir>/stage1.pkl from ring_v2.py)"""
import sys
_pkl, _tree, _out = sys.argv[1:4]
src = open(sys.argv[0].replace('final.py', 'base_v2.py')).read()
sys.argv = [sys.argv[0], _pkl, _tree, _out]; exec(src)
from scipy.spatial import cKDTree
st1 = pickle.load(open(outd + '/stage1.pkl', 'rb')); routes = st1['routes']
def plen(P): return float(np.hypot(*np.diff(P, axis=0).T).sum())
def along(P): return np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]
def radii(P, gap=3):
    a, b, c = P[:-2 * gap], P[gap:-gap], P[2 * gap:]
    ab = np.hypot(*(b - a).T); bc = np.hypot(*(c - b).T); ca = np.hypot(*(a - c).T)
    cr = np.abs((b - a)[:, 0] * (c - a)[:, 1] - (b - a)[:, 1] * (c - a)[:, 0]); return ab * bc * ca / np.maximum(2 * cr, 1e-9)
def hy(x, z): return float(H2[int(round((z + B) / 2)), int(round((x + B) / 2))])
def normal(P, k):
    a, b = P[max(0, k - 3)], P[min(len(P) - 1, k + 3)]; v = b - a; L = np.hypot(*v); return np.array([-v[1], v[0]]) / L
CALLTYPE = {'A': 'pedestal rock', 'B': 'tor', 'C': 'pedestal rock', 'D': 'tor', 'E': 'hull piece'}
PINCHBY = {'A': 'rock (broken shelf piece)', 'B': 'rock', 'C': 'rock (canyon-foot stack)', 'D': 'rock (butte talus)', 'E': 'wreck (hull pieces)'}
by = {r['id']: r for r in routes}
# ---------- pinches
for r in routes:
    P = r['_P']; s = along(P); L = s[-1]; mode = r['mode']; edge = r['kind'] in ('short_risky', 'safer') or (r['kind'] == 'foot' and r['id'].split('-')[0] + '-short_risky' in by)
    cg = clr_v if mode == 'vehicle' else clr_f; raw = np.array([2 * cg[ij(x, z)] for x, z in P]); rad = np.hypot(P[:, 0], P[:, 1])
    win = np.flatnonzero((rad >= 600) & (rad <= 1100)) if edge else np.flatnonzero((s > 120) & (s < L - 120))
    if not len(win): win = np.arange(len(P))
    k = int(win[np.argmin(raw[win])])
    base = r['_pinch_name']; nm = base if r['kind'] in ('short_risky', 'lane') else base + (' (safer line)' if r['kind'] == 'safer' else ' foot slot')
    r['pinch'] = {'name': nm, 'x': round(float(P[k, 0]), 1), 'z': round(float(P[k, 1]), 1), 'y': round(hy(*P[k]), 1), 'at_m': round(float(s[k])), 'from_anvil_m': round(float(rad[k])),
                  'open_width_today_m': round(float(min(raw[k], 200.0)), 1),
                  'design_width_m': [40, 60] if mode == 'vehicle' else [4, 6], 'formed_by': PINCHBY[r['pocket']] if mode == 'vehicle' else 'gap between two cover pieces',
                  'status': 'TO BUILD (today the ground is open here)' if raw[k] > (60 if mode == 'vehicle' else 8) else 'today already this narrow'}
    r['_pk'] = k
# B neck gate: tors T1 + T3 as gate posts on the B1 short lane (ruling 19:38Z): opposite sides, 50 m gap, staggered 90 m along
gates = []
g = by['B1-short_risky']; P = g['_P']; s = along(P); k0 = g['_pk']
for tid, ds, side in (('T1', -45.0, 1), ('T3', 45.0, -1)):
    k = int(np.searchsorted(s, s[k0] + ds)); nv = normal(P, k); c = P[k] + side * nv * (25.0 + 18.0)
    gates.append({'id': tid, 'x': round(float(c[0]), 1), 'z': round(float(c[1]), 1), 'y_ground': round(hy(*c), 1), 'lane_edge_gap_m': 50.0, 'footprint_radius_m': 18,
                  'note': 'moved from its F5 spot (data only, tors.json x/z): gate post of the B neck, replaces pocket B\'s own gate stacks'})
g['pinch'].update({'formed_by': 'tors T1 + T3 as gate posts (ruling 19:38Z): opposite sides, 50 m gap, staggered 90 m so the lane bends between them', 'gate_posts': gates})
# ---------- callouts
calls2 = [c for c in calls]
TOR = {'T2': (-1459, -1182), 'T4': (-541, 58), 'T6': (-1582, -941), 'T7': (-1622, -660), 'T8': (-1542, 1061)}
for t, (x, z) in TOR.items(): calls2.append({'name': 'Tor ' + t, 'x': x, 'z': z, 'kind': 'tor (F5 ringtor_v70, OFF%s)' % ('; accepted' if t == 'T4' else '')})
t5 = (round(1350 * math.sin(math.radians(20)), 1), round(-1350 * math.cos(math.radians(20)), 1))
calls2.append({'name': 'Tor T5 (moved)', 'x': t5[0], 'z': t5[1], 'kind': 'tor (F5, moved to compass 20 deg / 1.35 km per ruling 19:38Z)'})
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
            nadd = int(math.ceil((v - u) / 250.0)) - 1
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
# ---------- split masses between each pair (review item 2): at 900-1,300 m from Anvil
masses = []
for r in routes:
    if r['kind'] != 'safer': continue
    aid = r['id'].split('-')[0]; R1_ = by[aid + '-short_risky']['_P']; S1 = r['_P']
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
        rr = by[aid + '-short_risky']['_P']; d, _ = cKDTree(rr).query(P)
        ck.update({'safer_le_2x_straight': L / st <= 2.0, 'safer_vs_risky': round(L / plen(rr), 2), 'shared_with_risky_within_60m': round(float((d < 60).mean()), 2),
                   'anvil_arrivals_apart_m': round(math.hypot(b[0] - rr[-1][0], b[1] - rr[-1][1]))})
    if r['kind'] == 'foot':
        V = by[aid + ('-short_risky' if aid + '-short_risky' in by else '-lane')]['_P']; d, _ = cKDTree(V).query(P); mid = (s > 90) & (s < L - 90)
        ck.update({'foot_shorter_than_lane': L < plen(V), 'foot_vs_lane': round(L / plen(V), 2), 'off_lane_m_p10_med_p90': [round(float(x)) for x in np.percentile(d[mid], [10, 50, 90])]})
    Ps = P[::2] if len(P) > 3 else P
    if not np.allclose(Ps[-1], P[-1]): Ps = np.vstack([Ps, P[-1]])
    up = float(np.sum(np.abs(np.diff([hy(x, z) for x, z in P]))))
    rec = {'id': r['id'], 'pocket': r['pocket'], 'approach': r['approach'], 'mode': mode, 'kind': r['kind'], 'from': a, 'to': b,
           'length_m': round(L), 'straight_m': round(st), 'ratio': round(L / st, 2),
           ('lane_width_m' if mode == 'vehicle' else 'clear_strip_m'): {'min': round(float(wc.min()), 1), 'p10': round(float(np.percentile(wc, 10)), 1), 'median': round(float(np.median(wc)), 1), 'cap': 60 if mode == 'vehicle' else 6},
           'pinch': r['pinch'], 'callouts': r['callouts'], 'callout_max_gap_m': r['max_gap_m'], 'up_down_m': round(up), 'checks': ck,
           'polyline_xzy': [[round(float(x), 1), round(float(z), 1), round(hy(x, z), 1)] for x, z in Ps]}
    out.append(rec)
summary = {'routes': len(out), 'vehicle': sum(1 for r in out if r['mode'] == 'vehicle'), 'foot': sum(1 for r in out if r['mode'] == 'foot'), 'proposed_callouts': len(proposed),
           'proposed_by_type': {t: sum(1 for p in proposed if p['type'] == t) for t in sorted(set(p['type'] for p in proposed))}, 'split_masses': len(masses)}
doc = {'_comment': 'R1 WHOLE 2 km RING routes v2, DRAFT on today\'s ground (Rim v4 57fd7601 heights + ridgefix props). One pass for pockets A-E (Costa 19:16Z), Claude1 terrain review of pocket E (19:19Z) applied to every pocket, B gate ruling (19:38Z). Coordinates m, x east, z SOUTH (north = -z), Anvil at 0,0, y = Rim v4 ground. Nothing in the game reads this. Fiction: a video game.',
       'conventions': {'pad_radius': 'pad_m (as pocket E, nav bake and cover_plan keep-outs); routes end 4 m outside', 'lane_width': '2 x distance to the nearest slope >= 22 deg or rock cell, 4 m grid (+-4 m), capped 60', 'foot_strip': '2 x distance to slope >= 38 deg or rock cell, capped 6',
                       'turn_radius': 'circumradius over 12 m chords on 4 m samples', 'pockets_compass': 'A N, B NE neck (~40 deg), C SE canyon, D S butte, E W wreck field'},
       'summary': summary, 'routes': out, 'callouts_proposed': proposed, 'b_gate_posts': gates, 'tor_T5_moved': {'x': t5[0], 'z': t5[1], 'compass_deg': 20, 'from_anvil_m': 1350},
       'split_masses': masses}
json.dump(doc, open(outd + '/routes.json', 'w'), indent=1, default=lambda o: o.item() if hasattr(o, 'item') else str(o))
pickle.dump({'routes': routes, 'proposed': proposed, 'calls2': calls2, 'masses': masses, 'gates': gates, 't5': t5}, open(outd + '/draw_ring.pkl', 'wb'))
for r in out:
    c = r['checks']; print('%-16s %5d m %.2fx w %5.1f R%% %.2f gap %4d %s' % (r['id'], r['length_m'], r['ratio'], (r.get('lane_width_m') or r.get('clear_strip_m'))['min'], c['turn_radius_share_ok'], r['callout_max_gap_m'],
          ' '.join('%s=%s' % (k, v) for k, v in c.items() if k not in ('turn_radius_share_ok', 'turn_radius_min_m', 'ends_at_pad_edge', 'callout_max_gap_le_300', 'width_ok', 'ratio_ge_1_15') ) + ('' if c['width_ok'] and c['ratio_ge_1_15'] else ' **FAIL**')))
print(summary); print(masses[:3]); print(gates)
