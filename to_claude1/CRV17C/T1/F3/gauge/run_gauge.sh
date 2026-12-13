#!/bin/bash
# RINGVAR_V70 gauge (CRV17C T1 F3). usage: GODOT=<godot> bash run_gauge.sh <tree with the diff applied> <CRV17C dir>
set -u; T=$1; C=$2; G=${GODOT:-godot}; P=$C/P2; Q=$C/Q1/q1_check.py; rc=0
for e in on off; do
  REACH_RINGVAR_V70=$e RINGVAR_DUMP=/tmp/rv_$e.json "$G" --headless --path "$T" -s tests/v70ringvar/ringvar_dump.gd 2>&1 | grep RINGVAR
  python3 -I "$T/tests/v70ringvar/f3_metrics.py" /tmp/rv_$e.json $P/P2_metrics_part1.json $P/P2_metrics_part2.json /tmp/rvm_$e | head -1
  python3 -I "$Q" /tmp/rvm_$e/part1.json /tmp/rvm_$e/part2.json | grep "F3" | sed "s/^/[$e] /"
done
REACH_RINGVAR_V70=on "$G" --headless --path "$T" -s tests/v70ringvar/ringvar_coll.gd 2>&1 | grep "RVCOLL R\|RVCOLL rays"
REACH_RINGVAR_V70=on REACH_RINGVAR_COLL_RED=1 "$G" --headless --path "$T" -s tests/v70ringvar/ringvar_coll.gd 2>&1 | grep "RVCOLL R" | sed 's/^/[red] /'
