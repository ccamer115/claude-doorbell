#!/bin/bash
# EDGECAPS_V68 E2: the probe (bare mode) at 24 craft headings, switch on and off, with the stub's current vulture_v68.json; logs e2yaw/<tag>_<sw>_<yaw>.log
E=/home/user/w/edge; tag=$1
cd $E/stube2
for sw in on off; do for y in $(seq 0 15 345); do
  timeout 600 env PT_REAL=1 REACH_EDGECAPS_V68=$sw godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_e2_68.gd -- mode=bare yaw=$y > $E/e2yaw/${tag}_${sw}_$y.log 2>&1
done; done
for sw in on off; do
  timeout 600 env PT_REAL=1 REACH_CRAFTW1_V66=on REACH_CRAFTW1_ROSTER_V66=on REACH_CRAFTW1_WALK_V66=on REACH_EDGECAPS_V68=$sw godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_e2_68.gd -- mode=desert > $E/e2yaw/${tag}_${sw}_desertpath.log 2>&1
done
echo done
