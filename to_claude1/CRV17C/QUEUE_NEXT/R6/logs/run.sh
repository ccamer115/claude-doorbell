#!/usr/bin/env bash
# R6 cloud proxy: AIBUDGET Kerel fight, 21 Marine squads (7 players x 12), n=140 vs 200, ABAB, each run pinned to core 1, headless sim only.
cd ~/w/v7c
export REACH_SETTINGS_DIR=$PWD/logs/_settings REACH_SAVES_ROOT_V53=$PWD/logs/_saves REACH_BOARD_SHIP=kerel REACH_KEREL_R2_V62=on REACH_KEREL_FLOOR_V62=on REACH_KEREL_GARRISON_V62=on AIBUDGET_UNSC_SQUADS=21 GODOT_LOCK_MODE=exclusive
G=~/w/Godot_v4.7.2-stable_linux.x86_64
for r in 1 2 3; do for n in 140 200; do
  tag=r6_${1:-on}_r${r}_n${n}
  shift_env=""
  timeout 1500 taskset -c 1 $G --headless --fixed-fps 60 --path . --script res://tests/v63/aibudget/aibudget.gd -- --arm=on --n=$n --skip=8 --win=30 --tag=$tag --shakeout > logs/r6/$tag.txt 2>&1
  echo "$tag $(grep -h '^AIBUDGET: ' logs/r6/$tag.txt | tail -1)"
done; done
