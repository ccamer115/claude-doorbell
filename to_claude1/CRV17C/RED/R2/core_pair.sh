#!/usr/bin/env bash
# core_pair.sh <label> <port> [KEY=VAL ...]: tests/v67net_core/net_core.gd host + joiner on 127.0.0.1, hangar row
set -uo pipefail
cd /root/w/r2
G=/root/w/Godot_v4.7.2-stable_linux.x86_64
label="$1"; port="$2"; shift 2
mkdir -p /root/r2run/logs
for kv in "$@"; do export "$kv"; done
export REACH_NOGRAB=1 REACH_NET_PORT_V67="$port" NET_CORE_ROW=${NET_CORE_ROW:-v66_desert_play_medium} NET_CORE_WATCHDOG_S=600
sd=$(mktemp -d)
( export REACH_SETTINGS_DIR="$sd/h" REACH_SAVES_ROOT_V53="$sd/hs" REACH_NET_V67=host REACH_NET_NAME_V67=Host
  exec timeout 700 "$G" --headless --path . --script res://tests/v67net_core/net_core.gd ) > "/root/r2run/logs/${label}_host.txt" 2>&1 &
hp=$!
for i in $(seq 1 400); do grep -q "NETCORE row" "/root/r2run/logs/${label}_host.txt" 2>/dev/null && break; sleep 1; done
( export REACH_SETTINGS_DIR="$sd/j" REACH_SAVES_ROOT_V53="$sd/js" REACH_NET_V67=join REACH_NET_CODE_V67="127.0.0.1:$port" REACH_NET_NAME_V67=Friend
  exec timeout 700 "$G" --headless --path . --script res://tests/v67net_core/net_core.gd ) > "/root/r2run/logs/${label}_join.txt" 2>&1 &
jp=$!
wait $hp; echo "host exit $?"; wait $jp; echo "join exit $?"
grep -h -E "^NETCORE (RESULT|.*(PASS|FAIL))" "/root/r2run/logs/${label}_host.txt" "/root/r2run/logs/${label}_join.txt" | cut -c1-260
