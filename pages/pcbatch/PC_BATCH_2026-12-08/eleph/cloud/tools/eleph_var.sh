#!/bin/bash
# EDGECAPS_V68 Elephant: one lab variant through sweep (original edges, prefree=2) -> lockwalk -> walk-ins. args: variant ground_y
E=/home/user/w/edge; V=$E/eleph/v; n=$1_g$2
python3 -I $E/tools/eleph_caps.py $E/eleph/lab_model.json $1 $2 $V/lab_$n.json > $V/caps_$n.log
$E/tools/grun.sh eleph/v/sw_$n edge_sweep.gd dump=$V/lab_$n.json edges=$E/eleph/edges_model.json out=$V/sw_$n.json prefree=2 lips=0
$E/tools/grun.sh eleph/v/lw_$n lockwalk.gd dump=$V/lab_$n.json sweep=$V/sw_$n.json out=$V/lw_$n.json
$E/tools/grun.sh eleph/v/app_$n whyblock.gd dump=$V/lab_$n.json locks=$V/lw_$n.json
