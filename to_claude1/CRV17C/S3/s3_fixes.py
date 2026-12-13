#!/usr/bin/env python3
"""CRV17C S3 part 2: count a schematic candidate layout per Q1 fix (pieces placed by the Q1 numbers, existing kinds only),
then new (kind, cell) MultiMeshes = new draws, triangles, and the worst collision-body count within 300 m. python -I s3_fixes.py <tree>"""
import json, math, sys, collections, random
T = sys.argv[1].rstrip('/') + '/'
props = json.load(open(T + 'data/v68/ridgefix/props.json'))['props']
man = json.load(open(T + 'assets/candidates/astra/dfb01_r1/dfb_rock_R1_manifest.json'))
today = json.load(open('/tmp/s3_today.json'))
tri = {p['mesh']: p['triangles'] for p in man['pieces']}
L = {p['mesh']: p['dimensions_game_XYZ'][0] for p in man['pieces']}
CELL = 2048.0
pre = 'dfb_rock_'; K = lambda s: pre + s + '_R1'
drawn = [p for p in props if p['nav'] and p.get('mesh')]
have = {(p['mesh'], math.floor(p['x'] / CELL), math.floor(p['z'] / CELL)) for p in drawn}
def along_arc(r, a0, a1, kinds, overlap=0.9):
    out = []; s = r * math.radians(a0); end = r * math.radians(a1); i = 0
    while s < end:
        m = K(kinds[i % len(kinds)]); a = s / r
        out.append({'mesh': m, 'x': r * math.sin(a), 'z': -r * math.cos(a)}); s += L[m] * overlap; i += 1
    return out
fix = collections.OrderedDict()
# F1: inner belt r 950, 55 % of each quadrant arc in two runs (gates + slots fill the rest); outer belt r 1500, 40 %; one 200 m massif per quadrant (2 rows)
f1 = []
for q in range(4):
    b = q * 90
    f1 += along_arc(950, b + 4, b + 4 + 24.75, ['cliff_ramp', 'cliff_flute', 'cliff_brow'])
    f1 += along_arc(950, b + 50, b + 50 + 24.75, ['cliff_ramp', 'cliff_flute', 'cliff_brow'])
    f1 += along_arc(1500, b + 20, b + 56, ['outcrop_stair', 'outcrop_saddle', 'cliff_brow'])
    a = math.radians(b + 70)
    for row in (-7, 7):
        f1 += along_arc(600 + row, math.degrees(a) - 9.5, math.degrees(a) + 9.5, ['cliff_ramp', 'cliff_flute', 'cliff_brow'])
fix['F1'] = f1
# F4: clumps from s3_counts (gaps > 54 m -> one clump per 45 m), 2 / 4 / 6 rocks; counted at 4, boulder mix 1/3 each
random.seed(4); f4 = []
for i in range(today['F4']['clumps']):
    a = random.uniform(0, 360); r = random.uniform(350, 1950)
    for j in range(4):
        f4.append({'mesh': K(['boulder_sail', 'boulder_table', 'boulder_cleat'][j % 3]), 'x': r * math.sin(math.radians(a)) + random.uniform(-4, 4), 'z': -r * math.cos(math.radians(a)) + random.uniform(-4, 4)})
fix['F4'] = f4
# F5: 7 tors, 4 cliff pieces each, W and N
f5 = []
for (x, z) in ((-1300, -200), (-1100, 500), (-1700, -900), (-300, -1500), (400, -1700), (-900, -1250), (-1600, 300)):
    for m in ('cliff_flute', 'cliff_flute', 'cliff_brow', 'cliff_brow'):
        f5.append({'mesh': K(m), 'x': x, 'z': z})
fix['F5'] = f5
# F6: 3 breaker clumps x 4 keels on E-W corridors
fix['F6'] = [{'mesh': K('outcrop_keel'), 'x': x + 12 * j, 'z': z} for (x, z) in ((1200, -300), (-1400, 900), (900, 600)) for j in range(4)]
def worst_bodies(extra):
    pl = drawn + extra; g = collections.defaultdict(list)
    for p in pl: g[(int(p['x'] // 100), int(p['z'] // 100))].append(p)
    best = (0, None)
    for x in range(-2000, 2001, 50):
        for z in range(-2000, 2001, 50):
            if math.hypot(x, z) > 2000: continue
            n = sum(1 for gx in range(int(x // 100) - 3, int(x // 100) + 4) for gz in range(int(z // 100) - 3, int(z // 100) + 4)
                    for p in g.get((gx, gz), ()) if (p['x'] - x) ** 2 + (p['z'] - z) ** 2 < 90000)
            if n > best[0]: best = (n, (x, z))
    return best
res = collections.OrderedDict(); allx = []
for k, ps in fix.items():
    c = collections.Counter(p['mesh'] for p in ps)
    newcells = {(p['mesh'], math.floor(p['x'] / CELL), math.floor(p['z'] / CELL)) for p in ps} - have
    wb = worst_bodies(ps)
    res[k] = {'new_instances': len(ps), 'by_mesh': {m.replace(pre, '').replace('_R1', ''): n for m, n in c.items()}, 'tris_added_full_detail': sum(tri[m] * n for m, n in c.items()),
              'new_multimesh_cells_draws': len(newcells), 'new_cells': sorted(newcells), 'worst_bodies_300m': wb[0], 'worst_spot': wb[1]}
    allx += ps
newcells = {(p['mesh'], math.floor(p['x'] / CELL), math.floor(p['z'] / CELL)) for p in allx} - have
wb = worst_bodies(allx)
res['ALL'] = {'new_instances': len(allx), 'tris_added_full_detail': sum(tri[p['mesh']] for p in allx), 'new_multimesh_cells_draws': len(newcells), 'worst_bodies_300m': wb[0], 'worst_spot': wb[1]}
# F3: reassignment only; floor of the top-mesh share with the 3 boulder kinds
rc = today['today_ring']['by_mesh']; nb = sum(v for m, v in rc.items() if 'boulder' in m); n = sum(rc.values())
res['F3'] = {'new_instances': 0, 'boulder_share_of_ring_rocks': round(nb / n, 3), 'best_top_share_with_3_boulder_kinds': round(nb / n / 3, 3),
             'boulder_kinds_needed_for_0.25': math.ceil(nb / n / 0.25), 'new_draws_if_k_new_meshes': 'k x 4 cells (one MultiMesh per kind per 2048 m cell around Anvil)'}
res['F2'] = {'new_instances': 0, **today['F2']}
json.dump(res, open('/mnt/project-files/CRV17C/S3/s3_fix_counts.json', 'w'), indent=1)
print(json.dumps(res, indent=1, default=str))
