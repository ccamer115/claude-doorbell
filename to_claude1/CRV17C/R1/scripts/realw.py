"""Real-grid free width maps (Y1 ring_gates.width_map method: sampler-triangle slope > class limit or nav prop +0.5 m = closed, 2 m cells)
for wraith (tanks/hover, 22 deg) and soldier (foot, 38 deg); saved as 2 m half-width (clearance) maps over the full map. Fiction: a video game."""
import importlib.util, json, os, sys
import numpy as np
from scipy import ndimage
tree, height, outp = sys.argv[1:4]
p = os.path.join(tree, 'tools', 'desert', 'bake_nav.py'); sys.path.insert(0, os.path.dirname(p))
spec = importlib.util.spec_from_file_location('bake_nav_tree', p); bake = importlib.util.module_from_spec(spec); spec.loader.exec_module(bake)
m = json.load(open(os.path.join(tree, 'data/v68/ridgefix/desert_map.json')))
n, step, half = m['ground']['n'], m['ground']['step_m'], m['ground']['half_m']
h = np.fromfile(height, dtype='<u2').reshape(n, n).astype(np.float64) * m['code_m'] + m['offset_m']
props = json.load(open(os.path.join(tree, 'data/v68/ridgefix/props.json')))['props']
props.append({'mesh': 'tor_T5_X1', 'x': 528.0, 'z': -1133.0, 'y': 0.0, 'yaw': 0.0, 'dim': [36.0, 26.0, 36.0], 'nav': True, 'kind': 'rock'})   # T5 at its X1 spot
hn = bake.deck_overlay(m, h, step, half)[0]
out = {}
for cls in ('wraith', 'soldier'):
    sl = bake.cell_slope(hn, step); blocked = sl > bake.NAV_CLASSES[cls]['slope']
    blocked |= bake.stamp_props([q for q in props if q.get('nav')], blocked.shape, step, half, 0.5)
    out[cls] = (ndimage.distance_transform_edt(~blocked) * step).astype(np.float32)
    print(cls, blocked.shape, 'closed share', round(float(blocked.mean()), 3))
np.savez_compressed(outp, wraith=out['wraith'], soldier=out['soldier'], step=step, half=half)
