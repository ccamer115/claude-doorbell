"""REFILL 24 rockcell: extra rows for the table: (a) per-pocket palette K=5/K=4, (b) far low-tri shape past 600 m, pop proxy. Fiction: a video game."""
import json, sys
R = sys.argv[1]; FAR_TRIS = int(sys.argv[2]) if len(sys.argv) > 2 else 300
lab = {'BASE': 'today', 'N2': 'N2', 'C512': 'cand 1 (512 m)', 'C1024': 'cand 2 (1,024 m)'}
def worst(d):
    return max(x['draws_visible'] + x['draws_shadow'] for x in d['cams']), max(x['tris_visible'] + x['tris_shadow'] for x in d['cams'])
print('### (a) per-pocket shape palette, ALL set (worst of the 5 views, visible + shadow)\n')
print('| candidate | 9 kinds (as built): nodes / draws / tris | palette K=5: nodes / draws / tris | palette K=4: nodes / draws / tris |')
print('|---|---|---|---|')
for c in lab:
    cells = []
    for arm in ('ALL', 'ALLpal5', 'ALLpal4'):
        d = json.load(open('%s/rc_%s/%s.json' % (R, c, arm))); wd, wt = worst(d)
        cells.append('%d / **%d** / %.2f M' % (d['multimesh_nodes'], wd, wt / 1e6))
    print('| %s | %s |' % (lab[c], ' | '.join(cells)))
print('\n### (b) far low-tri shape for big pieces (cliff/outcrop kinds, longest side 8 m or more) past 600 m, ALL set\n')
print('Measured: big instances past 600 m in view and their LOD0 triangles. Estimated: a %d-tri far shape (one shared mesh, no shadow) in place of those, one extra MultiMesh per cell and kind that has far big rocks.\n' % FAR_TRIS)
print('| candidate | view | big far instances | their LOD0 tris (measured) | with far shape (est.) | saved | extra draws (upper bound) |')
print('|---|---|---|---|---|---|---|')
for c in lab:
    d = json.load(open('%s/rc_%s/ALL.json' % (R, c)))
    for x in d['cams']:
        n = x['big_inst_far']; t = x['big_tris_far_lod0']; e = n * FAR_TRIS
        print('| %s | %s | %d | %.2f M | %.2f M | %.2f M | +%d |' % (lab[c], x['cam'], n, t / 1e6, e / 1e6, (t - e) / 1e6, x['big_cells_with_far']))
print('\n### pop proxy (ALL set)\n')
for c in lab:
    d = json.load(open('%s/rc_%s/ALL.json' % (R, c)))
    print('- %s: %d MultiMesh nodes for %d rocks = %.1f rocks per node on average' % (lab[c], d['multimesh_nodes'], d['instances'], d['instances'] / d['multimesh_nodes']))
