"""Beetle floor check: scarab grid (tree bake_nav.class_grid) with today's props + T5 + every R1 v3.2 post (pinch posts, B gate tors, heavy gate posts),
16 compass bearings, ring edge r 2,000 -> pad edge r 300 (AA1 walker endpoints): reach = same open component. Fiction: a video game."""
import importlib.util, json, math, os, sys
import numpy as np
tree, height, routes_p = sys.argv[1:4]
p = os.path.join(tree, 'tools', 'desert', 'bake_nav.py'); sys.path.insert(0, os.path.dirname(p))
spec = importlib.util.spec_from_file_location('bk', p); bake = importlib.util.module_from_spec(spec); spec.loader.exec_module(bake)
m = json.load(open(os.path.join(tree, 'data/v68/ridgefix/desert_map.json')))
n, step, half = m['ground']['n'], m['ground']['step_m'], m['ground']['half_m']
h = np.fromfile(height, dtype='<u2').reshape(n, n).astype(np.float64) * m['code_m'] + m['offset_m']
props = json.load(open(os.path.join(tree, 'data/v68/ridgefix/props.json')))['props']
props.append({'mesh': 'tor_T5_X1', 'x': 528.0, 'z': -1133.0, 'y': 0.0, 'yaw': 0.0, 'dim': [36.0, 26.0, 36.0], 'nav': True, 'kind': 'rock'})
R = json.load(open(routes_p)); posts = []
for r in R['routes']:
    for q in r['pinch'].get('posts', []): posts.append((q['x'], q['z'], q['footprint_radius_m']))
for hg in R['heavy_gates']:
    for q in hg['posts']: posts.append((q['x'], q['z'], q['footprint_radius_m']))
arms = {'today+T5': list(props), 'with R1 v3.2 posts': list(props) + [{'mesh': 'post', 'x': x, 'z': z, 'y': 0.0, 'yaw': 0.0, 'dim': [2 * rr, 8.0, 2 * rr], 'nav': True, 'kind': 'rock'} for x, z, rr in posts]}
deck = bake.deck_overlay(m, h, step, half); cfg = bake.NAV_CLASSES['scarab']; cell = cfg['cell']
def ij(x, z): return int((z + half) / cell), int((x + half) / cell)
for arm, pr in arms.items():
    openm, _, lab, _ = bake.class_grid('scarab', cfg, h, step, half, pr, deck, m)
    ok = []
    for k in range(16):
        b = 22.5 * k; t = math.radians(b)
        def comps(r, rad):
            i, j = ij(r * math.sin(t), -r * math.cos(t)); kk = int(rad / cell); sub = lab[i - kk:i + kk + 1, j - kk:j + kk + 1]
            return set(np.unique(sub).tolist()) - {0, 65535}
        a = comps(2000, 42); g = set()
        for bb in np.arange(b - 30, b + 31, 5):   # goal = the pad band r 300-330 near this side (AA1 walker goal is the pad edge)
            tt = math.radians(bb); i, j = ij(315 * math.sin(tt), -315 * math.cos(tt)); g |= set(np.unique(lab[i - 4:i + 5, j - 4:j + 5]).tolist()) - {0, 65535}
        ok.append((b, bool(a & g)))
    good = [b for b, o in ok if o]; sides = len({int(((b + 45) % 360) // 90) for b in good})
    print('%-20s posts %3d  Beetle reach %2d/16 from %d sides: %s' % (arm, len(posts) if 'posts' in arm else 0, len(good), sides, ' '.join('%g' % b for b in good)))
