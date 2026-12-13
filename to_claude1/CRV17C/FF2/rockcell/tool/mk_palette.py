"""REFILL 24 (a) count-only palette: each ring pocket (A-E, from the nearest ringshape draft 3 piece) keeps its K most common rock kinds;
every other ring rock (r 300-2,000 m) is swapped to the palette kind nearest in size. Output {swap: {"x,z": mesh}} for the FF2_PALETTE hook.
python3 mk_palette.py <rock dump json> <pieces.json> <K> <out>. Fiction: a video game."""
import json, sys, math, collections
import numpy as np
from scipy.spatial import cKDTree
rows = json.load(open(sys.argv[1])); P = json.load(open(sys.argv[2]))['pieces']; K = int(sys.argv[3])
SIZE = {'dfb_rock_boulder_cleat_R1': 2.5, 'dfb_rock_boulder_sail_R1': 4.0, 'dfb_rock_boulder_table_R1': 5.5, 'dfb_rock_outcrop_keel_R1': 10, 'dfb_rock_outcrop_saddle_R1': 15,
        'dfb_rock_outcrop_stair_R1': 20, 'dfb_rock_cliff_brow_R1': 25, 'dfb_rock_cliff_flute_R1': 30, 'dfb_rock_cliff_ramp_R1': 35}
T = cKDTree(np.array([(p['x'], p['z']) for p in P])); pk = [p['pocket'] for p in P]
ring = [(x, z, m, pk[T.query((x, z))[1]]) for x, z, m, _ in rows if 300 < math.hypot(x, z) <= 2000 and m in SIZE]
by = collections.defaultdict(collections.Counter)
for x, z, m, p in ring: by[p][m] += 1
pal = {p: [m for m, _ in c.most_common(K)] for p, c in by.items()}
swap = {}; moved = collections.Counter()
for x, z, m, p in ring:
    if m not in pal[p]:
        n = min(pal[p], key=lambda q: abs(math.log(SIZE[q] / SIZE[m]))); swap['%.2f,%.2f' % (x, z)] = n; moved[p] += 1
json.dump({'_comment': 'count-only palette K=%d' % K, 'palette': pal, 'kinds_before': {p: len(c) for p, c in by.items()}, 'swapped': dict(moved), 'swap': swap}, open(sys.argv[4], 'w'))
print('K', K, 'palette', {p: [m.replace('dfb_rock_', '').replace('_R1', '') for m in v] for p, v in sorted(pal.items())}, 'kinds before', {p: len(c) for p, c in sorted(by.items())}, 'swapped', dict(moved))
