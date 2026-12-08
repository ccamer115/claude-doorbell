#!/bin/bash
# EDGECAPS_V68 95e: crouched crease sweeps on one lab dump: funnel lines from hull z -19 (x -0.80..-0.55, 5 mm, headings 0/+1/-1)
# and direct lines from z -9.0 across the bay floor (x -1.50..0.00, 1 cm). Usage: e95sweep.sh <dump.json> <tag>
E=/home/user/w/edge; d=$1; t=$2
xf=$(python3 -c "print(','.join('%.3f'%(-0.80+0.005*i) for i in range(51)))")
xd=$(python3 -c "print(','.join('%.3f'%(-1.5+0.01*i) for i in range(151)))")
export PT_REAL=1 REACH_UNSTICKDEPTH_V68=on
$E/tools/grun.sh e95/${t}_funnel rim95walk.gd dump=$d mode=fine xs=$xf deg=0,1,-1 z0=-19 ticks=420 &
$E/tools/grun.sh e95/${t}_direct rim95walk.gd dump=$d mode=fine xs=$xd deg=0 z0=-9.0 ticks=200 &
wait
for k in funnel direct; do echo "== $t $k: $(grep 'FINE:' $E/e95/${t}_$k.log)"; grep STOP $E/e95/${t}_$k.log | sed -E 's/FINE x ([-+0-9.]+) deg ([-+0-9.]+).*STOP at \(([^)]*)\) touch ([^ ]*) at \(([^)]*)\).*probed ([0-9]) of 8.*/  x \1 deg \2 stop (\3) touch \4 at (\5) dead \6/' | head -12; grep "^UNSTICK" $E/e95/${t}_$k.log; done
