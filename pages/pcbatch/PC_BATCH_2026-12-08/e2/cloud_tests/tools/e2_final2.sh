#!/bin/bash
E=/home/user/w/edge
PT_REAL=1 WALK95_NUDGE_LOG=1 $E/tools/grun.sh e2v2_final2 e2walk.gd dump=$E/e2/lab_e2_final2.json mode=both h=1.9,1.15 &
cd $E/stube2
for y in $(seq 0 15 345); do timeout 600 env PT_REAL=1 REACH_EDGECAPS_V68=on godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_e2_68.gd -- mode=bare yaw=$y > $E/e2yaw/final2_on_$y.log 2>&1; done
wait
