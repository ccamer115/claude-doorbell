#!/bin/bash
# EDGECAPS_V68 95e wider checks on one lab dump. Usage: e95wide.sh <dump.json> <tag>
E=/home/user/w/edge; d=$1; t=$2
xf=$(python3 -c "print(','.join('%.3f'%(-0.80+0.005*i) for i in range(51)))")
xd=$(python3 -c "print(','.join('%.3f'%(-1.5+0.01*i) for i in range(151)))")
xl=$(python3 -c "print(','.join('%.2f'%(-8.55+0.05*i) for i in range(23)))")
ex=$(python3 -c "print(';'.join('%.2f,%.2f'%(-1.6+0.05*i, z) for z in (-6.0,-7.2) for i in range(25)))")
export PT_REAL=1 REACH_UNSTICKDEPTH_V68=on
$E/tools/grun.sh e95/${t}_w_funnel rim95walk.gd dump=$d mode=fine xs=$xf deg=2,-2,3,-3 z0=-19 ticks=420 &
$E/tools/grun.sh e95/${t}_w_direct rim95walk.gd dump=$d mode=fine xs=$xd deg=2,-2,5,-5 z0=-9.0 ticks=200 &
$E/tools/grun.sh e95/${t}_w_across rim95walk.gd dump=$d mode=fine xs=-1.40 deg=90 z0=$xl ticks=40 &
$E/tools/grun.sh e95/${t}_w_across2 rim95walk.gd dump=$d mode=fine xs=0.00 deg=-90 z0=$xl ticks=40 &
$E/tools/grun.sh e95/${t}_w_exit rim95walk.gd dump=$d mode=exit "ex=$ex" &
$E/tools/grun.sh e95/${t}_w_stand rim95walk.gd dump=$d mode=stand &
wait
for k in funnel direct across across2; do echo "== $t $k: $(grep 'FINE:' $E/e95/${t}_w_$k.log)"; grep STOP $E/e95/${t}_w_$k.log | sed -E 's/FINE x ([-+0-9.]+) deg ([-+0-9.]+) from \(([^)]*)\).*STOP at \(([^)]*)\) touch ([^ ]*) at \(([^)]*)\).*probed ([0-9]) of 8.*/  x \1 deg \2 from (\3) stop (\4) touch \5 at (\6) dead \7/' | awk '{print}' | head -8; grep "^UNSTICK" -A2 $E/e95/${t}_w_$k.log | head -3; done
echo "== $t exit: $(grep 'RIM95 exit:' $E/e95/${t}_w_exit.log)"; grep "TRAPPED" $E/e95/${t}_w_exit.log | cut -c1-260 | head -8; grep "^UNSTICK" -A2 $E/e95/${t}_w_exit.log | head -3
echo "== $t stand: $(grep 'RIM95 stand:' $E/e95/${t}_w_stand.log)"; grep "LIP95 stand" $E/e95/${t}_w_stand.log; grep "^UNSTICK" -A2 $E/e95/${t}_w_stand.log | head -3
