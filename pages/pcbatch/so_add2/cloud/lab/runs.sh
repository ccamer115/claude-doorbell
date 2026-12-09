#!/bin/bash
# SHELLOPEN ADD2 cloud rows (lab tree = V68 lab + ADD2 files, hook v2 applied); logs in add2/runs/
cd /home/user/w/shell/lab/tree
E="REACH_CRAFTW1_V66=on REACH_CRAFTW1_ROSTER_V66=on REACH_CRAFTW1_WALK_V66=on REACH_EDGECAPS_V68=on"
R() { tag=$1; shift; env $E "$@" timeout 900 godot --headless --fixed-fps 60 --path . --script res://tests/v68/shellopen/probe_shellopen_68.gd -- $ARGS > /home/user/w/shell/add2/runs/$tag.log 2>&1; }
ARGS="" R so71_on REACH_SHELLOPEN_V68=on &
ARGS="" R so72_red_off REACH_SHELLOPEN_V68=off &
ARGS="yaw=45 at_x=12 at_z=-7" R so73_yaw45 REACH_SHELLOPEN_V68=on &
ARGS="" R so74_red_nopods REACH_SHELLOPEN_V68=on REACH_SHELLOPEN_CONTROL=nopods &
wait
ARGS="" R so75_red_add1pods REACH_SHELLOPEN_V68=on REACH_SHELLOPEN_CONTROL=add1pods &
ARGS="" R so76_red_noup REACH_SHELLOPEN_V68=on REACH_SHELLOPEN_CONTROL=noup &
ARGS="" R so77_red_oldhinge REACH_SHELLOPEN_V68=on REACH_SHELLOPEN_CONTROL=oldhinge &
ARGS="" R so78_red_oldp7 REACH_SHELLOPEN_V68=on REACH_SHELLOPEN_CONTROL=oldp7 &
wait
ARGS="" R so79_red_nosetup REACH_SHELLOPEN_V68=on REACH_SHELLOPEN_CONTROL=nosetup &
ARGS="" R so65b_red_noplate REACH_SHELLOPEN_V68=on REACH_SHELLOPEN_CONTROL=noplate &
wait
