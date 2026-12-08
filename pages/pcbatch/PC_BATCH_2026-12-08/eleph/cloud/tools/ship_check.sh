#!/bin/bash
# Elephant: the shipped tree files (CRLF) in a fresh stub (stube_el_ship): bare on / off at the 3 grounds
E=/home/user/w/edge; S=$E/stube_el_ship; cd $S; mkdir -p $E/eleph/shiplogs
for sw in on off; do echo $sw; done | xargs -P 2 -L 1 sh -c 'timeout 1500 env PT_REAL=1 REACH_UNSTICK_V61=on REACH_UNSTICKDEPTH_V68=on REACH_TOEWEDGE_V66=on REACH_EDGECAPS_V68=$0 godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_eleph_68.gd > '$E'/eleph/shiplogs/ship_$0.log 2>&1'
echo SHIPDONE
