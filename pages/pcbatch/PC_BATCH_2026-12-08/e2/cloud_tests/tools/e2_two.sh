#!/bin/bash
# EDGECAPS_V68 E2: block lab fan+routes, and the base lab with the set-down log on (where the real unstick sets bodies down)
E=/home/user/w/edge
PT_REAL=1 WALK95_NUDGE_LOG=1 $E/tools/grun.sh e2v2_block e2walk.gd dump=$E/e2/lab_e2_block.json mode=both h=1.9,1.15 &
PT_REAL=1 WALK95_NUDGE_LOG=1 $E/tools/grun.sh e2v2_ground_nudge e2walk.gd dump=$E/e2/lab_e2_ground.json mode=fan h=1.9,1.15 &
PT_REAL=1 WALK95_NUDGE_LOG=1 $E/tools/grun.sh e2v2_posts_who e2walk.gd dump=$E/e2/lab_e2_posts.json mode=fan h=1.15 &
wait
