#!/usr/bin/env bash
# B7: tests/v70wreckdig/test_wreckdig.gd once per crash.json craft row (one process each: a long run of many wrecks in one process trips the
# crash manager's own state; each row alone is what the game sees), switch on (data) and the red (REACH_WRECKDIG_V70=off).
cd /home/user/g16/src; G=/home/user/g16/godot/Godot_v4.7.2-stable_linux.x86_64; O=/tmp/b7
run() { id=$1; arm=$2; if [ $arm = on ]; then e=""; w=on; else e="REACH_WRECKDIG_V70=off"; w=off; fi
  env $e timeout 600 $G --headless --fixed-fps 60 --path . --script res://tests/v70wreckdig/test_wreckdig.gd -- --want=$w --ids=$id > $O/${id}_$arm.log 2>&1; }
export -f run 2>/dev/null
for id in pelican phantom spirit lich longsword gigas vulture sabre seraph banshee falcon hawk; do for arm in on red; do echo "$id $arm"; done; done | xargs -P 3 -n 2 bash -c 'source /tmp/b7/fn.sh; run "$0" "$1"'
