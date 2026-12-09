#!/bin/bash
# usage: cs.sh <gate> [extra env...]
g=$1; shift
cd ~/stub2 && env REACH_ANVIL_SURVONLY=off REACH_ANVIL_LAYOUT_ONLY=kit REACH_EDGECAPS_V68=on "$@" timeout 900 xvfb-run -a /root/godot/Godot_v4.7.2-stable_linux.x86_64 --rendering-driver opengl3 --path . --script res://tests/v68/cornersocket/cs_stand.gd -- --gate=$g --audit=/mnt/project-files/CORNER_SOCKET/CORNER_SOCKET_audit.csv 2>&1 | grep -v "push_warning" | grep -E "^CS-|^CSNAV|^  wider|^  wp|^  floors|^  links|^  corner|^  col|^  tr |^  ring|^  dbg|^  ov |^  occupy|^  LOCK|SCRIPT ERROR|^ERROR|Parse|at: .*gd" | head -${CS_HEAD:-30}
