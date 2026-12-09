#!/bin/bash
# final6.sh: the ADD6 cloud checks on the shipped probe (logs in runs/final/)
cd /home/user/w/add6
B="PT_REAL=1 timeout 1500 godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_e2_68.gd --"
D() { S=$1; tag=$2; sw=$3; shift 3; (cd $S && env REACH_CRAFTW1_V66=on REACH_CRAFTW1_ROSTER_V66=on REACH_CRAFTW1_WALK_V66=on REACH_FFX02_TREBUCHET_E2_V66=on REACH_DESERTRIM_V67=on PT_REAL=1 REACH_UNSTICK_V61=on REACH_UNSTICKDEPTH_V68=on REACH_EDGECAPS_V68=$sw timeout 1500 godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_e2_68.gd -- "$@" > ../runs/final/$tag.log 2>&1); }
Bare() { tag=$1; sw=$2; shift 2; (cd stub6 && env PT_REAL=1 REACH_EDGECAPS_V68=$sw timeout 1500 godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_e2_68.gd -- "$@" > ../runs/final/$tag.log 2>&1); }
Bare bare_on_holdlog on mode=bare holdlog=on &
Bare bare_off_holdlog off mode=bare holdlog=on &
Bare bare_redjamb_holdlog on mode=bare holdlog=on --redjamb &
D stub6 desert_stub_on on mode=desert &
wait
D stub6h desert_lab_nokill on mode=desert &
LAB_KILL_AT=990 LAB_BLAST_AT=985 D stub6h desert_lab_kill990 on mode=desert &
LAB_KILL_AT=1083 D stub6h desert_lab_kill1083 on mode=desert &
D stub6h desert_lab_redhold on mode=desert --redhold &
wait
LAB_KILL_AT=990 D stub6p desert_lab_34p_kill990 on mode=desert &
D stub6p desert_lab_34p_nokill on mode=desert &
D stub6 desert_stub_redhold on mode=desert --redhold &
wait
echo done
