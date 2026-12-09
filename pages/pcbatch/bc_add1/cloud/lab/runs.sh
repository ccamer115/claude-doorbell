#!/bin/bash
# BLASTCOVER_V68 ADD1 cloud rows (lab tree = SHELLOPEN lab tree: blast/full + SHELLOPEN_V68 + ADD1 files, aboard.gd hooked, the 4 blastcover hooks applied)
cd /home/user/w/blast/add1/tree; L=../logs; E="REACH_EDGECAPS_V68=on"
python3 -I ../tools/patch_probe_c.py ../tools/probe_b_lf.gd tests/v68/blastcover/probe_blastcover_68.gd
run() { name=$1; shift; timeout 300 env $E "$@" godot --headless --path . --script res://tests/v68/blastcover/probe_blastcover_68.gd $ARGS > $L/$name.log 2>&1; echo "$name exit $?"; }
ARGS="" run c71_on REACH_SHELLOPEN_V68=on REACH_BLASTCOVER_V68=on
ARGS="" run c72_red_walkfloor REACH_SHELLOPEN_V68=on REACH_BLASTCOVER_V68=on REACH_BLASTCOVER_CONTROL=walkfloor
ARGS="" run c73_red_off REACH_SHELLOPEN_V68=on REACH_BLASTCOVER_V68=off
ARGS="" run c74_red_shellhull_coarse REACH_SHELLOPEN_V68=off REACH_BLASTCOVER_V68=on REACH_BLASTCOVER_CONTROL=shellhull
ARGS="" run c75_shellopen_off REACH_SHELLOPEN_V68=off REACH_BLASTCOVER_V68=on
ARGS="-- yaw=45" run c76_on_yaw45 REACH_SHELLOPEN_V68=on REACH_BLASTCOVER_V68=on
# c77: every ray of the two replayed 34e bombs (lab debug script dbg_rays.gd, craft-frame points from the PC 34d craft place (120, 45.71, -55) yaw 270)
