#!/bin/bash
# cloud rows for BLASTCOVER_V68 (lab tree = rg_src + J127 master 1b/1c + V67S3 survival + E2 stub files + blastcover)
cd /home/user/w/blast/full
L=/home/user/w/blast/logs/final
T=/home/user/w/blast/src/tools/hook_blastcover_v68.py
test -e /home/user/w/blast/src/tools/hook_blastcover_v68.put_back.json && rm -- /home/user/w/blast/src/tools/hook_blastcover_v68.put_back.json
for f in fps/v67/survival/surv.gd fps/v58/crew_v58.gd fps/v58/foefire_v58.gd fps/v58/vehdmg_v58.gd; do cp $f.orig $f; done
python3 -I $T . --check > $L/hook_0_check_before.txt 2>&1
python3 -I $T . --apply > $L/hook_1_apply.txt 2>&1
python3 -I $T . --apply > $L/hook_2_apply_again.txt 2>&1
python3 -I $T . --check > $L/hook_3_check.txt 2>&1
E="REACH_EDGECAPS_V68=on"
run() { name=$1; shift; timeout 300 env $E "$@" godot --headless --path . --script res://tests/v68/blastcover/probe_blastcover_68.gd $ARGS > $L/$name.log 2>&1; echo "$name exit $?"; }
ARGS="" run bc51_bare_on REACH_BLASTCOVER_V68=on
ARGS="" run bc52_bare_red_off REACH_BLASTCOVER_V68=off
ARGS="" run bc53_bare_red_shellhull REACH_BLASTCOVER_V68=on REACH_BLASTCOVER_CONTROL=shellhull
ARGS="-- yaw=45" run bc54_bare_on_yaw45 REACH_BLASTCOVER_V68=on
ARGS="" run bc5x_bare_default_data_off
python3 -I $T . --remove > $L/hook_4_remove.txt 2>&1
for f in fps/v67/survival/surv.gd fps/v58/crew_v58.gd fps/v58/foefire_v58.gd fps/v58/vehdmg_v58.gd; do cmp -s $f $f.orig && echo "SAME as before --apply: $f" || echo "DIFF: $f"; done > $L/hook_5_putback_bytes.txt
ARGS="" run bc57_putback_hooks_out REACH_BLASTCOVER_V68=on
python3 -I /home/user/w/blast/src/tools/compare_arms.py $L/bc52_bare_red_off.log $L/bc57_putback_hooks_out.log > $L/hook_6_compare_off_vs_hooks_out.txt 2>&1
python3 -I $T . --apply > $L/hook_7_apply_again.txt 2>&1
python3 -I $T . --check > $L/hook_8_check.txt 2>&1
