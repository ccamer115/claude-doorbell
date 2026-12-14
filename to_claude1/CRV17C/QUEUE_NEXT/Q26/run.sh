#!/usr/bin/env bash
# Q26 determinism rows (cloud recipe). From a 3b73c817 tree. Fiction: a video game.
# 0) cloud rig (not in any diff): copy height_2m.r16 + far_16m.r16 into data/v66/desert/, pip install scipy numpy,
#    python3 -I tools/desert/bake_nav.py (99 s), placeholder soldier glbs: godot --headless --path . --script placeholder_soldier_glb.gd -- <4 glb paths>, --import
# 1) two same-seed runs + one other-seed control, in parallel:
for t in a b c; do s=2; [ $t = c ] && s=3
  godot --headless --fixed-fps 60 --path . --script res://tests/v66desert/des_skirmish.gd -- --n=100 --secs=40 --seed=$s --close=80 --track=res://logs/q26_sk_$t.jsonl > logs/q26_sk_$t.txt 2>&1 &
done; wait
md5sum logs/q26_sk_*.jsonl   # a == b (PASS), c differs (the control: the compare can see a difference)
