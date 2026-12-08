#!/bin/bash
# Elephant v3: each fix's own red (switch on, that fix's entries taken out of vehicles_v68.json), full probe in a copy of the ship stub
E=/home/user/w/edge/eleph/reds
for n in noblock nobridge noramp noside; do echo $n; done | xargs -P 2 -L 1 sh -c 'cd '$E'/st_$0 && timeout 1500 env PT_REAL=1 REACH_UNSTICK_V61=on REACH_UNSTICKDEPTH_V68=on REACH_TOEWEDGE_V66=on REACH_EDGECAPS_V68=on godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_eleph_68.gd > '$E'/red_$0.log 2>&1'
echo REDSDONE
