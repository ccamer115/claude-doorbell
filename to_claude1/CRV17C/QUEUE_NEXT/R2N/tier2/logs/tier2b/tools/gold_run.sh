#!/bin/bash
# usage: gold_run.sh <before|after> tests...
phase=$1; shift
cd /root/w/r2n2
mkdir -p /root/w/r2n2b_gold_$phase
for t in "$@"; do
  rm -f tests/golden/_scratch/${t}_check_*.json
  GOLDEN_DIRECT=1 GODOT=/root/w/Godot_v4.7.2-stable_linux.x86_64 timeout 1500 python3 tests/golden/run_golden.py check --tests $t > /root/w/r2n2b_logs/gold_${phase}_$t.log 2>&1
  echo "$(date -u +%H:%M:%S) $t rc=$?" >> /root/w/r2n2b_logs/gold_${phase}.done
  cp tests/golden/_scratch/${t}_check_*.json /root/w/r2n2b_gold_$phase/$t.json 2>/dev/null
done
echo ALLDONE >> /root/w/r2n2b_logs/gold_${phase}.done
