#!/bin/bash
# EDGECAPS_V68 E2: rerun the fan + routes on the base (red), doorfix-only and posts labs with the real unstick (PT_REAL=1)
E=/home/user/w/edge
for t in ground doorfix posts; do
  PT_REAL=1 $E/tools/grun.sh e2v2_$t e2walk.gd dump=$E/e2/lab_e2_$t.json mode=both h=1.9,1.15 &
done
wait
