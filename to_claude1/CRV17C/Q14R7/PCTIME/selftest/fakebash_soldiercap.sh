#!/bin/bash
n=$(echo "$@" | sed -n 's/.*--ns=\([0-9]*\).*/\1/p')
if [ "$n" = 200 ]; then m=${FAKE_M200:-7.9}; p=${FAKE_P200:-14.2}; a=${FAKE_A200:-188}; else m=6.1; p=11.0; a=133; fi
echo "AIBUDGET: PASS arm=on n=$n (alive $a mean, $n..$((n-20))) frame_mean=$m p95=$p max=20.0 ms ai_ms=2.1 soldiers_ms=1.0 step_ms=1.2 hold60=true moving=0.40 shots=100 kills=10 mem_peak=900 MB | squads=$AIBUDGET_UNSC_SQUADS"
