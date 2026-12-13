#!/usr/bin/env bash
# x2run.sh <tag> <script> [ENV=VAL ...]
tag=$1; s=$2; shift 2; P=$(mktemp -d)
cd /tmp/sbgate && env XDG_DATA_HOME=$P XDG_CONFIG_HOME=$P XDG_CACHE_HOME=$P REACH_SETTINGS_DIR=$P/s REACH_SAVES_ROOT_V53=$P/v REACH_NOGRAB=1 "$@" timeout 900 /root/crv/bin/godot --path /tmp/sbgate --headless --fixed-fps 60 --audio-driver Dummy --script $s -- $WANT </dev/null > /tmp/sbgateout/$tag.log 2>&1
echo "$tag rc=$? errs=$(grep -c 'SCRIPT ERROR' /tmp/sbgateout/$tag.log)"
