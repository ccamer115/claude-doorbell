#!/bin/bash
# run6.sh <stub> <tag> <switch> <args...>  -> /home/user/w/add6/runs/<tag>.log  (the ship5 env: desert path on the stub's main.tscn)
S=$1; tag=$2; sw=$3; shift 3
mkdir -p /home/user/w/add6/runs
cd /home/user/w/add6/$S
REACH_CRAFTW1_V66=on REACH_CRAFTW1_ROSTER_V66=on REACH_CRAFTW1_WALK_V66=on REACH_FFX02_TREBUCHET_E2_V66=on REACH_DESERTRIM_V67=on PT_REAL=1 REACH_UNSTICK_V61=on REACH_UNSTICKDEPTH_V68=on REACH_EDGECAPS_V68=$sw timeout 1500 godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_e2_68.gd -- "$@" > /home/user/w/add6/runs/$tag.log 2>&1
echo "exit $?"
