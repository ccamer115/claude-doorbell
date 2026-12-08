#!/bin/bash
# e2c v8 reds: v8 minus the nook fill at 48 headings (decides whether v8 keeps it), v8 minus the seat cylinders at 12 headings; 3 at a time
E=/home/user/w/edge
cd $E/stube2_e2c8_nonook
seq 0 7.5 352.5 | xargs -P 3 -I{} sh -c "timeout 900 env PT_REAL=1 REACH_EDGECAPS_V68=on godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_e2_68.gd -- mode=bare yaw={} > $E/e2b/yaw/e2c8_nonook_on_{}.log 2>&1"
cd $E/stube2_e2c8_noseats
seq 0 30 330 | xargs -P 3 -I{} sh -c "timeout 900 env PT_REAL=1 REACH_EDGECAPS_V68=on godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_e2_68.gd -- mode=bare yaw={} > $E/e2b/yaw/e2c8_noseats_on_{}.log 2>&1"
echo V8REDSDONE
