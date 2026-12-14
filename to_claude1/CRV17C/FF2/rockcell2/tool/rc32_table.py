"""REFILL 32 table: per view, visible + shadow draws and LOD0 triangles, configs vs TODAY and N2. python3 rc32_table.py <ff2 root>. Fiction: a video game."""
import json, sys, os
R = sys.argv[1]
cf = [('TODAY', 'today (2,048 m cells, hard 900 m)'), ('N2', 'N2 control (256 m, cell fade)'), ('C512', 'cand 1 (512 m + per-rock fade)'),
      ('C512PAL', 'cand 1 + K5 palette'), ('C512FAR', 'cand 1 + far shape'), ('COMBO', '**cand 1 + K5 + far (combined arm)**'),
      ('C512PALK4', 'cand 1 + K4 palette (ALL only)'), ('COMBOK4', 'cand 1 + K4 + far (ALL only)'), ('COMBO128', 'cand 1 + K5 + far, 128 m far cells')]
for arm in ['today', 'F4', 'RS', 'F3', 'ALL']:
    D = {}
    for c, _ in cf:
        f = '%s/r32_%s/%s.json' % (R, c, arm)
        if os.path.exists(f): D[c] = json.load(open(f))
    cams = [x['cam'] for x in D['TODAY']['cams']]
    print('\n### rock set: %s (%d rocks)\n' % (arm, D['TODAY']['rocks']))
    print('| config | nodes | ' + ' | '.join(cams) + ' | worst draws | worst tris | vs TODAY | vs N2 |')
    print('|---|---|' + '---|' * len(cams) + '---|---|---|---|')
    W = {}
    for c, lab in cf:
        if c not in D: continue
        d = D[c]; cells = []; wd = wt = 0
        for x in d['cams']:
            dv = x['draws_visible'] + x['draws_shadow']; tv = x['tris_visible'] + x['tris_shadow']; wd = max(wd, dv); wt = max(wt, tv)
            cells.append('%d (%d+%d) / %.2f M' % (dv, x['draws_visible'], x['draws_shadow'], tv / 1e6))
        W[c] = (wd, wt)
        vt = '%+d d, %+.2f M' % (wd - W['TODAY'][0], (wt - W['TODAY'][1]) / 1e6) if c != 'TODAY' else ''
        vn = '%+d d, %+.2f M' % (wd - W['N2'][0], (wt - W['N2'][1]) / 1e6) if 'N2' in W and c != 'N2' else ''
        print('| %s | %d | %s | **%d** | **%.2f M** | %s | %s |' % (lab, d['multimesh_nodes'], ' | '.join(cells), wd, wt / 1e6, vt, vn))
