#!/bin/bash
# fake run.sh: prints AIBUDGET lines; frame_mean depends on whether brain.gd is the unsplit file (marker comment)
ns=$(echo "$@" | sed -n 's/.*--ns=\([0-9 ]*\).*/\1/p')
if grep -q "unsplit.py: from" fps/merge02/brain.gd; then fm=${FAKE_UN:-20.10}; else fm=${FAKE_SP:-20.00}; fi
for n in $ns; do echo "AIBUDGET: PASS arm=on n=$n frames=600 frame_mean=$fm p95=25.0 ai_ms=3.1 shots=40 kills=5"; done
