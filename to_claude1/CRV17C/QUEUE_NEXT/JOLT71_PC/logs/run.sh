#!/usr/bin/env bash
cd /home/user/w/p40; : > /tmp/s1/out.txt
for pass in A B; do for arm in godot jolt_on jolt_off; do
  case $arm in godot) rm -f override.cfg; S=on;; jolt_on) printf '[physics]\n3d/physics_engine="Jolt Physics"\n' > override.cfg; S=on;; jolt_off) printf '[physics]\n3d/physics_engine="Jolt Physics"\n' > override.cfg; S=off;; esac
  REACH_JOLTBODY_V70=$S timeout 900 godot --headless --fixed-fps 60 --audio-driver Dummy --path . --script res://tests/v66desert/des_skirmish.gd -- --n=100 --secs=120 --seed=1 --perf --fight > /tmp/s1/${arm}_$pass.txt 2>&1
  echo "$pass $arm: $(grep -E 'DESKIRMISH done|DESKIRMISH perf|DESKIRMISH-FIGHT' /tmp/s1/${arm}_$pass.txt | sed 's/(shared: a readout, not a timing)//' | tr '\n' ' ')" >> /tmp/s1/out.txt
done; done
rm -f override.cfg; echo END >> /tmp/s1/out.txt
