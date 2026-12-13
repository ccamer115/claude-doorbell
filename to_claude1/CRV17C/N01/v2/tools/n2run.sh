#!/usr/bin/env bash
# n2run.sh <arm> <direct 0|1>
arm=$1; dr=$2; P=$(mktemp -d); T=/tmp/n2
cd $T && C2_ARM=$arm C2_FORCE_DIRECT=$dr XDG_DATA_HOME=$P XDG_CONFIG_HOME=$P XDG_CACHE_HOME=$P REACH_SETTINGS_DIR=$P/s REACH_SAVES_ROOT_V53=$P/v REACH_NOGRAB=1 timeout 900 /root/crv/bin/godot --path $T --headless --fixed-fps 60 --audio-driver Dummy --script res://tests/n01v2/trace_n2.gd -- --row=start > /tmp/n2_${arm}_d${dr}.log 2>&1
echo "$arm d$dr rc=$?"
