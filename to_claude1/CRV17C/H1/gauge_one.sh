#!/bin/bash
# one gauge, default args, v3 tree, PLAY env; prints item<TAB>script<TAB>verdict line
item="$1"; t="$2"; W=/home/user/g16/h1/wt; G=/home/user/g16/godot/Godot_v4.7.2-stable_linux.x86_64
log=/home/user/g16/h1/gauges/$(echo "$t" | tr / _).log
cd $W; set -a; eval "$(grep -i '^set REACH_' /home/user/g16/pack/base_env_PLAY_sunday_lan.bat | sed 's/^set //I; s/\r$//')"; set +a
s=$(date +%s); timeout 420 $G --audio-driver Dummy --headless --fixed-fps 60 --path . --script "res://$t" > "$log" 2>&1; rc=$?
v=$(grep -E "\b(PASS|FAIL|SKIP)\b" "$log" | grep -vE "^\s*\[(PASS|FAIL)\]" | tail -1 | cut -c1-200)
[ -z "$v" ] && v=$(grep -E "\b(PASS|FAIL|SKIP)\b" "$log" | tail -1 | cut -c1-200)
printf "%s\t%s\trc=%s\t%ss\t%s\n" "$item" "$t" "$rc" "$(( $(date +%s)-s ))" "${v:-NO VERDICT}"
