#!/usr/bin/env python3
"""CRV17C T1 F4 side gauge: cover hops on the ring's foot routes with POI pads counted as objective ground (the extractor/base pads are kept
clear on purpose; their structures are not in props.json, so P2 counts them bare). Same rule as P2 ring2.py otherwise (cover = nav prop >= 1 m
within 20 m of the route line, 2 m samples, 300-2,000 m). Usage: python -I f4_check.py <P2 RING_OUT dir with ring.pkl> <tree>
Targets (Q1 F4): share of hops > 54 m <= 0.10, worst hop <= 120 m, p90 <= 60 m. Exit 0 only if all pass."""
import sys, json, math, pickle
import numpy as np
from scipy.spatial import cKDTree
d = pickle.load(open(sys.argv[1].rstrip('/') + '/ring.pkl', 'rb'))
dm = json.load(open(sys.argv[2].rstrip('/') + '/data/v68/ridgefix/desert_map.json'))
pads = [(v['x'], v['z'], v['pad_m']) for k, v in dm['pois'].items() if v.get('pad_m') and k != 'firebase_anvil']
t = cKDTree(np.array([(x, z) for x, z, h in d['coverobj']]))
g = []
for b, ux, uz, ts in d['froutes']:
    pts = np.c_[ts * ux, ts * uz]
    inpad = np.array([any(math.hypot(x - px, z - pz) < pr for px, pz, pr in pads) for x, z in pts])
    has = np.array([len(i) > 0 for i in t.query_ball_point(pts, 20.0)]) | inpad
    e = np.unique(np.r_[300, ts[has], ts[-1]]); gg = np.diff(e); g += list(gg[gg > 2.01])
g = np.array(g); r = [(g > 54).mean() <= 0.10, g.max() <= 120, np.percentile(g, 90) <= 60]
print('F4PAD hops %d | share > 54 m %.3f | worst %.0f m | p90 %.0f m -> %s' % (len(g), (g > 54).mean(), g.max(), np.percentile(g, 90), 'PASS' if all(r) else 'FAIL'))
sys.exit(0 if all(r) else 1)
