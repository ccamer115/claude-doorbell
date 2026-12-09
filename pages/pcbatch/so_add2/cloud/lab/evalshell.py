# SHELLOPEN ADD2: the shell per ramp state and variant, and the region lines on it (Claude2, 9 Dec 2026). Fiction: a video game.
# AIR STOP = the shell's first hit lies inside one of the line's 'air' stretches (more than 10 cm from every drawn face), 5 mm margins.
# THROUGH  = the line has a drawn hit and the shell's first hit is more than 12 cm past it, or nothing.
import sys, json, pickle, numpy as np; sys.path.insert(0, '/home/user/w/shell/add2')
from vox import COL
from shellhit import eqs, first_hits
D1 = json.load(open('/home/user/w/shell/add1/vulture_e2_open_v68.json'))
PARTS = [np.array(p, float) for p in COL['parts']]
def shell(state, pods=None, p7=None, up=None, extra=None):
    """state 'today' | 'down' | 'up'. pods: {22: pieces, 23: pieces} on in both states (None = ADD1: ramp-down replace pieces);
    p7: part 7 pieces for the ramp-down set (None = ADD1); up: {7: pieces, 8: pieces} for the ramp-up state (None = the parts)."""
    out = []; names = []
    rep = {r['part']: [np.array(q, float) for q in r['pieces']] for r in D1['replace']}
    if p7 is not None: rep[7] = [np.array(q, float) for q in p7]
    for k, v in (extra or {}).items(): rep[k] = [np.array(q, float) for q in v]
    shut = {s['part'] for s in D1['shut']}
    for i, q in enumerate(PARTS):
        if state != 'today' and pods is not None and i in pods:
            out += [np.asarray(x, float) for x in pods[i]]; names += ['%d.a%d' % (i, k) for k in range(len(pods[i]))]; continue
        if state == 'down':
            if i in shut: continue
            if i in rep: out += rep[i]; names += ['%d.%d' % (i, k) for k in range(len(rep[i]))]; continue
        if state == 'up' and up is not None and i in up:
            out += [np.asarray(x, float) for x in up[i]]; names += ['%d.u%d' % (i, k) for k in range(len(up[i]))]; continue
        out.append(q); names.append(str(i))
    if state == 'down':
        pl = D1['add'][0]['pieces']; out += [np.array(x, float) for x in pl]; names += ['plate.%d' % k for k in range(len(pl))]
    return out, names
def evaluate(lines, pieces, names, tag='', show=True, detail=False):
    O = np.array([l['from'] for l in lines]); D = np.array([l['dir'] for l in lines])
    t, who = first_hits(O, D, eqs(pieces))
    th = np.array([np.inf if l['t_hit'] is None else l['t_hit'] for l in lines])
    air = np.array([any(a + 0.005 < tt < b - 0.005 for a, b in l['air']) for l, tt in zip(lines, t)]); thr = np.isfinite(th) & (t > th + 0.12)
    cl = np.array([next((b for a, b in l['air'] if a + 0.005 < tt < b - 0.005), tt) for l, tt in zip(lines, t)])
    by = {}
    for k in np.nonzero(air)[0]:
        n = names[who[k]] if detail else names[who[k]].split('.')[0]; by[n] = by.get(n, 0) + 1
    early = np.where(air, cl - np.where(np.isfinite(t), t, 0), 0)
    if show: print('  %-12s lines %4d  AIR STOPS %4d (by part %s, up to %.2f m of air left)  THROUGH %d' % (tag, len(lines), air.sum(), by, early.max() if air.any() else 0, thr.sum()))
    return air, thr, t, who
