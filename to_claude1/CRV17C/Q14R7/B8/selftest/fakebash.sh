#!/bin/bash
m=20.00; [ "$REACH_SQUADBRAIN_V66" = off ] && m=19.20; [ "$REACH_SQUADDECIDE_V66" = off ] && [ "$REACH_SQUADBRAIN_V66" != off ] && m=19.60
[ -n "$FAKE_SAME" ] && m=20.00
for n in 100 200; do echo "AIBUDGET: FAIL arm=on n=$n (alive 98 mean, 100..90) frame_mean=$m p95=25.10 max=40.0 ms ai_ms=3.$([ "$m" = 20.00 ] && echo 1 || echo 0)0 soldiers_ms=5.0 step_ms=9.0 hold60=false moving=0.40 shots=$([ "$m" = 20.00 ] && echo 900 || echo 880) kills=12 mem_peak=900 MB"; done
