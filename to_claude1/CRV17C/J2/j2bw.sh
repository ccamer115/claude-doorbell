#!/bin/bash
T=$1; TAG=$2; shift 2
cd $T && env "$@" timeout 900 ~/bin/godot --headless --fixed-fps 60 --audio-driver Dummy --path . --script res://tests/golden/g_boot_world.gd -- --out=res://tests/golden/_scratch/bw_$TAG.json > ~/j2/bw_$TAG.log 2>&1
cp tests/golden/_scratch/bw_$TAG.json ~/j2/bw_$TAG.json
