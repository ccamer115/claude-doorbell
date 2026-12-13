#!/usr/bin/env python3
"""S3-style counts for ringcover_v70 (same render/collision rules as CRV17C/S3/s3_counts.py). Usage: python -I s3_f4_counts.py <tree>"""
import json, math, sys, collections
T = sys.argv[1].rstrip('/') + '/'
props = json.load(open(T + 'data/v68/ridgefix/props.json'))['props']
add = json.load(open(T + 'data/v70/ringcover/props_add.json'))['props']
des = json.load(open(T + 'data/v66/desert/desert.json'))
man = json.load(open(T + 'assets/candidates/astra/dfb01_r1/dfb_rock_R1_manifest.json'))
def val(k):
    for sec in des.values():
        if isinstance(sec, dict) and k in sec: return sec[k]
    return des.get(k)
CELL = float(val('rockcell_m')); tri = {p['mesh']: p['triangles'] for p in man['pieces']}
drawn = [p for p in props if p['nav'] and p.get('mesh')]
have = {(p['mesh'], math.floor(p['x'] / CELL), math.floor(p['z'] / CELL)) for p in drawn}
new = {(p['mesh'], math.floor(p['x'] / CELL), math.floor(p['z'] / CELL)) for p in add} - have
def worst(pl):
    g = collections.defaultdict(list)
    for p in pl: g[(int(p['x'] // 100), int(p['z'] // 100))].append(p)
    best = (0, None)
    for x in range(-2000, 2001, 50):
        for z in range(-2000, 2001, 50):
            if math.hypot(x, z) > 2000: continue
            n = sum(1 for gx in range(int(x // 100) - 3, int(x // 100) + 4) for gz in range(int(z // 100) - 3, int(z // 100) + 4)
                    for p in g.get((gx, gz), ()) if (p['x'] - x) ** 2 + (p['z'] - z) ** 2 < 90000)
            if n > best[0]: best = (n, (x, z))
    return best
w0 = worst(drawn); w1 = worst(drawn + add)
c = collections.Counter(p['mesh'] for p in add)
out = {'rule': 'one MultiMesh per (kind, %d m cell); bodies = nav rocks within 300 m of the player' % CELL, 'new_instances': len(add),
       'by_mesh': dict(c), 'tris_added_full_detail': sum(tri[m] * n for m, n in c.items()), 'new_multimesh_cells_draws': len(new),
       'worst_bodies_300m_before': w0[0], 'worst_bodies_300m_after': w1[0], 'worst_spot_after': w1[1]}
print(json.dumps(out, indent=1))
