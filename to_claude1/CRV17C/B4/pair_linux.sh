#!/usr/bin/env bash
# B4 turret pair: host windowed under Xvfb, joiner headless, real turret_sync.gd (fiction: a video game)
# usage: pair.sh <tree> <outdir> [host extra env e.g. REACH_SURVNET_CONTROL=noturrets]
T=$1; O=$2; shift 2; mkdir -p $O; G=~/bin/godot; PORT=${PORT:-24611}
( set -a; source ~/b4/SURVIVAL_HOST.env; unset REACH_EXPORTED_V58; export REACH_NET_CODE_V67=; export SYNC_WAIT_S=${SYNC_WAIT_S:-240} REACH_NET_PORT_V67=$PORT; for kv in "$@"; do export "$kv"; done
  cd $T; DISPLAY=:97 timeout 2400 $G --path . --rendering-driver opengl3 --script res://tests/v69lan/turret_sync.gd > $O/host.log 2>&1; echo "host rc $?" >> $O/host.log ) &
sleep ${JOIN_DELAY:-150}
( set -a; source ~/b4/SURVIVAL_JOIN.env; unset REACH_EXPORTED_V58; export REACH_NET_CODE_V67=127.0.0.1:$PORT SYNC_WAIT_S=${SYNC_WAIT_S:-240}
  cd $T; timeout 2300 $G --headless --path . --script res://tests/v69lan/turret_sync.gd > $O/join.log 2>&1; echo "join rc $?" >> $O/join.log ) &
wait
