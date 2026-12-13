#!/bin/bash
# climb.sh <tree> <tag> [args...] ; env via ENV vars already exported
T=$1; TAG=$2; shift 2
( set -a; source ~/kc/play.env; export REACH_NOGRAB=1; for kv in $EXTRA; do export "$kv"; done
  cd $T && timeout 400 ~/bin/godot --headless --fixed-fps 60 --path . -s res://tests/v69stallflight/stallflight.gd -- "$@" > ~/kc/$TAG.log 2>&1 )
grep -h "STALLFLIGHT-\|CLIMB-\|SLOW-" ~/kc/$TAG.log | cut -c1-260
