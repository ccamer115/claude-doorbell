import sys, json; sys.path.insert(0, '/home/user/w/shell/add2')
from vox import *; from lines import *; from refine import refine
D1 = json.load(open('/home/user/w/shell/add1/vulture_e2_open_v68.json'))
parts = [np.array(p, float) for p in COL['parts']]
def down_shell(rep7=None):
    allp = []; idx = []
    rep = {r['part']: r['pieces'] for r in D1['replace']}
    if rep7 is not None: rep[7] = rep7
    shut = {s['part'] for s in D1['shut']}
    for i, q in enumerate(parts):
        if i in shut: continue
        if i in rep: allp += [np.array(x, float) for x in rep[i]]; idx += ['%d.%d' % (i, k) for k in range(len(rep[i]))]
        else: allp.append(q); idx.append(str(i))
    pl = D1['add'][0]['pieces']; allp += [np.array(x, float) for x in pl]; idx += ['plate.%d' % k for k in range(len(pl))]
    return allp, idx
plate = json.load(open('/home/user/w/shell/add1/so_plate_68.json'))
def down_lines(allp, idx):
    EQ = eqs(allp); early = []; who = {}
    for L in plate['down']:
        o = np.array(L['from']); dd = np.array(L['dir']); h = np.array(L['hit'])
        t, k = first_hit(o, dd, EQ); e = np.linalg.norm(h - o) - t; early.append(e)
        if e > 0.05: who[idx[k]] = who.get(idx[k], 0) + 1
    return np.array(early), who
if __name__ == '__main__':
    allp, idx = down_shell(); e, who = down_lines(allp, idx)
    print('ADD1 ramp down: down lines early >5cm %d max %.2f by %s' % ((e > 0.05).sum(), e.max(), who))
    G = dict(np.load('/tmp/g7o.npz'))
    p7 = [r for r in D1['replace'] if r['part'] == 7][0]['pieces']
    A = G['g'][G['air']]
    for k, q in enumerate(p7):
        a = inside(A, np.array(q, float), 1e-6).sum() * V**3
        if a > 0.2: print(' piece 7.%d air %.2f m3' % (k, a))
    out, rep = refine(p7, G)
    print('refined part 7: pieces %d -> %d, air %.2f -> %.2f' % (len(p7), len(out), sum(r[0] for r in rep), sum(r[1] for r in rep)))
    for k, r in enumerate(rep):
        if r[0] > 0.2: print('  7.%d %.2f -> %.2f %s' % (k, *r))
    allp, idx = down_shell(out); e, who = down_lines(allp, idx)
    print('refined ramp down: down lines early >5cm %d max %.2f by %s' % ((e > 0.05).sum(), e.max(), who))
