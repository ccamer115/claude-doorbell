import sys, numpy as np
sys.argv = [sys.argv[0], sys.argv[1], 'x']
exec(open('/home/user/w/shell/tools/rayscan.py').read().split("mode = sys.argv[2]")[0])
def f(h, o=0.0): return ('%.2f' % (h[0][0] + o)) if h else '-'
# front wall of the bay along -z from z -6
for y in [4.1, 4.5, 5.0, 5.5, 6.0, 6.4]:
    print('FRONT y %.1f: x0 %s x1.5 %s x2.3 %s' % (y, f(hits((0, y, -6), (0, 0, -1)), -6), f(hits((1.5, y, -6), (0, 0, -1)), -6), f(hits((2.3, y, -6), (0, 0, -1)), -6)))
# ceiling and side over z
for z in np.arange(-10.2, -2.4, 0.4):
    c = [f(hits((x, 5.0, z), (0, 1, 0)), 5.0) for x in (0, 1.2, 2.2, 2.9)]
    fl = [f(hits((x, 5.0, z), (0, -1, 0)), 0) for x in (0, 1.2, 2.2, 2.9)]
    fl = ['%.2f' % (5.0 - float(v)) if v != '-' else '-' for v in fl]
    sp = [f(hits((0, y, z), (1, 0, 0))) for y in (4.1, 4.4, 4.7, 5.0, 5.5, 6.0, 6.4)]
    sm = [f(hits((0, y, z), (-1, 0, 0))) for y in (4.1, 4.4, 4.7, 5.0, 5.5, 6.0, 6.4)]
    print('z %.1f ceil %s floor %s | +x %s | -x %s' % (z, c, fl, sp, sm))
# underside over the ramp
for z in np.arange(-3.0, 9.6, 0.5):
    row = []
    for x in (-1.5, -0.8, 0, 0.8, 1.5):
        dn = hits((x, 6.0 if z < 1.3 else 4.0, z), (0, -1, 0))
        ramp = (6.0 if z < 1.3 else 4.0) - dn[0][0] if dn else None
        o = (ramp + 0.05) if ramp is not None else 0.0
        up = hits((x, o, z), (0, 1, 0))
        row.append('x%+.1f ramp %s top %s' % (x, ('%.2f' % ramp) if ramp is not None else '-', ('%.2f' % (o + up[0][0])) if up else '-'))
    print('UNDER z %.1f: %s' % (z, ' | '.join(row)))
