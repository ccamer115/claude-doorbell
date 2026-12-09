#!/bin/bash
# ADD7 cloud checks (logs in runs/)
cd /home/user/w/add7
D() { S=$1; tag=$2; sw=$3; shift 3; (cd $S && env REACH_CRAFTW1_V66=on REACH_CRAFTW1_ROSTER_V66=on REACH_CRAFTW1_WALK_V66=on REACH_FFX02_TREBUCHET_E2_V66=on REACH_DESERTRIM_V67=on PT_REAL=1 REACH_UNSTICK_V61=on REACH_UNSTICKDEPTH_V68=on REACH_EDGECAPS_V68=$sw timeout 1500 godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_e2_68.gd -- "$@" > ../runs/$tag.log 2>&1); }
Bare() { tag=$1; sw=$2; shift 2; (cd stub6 && env PT_REAL=1 REACH_EDGECAPS_V68=$sw timeout 1500 godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_e2_68.gd -- "$@" > ../runs/$tag.log 2>&1); }
Bare bare_on on mode=bare holdlog=on &
D stub6h lab_nokill on mode=desert &
LAB_KILL_AT=990 D stub6h lab_kill990 on mode=desert &
LAB_KILL_AT=990 D stub6h lab_kill990_redcount on mode=desert --redcount &
wait
D stub6h lab_killat on mode=desert killat=309,324,339 &
D stub6h lab_killat_redcount on mode=desert killat=309,324,339 --redcount &
D stub6h lab_redhold on mode=desert --redhold &
Bare bare_red_off off mode=bare holdlog=on &
wait
echo done
