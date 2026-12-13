#!/usr/bin/env bash
# one matrix run: fmrun.sh <tree> <tag> <actor>
T=$1; tag=$2; a=$3; P=$(mktemp -d)
cd $T && XDG_DATA_HOME=$P XDG_CONFIG_HOME=$P XDG_CACHE_HOME=$P REACH_SETTINGS_DIR=$P/s REACH_SAVES_ROOT_V53=$P/v REACH_NOGRAB=1 timeout 700 /root/crv/bin/godot --path $T --headless --fixed-fps 60 --audio-driver Dummy --script res://tests/v70flightmatrix/fm.gd -- --actor=$a --out=res://tests/golden/_scratch/fm_${tag}_${a}.json > /tmp/fm_${tag}_${a}.log 2>&1
echo "$tag $a rc=$?"
