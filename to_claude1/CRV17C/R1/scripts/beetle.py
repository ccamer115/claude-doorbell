"""Beetle-size (scarab grid) least-cost lines through pockets B and E on today's ground (ridgefix props + T5 at X1), the grid the game's
nav_scarab.bin is baked from (tree bake_nav.class_grid). Fiction: a video game. Usage: beetle.py <tree> <height> <out.json>"""
import importlib.util, json, math, os, sys
import numpy as np
from scipy import ndimage
from skimage.graph import MCP_Geometric
tree, height, outp = sys.argv[1:4]
p = os.path.join(tree, 'tools', 'desert', 'bake_nav.py'); sys.path.insert(0, os.path.dirname(p))
spec = importlib.util.spec_from_file_location('bk', p); bake = importlib.util.module_from_spec(spec); spec.loader.exec_module(bake)
m = json.load(open(os.path.join(tree, 'data/v68/ridgefix/desert_map.json')))
n, step, half = m['ground']['n'], m['ground']['step_m'], m['ground']['half_m']
h = np.fromfile(height, dtype='<u2').reshape(n, n).astype(np.float64) * m['code_m'] + m['offset_m']
props = json.load(open(os.path.join(tree, 'data/v68/ridgefix/props.json')))['props']
props.append({'mesh': 'tor_T5_X1', 'x': 528.0, 'z': -1133.0, 'y': 0.0, 'yaw': 0.0, 'dim': [36.0, 26.0, 36.0], 'nav': True, 'kind': 'rock'})
deck = bake.deck_overlay(m, h, step, half)
cfg = bake.NAV_CLASSES['scarab']; cell = cfg['cell']
openm, _, lab, _ = bake.class_grid('scarab', cfg, h, step, half, props, deck, m)
N = openm.shape[0]
def ij(x, z): return int((z + half) / cell), int((x + half) / cell)
def xz(i, j): return (-half + (j + 0.5) * cell, -half + (i + 0.5) * cell)
clr = ndimage.distance_transform_edt(openm) * cell          # distance from the open region's edge (centre-line room)
cost = np.where(openm, 1.0 + 2.0 * np.exp(-clr / 20.0), np.inf)
out = {'_comment': 'scarab-grid least-cost lines (Beetle-size walker), today ground + T5; compass bearings (0 = north), game coords x east z south', 'lines': []}
for pocket, brgs in (('B', (22.5, 45.0, 67.5)), ('E', (247.5, 270.0, 292.5))):
    for b in brgs:
        t = math.radians(b); a = (2000 * math.sin(t), -2000 * math.cos(t)); g = (300 * math.sin(t), -300 * math.cos(t))
        si, sj = ij(*a); gi, gj = ij(*g)
        # nearest open cells
        def near(i, j):
            for k in range(0, 30):
                sub = openm[i - k:i + k + 1, j - k:j + k + 1]
                if sub.any(): rr, cc = np.nonzero(sub); q = np.argmin((rr - k) ** 2 + (cc - k) ** 2); return (i - k + rr[q], j - k + cc[q])
            return None
        s = near(si, sj); e = near(gi, gj)
        if s is None or e is None or lab[s] != lab[e] or lab[s] in (0, 65535):
            out['lines'].append({'pocket': pocket, 'bearing': b, 'result': 'no Beetle line (start/goal not in one open component)'}); print(pocket, b, 'NO'); continue
        mc = MCP_Geometric(cost); mc.find_costs([s], [e]); tr = mc.traceback(e)
        P = np.array([xz(i, j) for i, j in tr]); L = float(np.hypot(*np.diff(P, axis=0).T).sum())
        P = P[::2] if len(P) > 4 else P
        out['lines'].append({'pocket': pocket, 'bearing': b, 'result': 'ok', 'len_m': round(L), 'ratio': round(L / 1700.0, 3), 'pts': [[round(float(x), 1), round(float(z), 1)] for x, z in P],
                             'min_room_m': round(float(min(clr[i, j] for i, j in tr[10:-10])) if len(tr) > 20 else 0.0, 1)})
        print(pocket, b, 'ok', round(L), round(L / 1700, 2))
json.dump(out, open(outp, 'w'), indent=1)
