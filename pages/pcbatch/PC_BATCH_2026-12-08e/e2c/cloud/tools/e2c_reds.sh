#!/bin/bash
# EDGECAPS_V68 e2c: the E2 probe (bare mode) at headings 0..330 step 30 (or $4 = step) in a stub; args: stubdir tag switch(on|off) [step]; 4 at a time
E=/home/user/w/edge; S=$1; tag=$2; sw=$3; st=${4:-30}
cd $S
for y in $(seq 0 $st 359); do
  echo $y
done | xargs -P 4 -I{} sh -c "timeout 900 env PT_REAL=1 REACH_EDGECAPS_V68=$sw godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_e2_68.gd -- mode=bare yaw={} > $E/e2b/yaw/${tag}_${sw}_{}.log 2>&1"
echo done
