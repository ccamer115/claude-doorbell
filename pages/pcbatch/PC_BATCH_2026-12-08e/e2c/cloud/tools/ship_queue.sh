#!/bin/bash
# e2c: the shipped tree files (CRLF probe + json) in a fresh stub: bare on/off at 0 and 45, desert path on/off; after the reds
E=/home/user/w/edge; S=$E/stube2_e2c_ship; cd $S
while pgrep -f "v8reds.sh" > /dev/null; do sleep 10; done
CW="REACH_CRAFTW1_V66=on REACH_CRAFTW1_ROSTER_V66=on REACH_CRAFTW1_WALK_V66=on"
for sw in on off; do
  for y in 0 45; do echo "$sw bare $y"; done
  echo "$sw desert 0"
done | xargs -P 4 -L 1 sh -c 'if [ "$1" = bare ]; then timeout 900 env PT_REAL=1 REACH_EDGECAPS_V68=$0 godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_e2_68.gd -- mode=bare yaw=$2 > '$E'/e2b/yaw/e2c_ship_bare_$0_$2.log 2>&1; else timeout 1500 env PT_REAL=1 REACH_EDGECAPS_V68=$0 '"$CW"' godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_e2_68.gd -- mode=desert > '$E'/e2b/yaw/e2c_ship_desert_$0.log 2>&1; fi'
echo SHIPDONE
