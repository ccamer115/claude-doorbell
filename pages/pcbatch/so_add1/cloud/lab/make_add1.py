# SHELLOPEN_V68 ADD1 data builder (cloud lab): the delivered vulture_e2_open_v68.json (f6a00386) + the side pods (parts 22/23) cut to the drawn pods
# + the lowered ramp plate's shot collider (an "add" entry: part 4 carried by the drawn ramp's rest -> open motion, shrunk 2.5 cm). Fiction: a video game.
import sys, json, hashlib, numpy as np
sys.path.insert(0, '/home/user/w/shell/pods')
from final_cuts import named, apply, LINES, seg_hits, ConvexHull, col
from trycut import allowed_hull
src, out = sys.argv[1], sys.argv[2]
raw = open(src, 'rb').read(); assert hashlib.sha256(raw).hexdigest().startswith('f6a00386')
d = json.loads(raw)
cs = hashlib.sha256(open('/home/user/w/shell/lab/tree/assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json', 'rb').read()).hexdigest()
assert cs == d['collision_sha256']
ORDER = ('innerB', 'innerA', 'slab', 'face')
zones = col['zones']
for sx, part in ((1, 22), (-1, 23)):
    N = named(sx); P = np.array(col['parts'][part], float)
    cur = apply(part, [N[k] for k in ORDER])
    keep = list(cur)   # every piece kept (a 1.4 litre sliver by the drawn corner at (4.0, 4.4, 9.0) too: no voxel says it is all air)
    h = sum(len(seg_hits(o, t, keep)) for o, t in LINES[part])
    assert h == 0, h
    v0 = ConvexHull(P).volume; v1 = sum(ConvexHull(q).volume for q in keep)
    print('part %d %s: %d pieces, volume %.2f -> %.2f m3 (removed %.2f); the 4 lines clear' % (part, zones[part], len(keep), v0, v1, v0 - v1))
    d['replace'].append({'part': part, 'zone': zones[part], 'cuts': ['P%d_%s' % (part, k) for k in ORDER],
                         'aabb': [P.min(0).round(4).tolist(), P.max(0).round(4).tolist()], 'npoints': len(P),
                         'pieces': [[[round(float(c), 4) for c in v] for v in q] for q in keep]})
    for k in ORDER:
        d['cuts']['P%d_%s' % (part, k)] = [[list(map(float, a)), float(b)] for a, b in N[k]]
pl = json.load(open('/home/user/w/shell/add1/plate.json'))
d['add'] = [{'like': 4, 'zone': zones[4], 'name': 'ramp_plate', 'pieces': [pl['points']] + pl['details'],
             'how': ('piece 0 = part 4 (the shut ramp) carried by the drawn RAMP mesh rest -> open rigid motion (fit residual %.1e m; faces moved in %.3f m); '
                     'pieces 1-%d = the drawn details part 4 leaves out (18 cross cleats 4 cm tall, 2 side rails), each as drawn, carried the same way') % (pl['fit_residual_max'], pl['shrink'], len(pl['details']))}]
d['_doc'] += (" ADD1 (Claude1 03:08Z 9 Dec): parts 22/23 (the side pods) cut to the drawn pods (the slab under each engine pod and the inner strip "
              "the rear shooters' lines pass, 5-8 cm off the drawn faces), swapped like the others while the ramp is down; 'add' = shapes switched ON "
              "while the ramp is down (the lowered ramp plate, part 4's damage zone and transform), off with the ramp up (part 4 is back).")
open(out, 'w', newline='\n').write(json.dumps(d, indent=1))
print('wrote', out, hashlib.sha256(open(out, 'rb').read()).hexdigest()[:8], 'replace parts', [r['part'] for r in d['replace']], 'pieces', sum(len(r['pieces']) for r in d['replace']), '+ add', len(d['add']))
