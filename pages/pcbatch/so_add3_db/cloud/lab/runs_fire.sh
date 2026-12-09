#!/bin/bash
# FIREDESERT68 cloud rows (lab desert, the E2 Vulture the game builds; indicative), sequential
cd /home/user/w/shell/lab/tree
B="REACH_DESERTRIM_V67=on REACH_CRAFTW1_V66=on REACH_CRAFTW1_ROSTER_V66=on REACH_CRAFTW1_WALK_V66=on REACH_EDGECAPS_V68=on REACH_NOGRAB=1"
F() { tag=$1; shift; env $B "$@" timeout 400 godot --headless --path . --script res://tests/v68/shottri/fire_desert_68.gd -- craft=vulture > /home/user/w/shell/add3/runs/$tag.log 2>&1; echo "exit $?" >> /home/user/w/shell/add3/runs/$tag.log; }
for r in 2 3; do
F f0${r}a_on REACH_SHELLOPEN_V68=on REACH_SHOTTRI_V68=on
F f0${r}b_add1 REACH_SHELLOPEN_V68=on REACH_SHELLOPEN_CONTROL=add1 REACH_SHOTTRI_V68=off
F f0${r}c_off REACH_SHELLOPEN_V68=off REACH_SHOTTRI_V68=off
done
echo ALLDONE > /home/user/w/shell/add3/runs/fire_done.txt
