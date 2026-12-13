#!/usr/bin/env python3
# REFILL 30 condition 3 (F2/F4 side): which rock bodies does each survival Titan Beetle straight line (16 bearings x 22.5 deg,
# r 475 -> 160 m, point = (r sin b, -r cos b); beetle_drive.gd steers straight) cross? The line is walked every 0.5 m like AA1's
# soldier-grid walk (centre line); a body is crossed when the point is inside its turned footprint box grown by --grow_m
# (soldier clearance + half a 2 m nav cell). Bodies: today's props (data/v68/ridgefix, the props F2/F4 read) (nav, 1 m or taller) with F2 moves applied, ringshape
# pieces, F4 boulders. Each crossed body is labelled OLD (today's, unmoved), F2 (a moved rock), RINGSHAPE or F4 (new).
# usage: python3 -I cond3_cross.py <tree> <moves.json> <pieces.json> <f4.json> <out.json> [--grow_m 1.5]
import json, math, argparse
ap = argparse.ArgumentParser()
for k in ('tree', 'moves', 'pieces', 'f4', 'out'): ap.add_argument(k)
ap.add_argument('--grow_m', type=float, default=1.5)
ap.add_argument('--beetle_half_m', type=float, default=0.0)   # 0 = centre line (AA1 count); e.g. 12 = Beetle body width
a = ap.parse_args()
props = json.load(open(a.tree.rstrip('/') + '/data/v68/ridgefix/props.json'))['props']
moved = {}
for m in json.load(open(a.moves))['moves']: moved[m['i']] = m
B = []
for i, p in enumerate(props):
    if not p.get('nav') or p['dim'][1] < 1.0: continue
    if i in moved: B.append(('F2', 'prop%d' % i, p['mesh'], moved[i]['x'], moved[i]['z'], p.get('yaw', 0.0), p['dim'], (p['x'], p['z'])))
    else: B.append(('OLD', 'prop%d' % i, p['mesh'], p['x'], p['z'], p.get('yaw', 0.0), p['dim'], None))
for q in json.load(open(a.pieces))['pieces']:
    if q['dim'][1] < 1.0: continue
    B.append(('RINGSHAPE' + ('/texture-clumped' if q.get('clump30') else '/' + q['role']), q['id'], q['mesh'], q['x'], q['z'], q.get('yaw', 0.0), q['dim'], None))
for j, q in enumerate(json.load(open(a.f4))['props']):
    B.append(('F4', 'f4_%d' % j, q['mesh'], q['x'], q['z'], q.get('yaw', 0.0), q['dim'], None))
def inside(px, pz, b, grow):
    _, _, _, x, z, yaw, dim, _ = b
    dx, dz = px - x, pz - z; c, s = math.cos(yaw), math.sin(yaw)
    lx = c * dx - s * dz; lz = s * dx + c * dz       # into the body's frame (Godot Y rotation)
    return abs(lx) <= dim[0] / 2 + grow and abs(lz) <= dim[2] / 2 + grow
rows = []; tot = {'OLD': 0, 'F2': 0, 'RINGSHAPE': 0, 'F4': 0}
for k in range(16):
    br = math.radians(22.5 * k); u, w = math.sin(br), -math.cos(br)
    near = [b for b in B if 150 - 40 < b[3] * u + b[4] * w < 485 + 40 and abs(b[3] * w - b[4] * u) < 60]
    hit = {}
    for t in range(0, 631):
        r = 475 - t * 0.5; px, pz = r * u, r * w
        for off in ([0.0] if a.beetle_half_m <= 0 else [-a.beetle_half_m, 0.0, a.beetle_half_m]):
            qx, qz = px + off * w * -1, pz + off * u
            for b in near:
                if b[1] not in hit and inside(qx, qz, b, a.grow_m): hit[b[1]] = (b, r)
    for name, (b, r) in sorted(hit.items(), key=lambda kv: -kv[1][1]):
        kind = b[0].split('/')[0]; tot[kind] += 1
        rows.append({'bearing': 22.5 * k, 'r_m': round(r, 1), 'kind': b[0], 'id': name, 'mesh': b[2], 'x': round(b[3], 1), 'z': round(b[4], 1),
                     'dim': [round(v, 1) for v in b[6]], 'f2_from': [round(v, 1) for v in b[7]] if b[7] else None})
lines_blocked = sorted(set(r['bearing'] for r in rows))
new_lines = sorted(set(r['bearing'] for r in rows if r['kind'].split('/')[0] in ('F4',) or r['kind'] == 'RINGSHAPE/texture-clumped' or r['kind'] == 'F2'))
out = {'grow_m': a.grow_m, 'beetle_half_m': a.beetle_half_m, 'bodies_crossed': tot, 'lines_with_a_crossing': lines_blocked,
       'lines_crossing_new_F2_F4_or_moved_texture': new_lines, 'rows': rows}
json.dump(out, open(a.out, 'w'), indent=1)
print('COND3', json.dumps({k: out[k] for k in ('grow_m', 'beetle_half_m', 'bodies_crossed', 'lines_with_a_crossing', 'lines_crossing_new_F2_F4_or_moved_texture')}))
for r in rows: print('  %5.1f deg r %5.1f  %-28s %-8s %-30s (%7.1f, %7.1f) dim %s%s' % (r['bearing'], r['r_m'], r['kind'], r['id'], r['mesh'], r['x'], r['z'], r['dim'], ('  F2 from %s' % r['f2_from']) if r['f2_from'] else ''))
