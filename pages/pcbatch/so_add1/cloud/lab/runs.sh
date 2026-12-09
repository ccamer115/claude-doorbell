#!/bin/bash
# SHELLOPEN ADD1 cloud rows (lab tree = the V68 lab with the hook applied); logs in runs/
cd /home/user/w/shell/lab/tree
E="REACH_CRAFTW1_V66=on REACH_CRAFTW1_ROSTER_V66=on REACH_CRAFTW1_WALK_V66=on REACH_EDGECAPS_V68=on"
R() { tag=$1; shift; env $E "$@" timeout 900 godot --headless --fixed-fps 60 --path . --script res://tests/v68/shellopen/probe_shellopen_68.gd -- $ARGS > /home/user/w/shell/add1/runs/$tag.log 2>&1; }
ARGS="" R so61_on REACH_SHELLOPEN_V68=on &
ARGS="" R so62_red_off REACH_SHELLOPEN_V68=off &
ARGS="yaw=45 at_x=12 at_z=-7" R so63_yaw45 REACH_SHELLOPEN_V68=on &
wait
ARGS="" R so64_red_nopods REACH_SHELLOPEN_V68=on REACH_SHELLOPEN_CONTROL=nopods &
ARGS="" R so65_red_noplate REACH_SHELLOPEN_V68=on REACH_SHELLOPEN_CONTROL=noplate &
wait
