#!/usr/bin/env bash
# n2opt.sh <tag> <arm> <json>
tag=$1; arm=$2; ovr=$3; P=$(mktemp -d); T=/tmp/n2
cd $T && C2_OVR="$ovr" C2_ARM=$arm C2_FORCE_DIRECT=1 XDG_DATA_HOME=$P XDG_CONFIG_HOME=$P XDG_CACHE_HOME=$P REACH_SETTINGS_DIR=$P/s REACH_SAVES_ROOT_V53=$P/v REACH_NOGRAB=1 timeout 900 /root/crv/bin/godot --path $T --headless --fixed-fps 60 --audio-driver Dummy --script res://tests/n01v2/trace_n2.gd -- --row=start > /tmp/n2o_${tag}_${arm}.log 2>&1
echo "$tag $arm rc=$?"
