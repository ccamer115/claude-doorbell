#!/bin/bash
# SIDE addendum cloud rows: on, off, red redwedge, red redside (full Elephant probe), 4 at a time
R=/home/user/w/edge/eleph/side
printf "on on 0 0\noff off 0 0\nnowedge on 1 0\nnoside on 0 1\n" | xargs -P 4 -L 1 sh -c 'cd '$R'/st_s && timeout 2400 env PT_REAL=1 REACH_UNSTICK_V61=on REACH_UNSTICKDEPTH_V68=on REACH_TOEWEDGE_V66=on REACH_EDGECAPS_V68=$1 godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_eleph_68.gd -- redwedge=$2 redside=$3 > '$R'/logs/$0.log 2>&1'
echo RUNSDONE
