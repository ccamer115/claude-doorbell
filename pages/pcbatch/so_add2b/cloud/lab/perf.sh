#!/bin/bash
# ADD2b perf rows (cloud, indicative): today / ADD1 / ADD2 / ADD2b, ramp down and up, 3 repeats each, one at a time
cd /home/user/w/shell/lab/tree
E="REACH_CRAFTW1_V66=on REACH_CRAFTW1_ROSTER_V66=on REACH_CRAFTW1_WALK_V66=on REACH_EDGECAPS_V68=on"
O=/home/user/w/shell/add2b/runs/perf.log; : > $O
for rep in 1 2 3; do for ramp in down up; do
 for cfg in "today REACH_SHELLOPEN_V68=off REACH_SHOTTRI_V68=off" "add1 REACH_SHELLOPEN_V68=on REACH_SHELLOPEN_CONTROL=add1 REACH_SHOTTRI_V68=off" "add2 REACH_SHELLOPEN_V68=on REACH_SHOTTRI_V68=off" "add2b REACH_SHELLOPEN_V68=on REACH_SHOTTRI_V68=on"; do
  set -- $cfg; shift
  env $E "$@" timeout 600 godot --headless --fixed-fps 60 --path . --script res://tests/v68/shellopen/perf_shottri_68.gd -- ramp=$ramp 2>&1 | grep -E "PERFSHOT|SCRIPT ERROR" >> $O
 done; done; done
cat $O | cut -c1-330
