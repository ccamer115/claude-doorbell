"""FF2 table: per arm x camera counts and deltas vs today (same cell size). python3 ff2_table.py <outdir> > table.md. Fiction: a video game."""
import json, sys, os, glob
O = sys.argv[1]
arms = {os.path.basename(f)[:-5]: json.load(open(f)) for f in sorted(glob.glob(O + '/*.json'))}
order = ['today', 'F2', 'F3', 'F4', 'F5', 'RS', 'T1', 'ALL', 'today_c512', 'ALL_c512', 'today_c256', 'F4_c256', 'ALL_c256']
order = [a for a in order if a in arms] + [a for a in arms if a not in order]
def base(a): return 'today' + (a[a.index('_c'):] if '_c' in a else '')
cams = [c['cam'] for c in arms['today']['cams']]
print('| arm | rocks | LOD0 tris, all instances | MultiMesh nodes | ' + ' | '.join(cams) + ' | sum draws (vis+shadow) | sum tris (vis+shadow) |')
print('|---|---|---|---|' + '---|' * len(cams) + '---|---|')
rank = []
for a in order:
    d = arms[a]; b = arms.get(base(a)); cells = []; sd = st = 0; bd = bt = 0
    for i, c in enumerate(d['cams']):
        cb = b['cams'][i] if b else None
        dv, tv = c['draws_visible'], c['tris_visible']; ds, ts = c['draws_shadow'], c['tris_shadow']
        sd += dv + ds; st += tv + ts
        if cb: bd += cb['draws_visible'] + cb['draws_shadow']; bt += cb['tris_visible'] + cb['tris_shadow']
        s = '%d d / %.2f M t (sh %d / %.2f M) / %d m' % (dv, tv / 1e6, ds, ts / 1e6, c['unique_meshes_in_view'])
        if cb and a != base(a):
            s += ' **[%+d d, %+.2f M t, sh %+d / %+.2f M]**' % (dv - cb['draws_visible'], (tv - cb['tris_visible']) / 1e6, ds - cb['draws_shadow'], (ts - cb['tris_shadow']) / 1e6)
        cells.append(s)
    extra = '' if a == base(a) or not b else ' (%+d)' % (sd - bd)
    extrat = '' if a == base(a) or not b else ' (%+.2f M)' % ((st - bt) / 1e6)
    print('| %s | %d | %.2f M | %d | %s | %d%s | %.2f M%s |' % (a, d['rocks'], d['tris_all_instances_lod0'] / 1e6, d['multimesh_nodes'], ' | '.join(cells), sd, extra, st / 1e6, extrat))
    if b and a != base(a):
        worst_t = max((c['tris_visible'] + c['tris_shadow']) - (cb['tris_visible'] + cb['tris_shadow']) for c, cb in zip(d['cams'], b['cams']))
        worst_d = max((c['draws_visible'] + c['draws_shadow']) - (cb['draws_visible'] + cb['draws_shadow']) for c, cb in zip(d['cams'], b['cams']))
        rank.append((a, worst_t, worst_d, st - bt, sd - bd))
print('\nRanking (single switches at today\'s 2,048 m cells; worst camera, visible + shadow):')
for a, wt, wd, tt, td in sorted([r for r in rank if r[0] in ('F2', 'F3', 'F4', 'F5', 'RS')], key=lambda r: -(r[1] + 20000 * r[2])):
    print('- %s: worst camera %+.2f M tris, %+d draws; 5-camera sum %+.2f M tris, %+d draws' % (a, wt / 1e6, wd, tt / 1e6, td))
for a, wt, wd, tt, td in rank:
    if a not in ('F2', 'F3', 'F4', 'F5', 'RS'):
        print('- (set) %s: worst camera %+.2f M tris, %+d draws; sum %+.2f M tris, %+d draws' % (a, wt / 1e6, wd, tt / 1e6, td))
