#!/bin/bash
E=/home/user/w/edge
PT_REAL=1 WALK95_NUDGE_LOG=1 $E/tools/grun.sh e2v2_cyl e2walk.gd dump=$E/e2/lab_e2_cyl.json mode=both h=1.9,1.15 &
$E/tools/e2_yaws.sh cyl
wait
