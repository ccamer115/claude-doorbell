#!/usr/bin/env bash
# vp.sh <tree> <label> <port> [KEY=VAL ...]: veh_pair host + joiner on 127.0.0.1 (cloud). Logs /root/w/vp/<label>_host.txt _join.txt
T=$1; label=$2; port=$3; shift 3
cd /root/w/$T; mkdir -p /root/w/vp
for kv in "$@"; do export "$kv"; done
export REACH_NOGRAB=1 REACH_NET_PORT_V67=$port
sd=$(mktemp -d)
( export REACH_SETTINGS_DIR=$sd/h REACH_SAVES_ROOT_V53=$sd/hs REACH_NET_V67=host REACH_NET_CODE_V67= REACH_NET_NAME_V67=Host
  exec timeout 1300 ~/bin/godot --headless --path . --script res://tests/v67vehnet/veh_pair.gd ) > /root/w/vp/${label}_host.txt 2>&1 &
hp=$!
sleep 20
( export REACH_SETTINGS_DIR=$sd/j REACH_SAVES_ROOT_V53=$sd/js REACH_NET_V67=join REACH_NET_CODE_V67=127.0.0.1:$port REACH_NET_NAME_V67=Friend
  exec timeout 1300 ~/bin/godot --headless --path . --script res://tests/v67vehnet/veh_pair.gd ) > /root/w/vp/${label}_join.txt 2>&1 &
jp=$!
wait $hp $jp
grep -ah "^NET-VEH\|^VEHPAIR" /root/w/vp/${label}_host.txt /root/w/vp/${label}_join.txt
