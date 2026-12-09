# SHELLOPEN ADD2 data file + region truth lines (Claude2, 9 Dec 2026). Fiction: a video game.
# out: <dir>/vulture_e2_open_v68.json (ADD1's file + "always" pods, part 7 ramp-down pieces split, "replace_up" parts 7/8, "lab" reds)
#      <dir>/so_regions_68.json (the region lines and which ramp state each is measured in)
import sys, json, pickle, numpy as np; sys.path.insert(0, '/home/user/w/shell/add2')
from vox import COL
out = sys.argv[1]
D1 = json.load(open('/home/user/w/shell/add1/vulture_e2_open_v68.json'))
def r4(pcs): return [[[round(float(c), 4) for c in v] for v in p] for p in pcs]
def guard(part):
    P = np.array(COL['parts'][part], float)
    return {'part': part, 'zone': 'HULL', 'aabb': [[round(float(x), 4) for x in P.min(0)], [round(float(x), 4) for x in P.max(0)]], 'npoints': len(P)}
rep1 = {r['part']: r for r in D1['replace']}
for p in (7, 8, 22, 23):   # the ADD1 guards are the parts' own points and bounds
    g = guard(p); assert g['npoints'] == rep1[p]['npoints'] and np.allclose(g['aabb'], rep1[p]['aabb'], atol=0.002), p
D = {k: v for k, v in D1.items()}
D['_doc'] = D1['_doc'] + (" ADD2 (Claude1 04:12Z + 05:04Z 9 Dec): 'always' = parts 22/23 (the side pods) cut to the drawn pod, strip and gear well (64 / 69 convex"
    " pieces: 48 cut to the drawn faces, then ADD1's 4 pod cuts taken out; every voxel within 5 cm of a drawn face or inside a drawn solid kept), ON in both ramp states; part 7's ramp-down pieces each split"
    " to the drawn faces where they held open air (29 -> %d pieces; the last 16 = the stair piece and the hinge piece, 8 each, on 2.5 cm voxels);"
    " 'replace_up' = parts 7/8 cut to the shut ramp's top face (|x| <= 1.55, under the plane 0.997 y - 0.08 z = 4.152, z -2.76..8.76), ON while the"
    " ramp is up (part 4 shuts the opening). 'lab' = lab reds only (REACH_SHELLOPEN_CONTROL). Built by make_add2.py.")
R = pickle.load(open('/tmp/p7_refined.pkl', 'rb')); p7n = [q for k, v in R for q in v]
n_st = len(R[27][1]); n_hg = len(R[28][1]); i_st = list(range(len(p7n) - n_st - n_hg, len(p7n) - n_hg)); i_hg = list(range(len(p7n) - n_hg, len(p7n)))
assert R[27][0] == 'stair' and R[28][0] == 'hinge'
D['replace'] = []
for r in D1['replace']:
    if r['part'] in (22, 23): continue
    r = dict(r)
    if r['part'] == 7: r['pieces'] = r4(p7n); r['add2'] = 'each ADD1 piece split where it held open air; stair pieces %s, hinge pieces %s' % (i_st, i_hg)
    D['replace'].append(r)
pods = {p: pickle.load(open('/tmp/pods_%d_c.pkl' % p, 'rb')) for p in (22, 23)}
D['always'] = [dict(guard(p), pieces=r4(pods[p]), how='bottom-up merge of 30 cm cells (5 cm voxels, budget 48), then minus ADD1 cuts (podsc.py): every line ADD1 opened stays open') for p in (22, 23)]
sys.path.insert(0, '/home/user/w/shell/pods'); import p78up
new, e = p78up.test(1.55, show=False); assert (e > 0.05).sum() == 0
D['replace_up'] = [dict(guard(p), pieces=r4(new[p]), how='part minus the notch under the shut ramp top face (|x| <= 1.55)') for p in (7, 8)]
p7a = [r for r in D1['replace'] if r['part'] == 7][0]['pieces']
D['lab'] = {
    'nopods': {'always_off': [22, 23]},
    'add1pods': {'always_off': [22, 23], 'replace_add': [r for r in D1['replace'] if r['part'] in (22, 23)]},
    'noup': {'up_off': [7, 8]},
    'oldhinge': {'replace_swap': [{'part': 7, 'drop': i_hg, 'add': [p7a[28]]}]},
    'oldstair': {'replace_swap': [{'part': 7, 'drop': i_st, 'add': [p7a[27]]}]},
    'oldp7': {'replace_swap': [{'part': 7, 'drop': list(range(len(p7n))), 'add': p7a}]},
}
json.dump(D, open(out + '/vulture_e2_open_v68.json', 'w'), separators=(',', ':'))
# region lines
L = []
for f in ('pods22', 'pods23', 'p7', 'p7all', 'up', 'plate', 'eye'): L += json.load(open('/tmp/lines_%s.json' % f))
for l in L:
    l.pop('through', None); l.pop('clear', None)
states = {}
for l in L:
    r = l['region']
    states[r] = ['open', 'up'] if r[:3] in ('POD', 'GEA', 'STR') else (['up'] if r in ('UP', 'UPPLATE', 'EYEUP') else ['open'])
gate = {r: ('zero' if r in ('UP', 'UPPLATE', 'HINGEPLATE') else ('report' if r.startswith('EYE') or r.startswith('STAIR') or r.startswith('STRIP') or r in ('HINGEIN', 'CABININ', 'STAIRIN') else 'fewer')) for r in states}
RG = {'_doc': "SHELLOPEN ADD2 region lines (Claude2, 9 Dec 2026), E2 craft frame, from the drawn model (ramp down = 'rampopen' pose, ramp up = 'rest'). "
      "Each line: from, dir (unit), hit = its first drawn hit (null = it leaves the craft), t_hit, air = the stretches [a, b] (m along the line) where it is "
      "more than 10 cm from every drawn triangle (exact: the 10 cm prisms, edge capsules and vertex balls of the triangles). Regions: POD/GEAR/STRIP 22|23 "
      "(through open air the ADD1 pod pieces held; ...G = shooters on the ground near the craft, eye 0.5-2.0 m), HINGE / STAIR / CABIN (through ADD1 part 7 "
      "pieces' air; ...IN = shooters in open air inside part 7, ...G ground), HINGEPLATE / UPPLATE (so_plate_68 lines), UP (through the air under the shut "
      "ramp in part 8), EYEDOWN / EYEUP (players on the cabin / bay floor, eye 1.6 or 1.0 m, shooting within 35 deg of level). Gates: zero = no AIR STOP; "
      "fewer = fewer AIR STOPS than TODAY's shell in the same run; report = printed only (STAIR, STRIP, EYE and the ...IN lines: shooters inside a part, whose rounds pass that part TODAY; the shot trimesh job). Every gated region also: NEW THROUGH 0. Made by genlines.py.",
      'states': states, 'gate': gate, 'lines': L}
json.dump(RG, open(out + '/so_regions_68.json', 'w'), separators=(',', ':'))
print('data: replace %s, always %s, replace_up %s; regions %d lines in %d regions' % ([(r['part'], len(r['pieces'])) for r in D['replace']], [(r['part'], len(r['pieces'])) for r in D['always']], [(r['part'], len(r['pieces'])) for r in D['replace_up']], len(L), len(states)))
print({r: sum(1 for l in L if l['region'] == r) for r in states})
