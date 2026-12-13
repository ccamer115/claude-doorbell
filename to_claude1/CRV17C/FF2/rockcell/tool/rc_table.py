"""REFILL 24 rockcell table: candidates vs N2 per view (visible + shadow draws and LOD0 triangles). python3 rc_table.py <root with rc_BASE rc_N2 rc_C512 rc_C1024>. Fiction: a video game."""
import json, sys, statistics
R = sys.argv[1]; cands = ['BASE', 'N2', 'C512', 'C1024']; label = {'BASE': 'today (2,048 m, hard 900 m)', 'N2': 'N2 control (256 m, cell SELF fade)', 'C512': 'cand 1: 512 m + per-rock fade', 'C1024': 'cand 2: 1,024 m + per-rock fade'}
for arm in ['today', 'F4', 'RS', 'F3', 'ALL']:
    D = {c: json.load(open('%s/rc_%s/%s.json' % (R, c, arm))) for c in cands}
    cams = [x['cam'] for x in D['BASE']['cams']]
    print('\n### rock set: %s (%d rocks)\n' % (arm, D['BASE']['rocks']))
    print('| candidate | MultiMesh nodes | ' + ' | '.join(cams) + ' | worst view draws | worst view tris |')
    print('|---|---|' + '---|' * len(cams) + '---|---|')
    for c in cands:
        d = D[c]; cells = []; wd = wt = 0
        for i, x in enumerate(d['cams']):
            dv = x['draws_visible'] + x['draws_shadow']; tv = x['tris_visible'] + x['tris_shadow']; wd = max(wd, dv); wt = max(wt, tv)
            n = D['N2']['cams'][i]; nd = n['draws_visible'] + n['draws_shadow']; nt = n['tris_visible'] + n['tris_shadow']
            s = '%d d (%d+%d sh) / %.2f M t' % (dv, x['draws_visible'], x['draws_shadow'], tv / 1e6)
            if c != 'N2': s += ' [vs N2 %+d d, %+.2f M]' % (dv - nd, (tv - nt) / 1e6)
            cells.append(s)
        print('| %s | %d | %s | **%d** | **%.2f M** |' % (label[c], d['multimesh_nodes'], ' | '.join(cells), wd, wt / 1e6))
