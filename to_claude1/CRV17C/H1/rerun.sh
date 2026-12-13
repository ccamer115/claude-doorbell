#!/bin/bash
# $1 label, $2 tree, $3 env (space-separated K=V or -), $4 script, rest = args
L=$1; W=$2; E=$3; T=$4; shift 4; G=/home/user/g16/godot/Godot_v4.7.2-stable_linux.x86_64
log=/home/user/g16/h1/gauges/rerun_$L.log; cd $W
set -a; eval "$(grep -i '^set REACH_' /home/user/g16/pack/base_env_PLAY_sunday_lan.bat | sed 's/^set //I; s/\r$//')"; [ "$E" != - ] && for kv in $E; do export "$kv"; done; set +a
s=$(date +%s); timeout 500 $G --audio-driver Dummy --headless --fixed-fps 60 --path . --script "res://$T" -- "$@" > $log 2>&1; rc=$?
v=$(grep -E "\b(PASS|FAIL|SKIP)\b" $log | grep -vE "^\s*\[(PASS|FAIL)\]|ROW " | tail -1 | cut -c1-220)
printf "%s\trc=%s\t%ss\t%s\n" "$L" "$rc" "$(( $(date +%s)-s ))" "${v:-NO VERDICT}"
