#!/bin/bash
g=$1; shift
cd ~/stub2 && env REACH_ANVIL_SURVONLY=off REACH_ANVIL_LAYOUT_ONLY=kit REACH_EDGECAPS_V68=on REACH_FORTTURRET_V68=on "$@" timeout 900 xvfb-run -a /root/godot/Godot_v4.7.2-stable_linux.x86_64 --rendering-driver opengl3 --path . --script res://tests/v68/fortturret/fort_stand.gd -- --gate=$g 2>&1 | grep -E "^FT-|SCRIPT ERROR|Parse|at: .*gd" | head -10
