#!/bin/bash
# EDGECAPS_V68 e2b: the E2 probe (bare) at a list of craft yaws in a stub; args: stubdir tag switch yaws...; 4 at a time
E=/home/user/w/edge; S=$1; tag=$2; sw=$3; shift 3
cd $S
for y in "$@"; do echo $y; done | xargs -P 4 -I{} sh -c "timeout 900 env PT_REAL=1 REACH_EDGECAPS_V68=$sw godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_e2_68.gd -- mode=bare yaw={} > $E/e2b/yaw/${tag}_${sw}_{}.log 2>&1"
