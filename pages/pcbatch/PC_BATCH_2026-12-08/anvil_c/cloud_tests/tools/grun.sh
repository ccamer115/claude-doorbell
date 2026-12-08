#!/bin/bash
# EDGECAPS_V68: run one Godot test script headless from gb_game; log to $E/<tag>.log with wall time. Usage: grun.sh <tag> <script.gd> [args...]
E=/home/user/w/edge; tag=$1; shift; s=$1; shift
cd /home/user/w/gb_game
t0=$(date +%s)
godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/$s -- "$@" > $E/$tag.log 2>&1
echo "WALL $(( $(date +%s) - t0 )) s" >> $E/$tag.log
