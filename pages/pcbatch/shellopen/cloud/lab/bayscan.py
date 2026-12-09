import sys, numpy as np
sys.argv = [sys.argv[0], sys.argv[1], 'x']
exec(open('/home/user/w/shell/tools/rayscan.py').read().split("mode = sys.argv[2]")[0])
for z in [-10.3, -9.0, -7.0, -5.0, -3.5, -2.9]:
    row = []
    for y in [4.05, 4.5, 5.0, 5.5, 6.0, 6.3, 6.45]:
        hp = hits((0, y, z), (1, 0, 0)); hm = hits((0, y, z), (-1, 0, 0))
        row.append('y%.2f:+%s/-%s' % (y, ('%.2f' % hp[0][0]) if hp else '-', ('%.2f' % hm[0][0]) if hm else '-'))
    up = hits((0, 4.5, z), (0, 1, 0)); dn = hits((0, 4.5, z), (0, -1, 0))
    print('BAY z %.1f: %s | ceil %s floor %s' % (z, ' '.join(row), ('%.2f' % (4.5 + up[0][0])) if up else '-', ('%.2f' % (4.5 - dn[0][0])) if dn else '-'))
