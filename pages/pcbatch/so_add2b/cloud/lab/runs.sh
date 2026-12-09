#!/bin/bash
# SHELLOPEN ADD2b cloud rows (lab tree = V68 lab + ADD2 + ADD2b files, hooks applied); logs in add2b/runs/
cd /home/user/w/shell/lab/tree
E="REACH_CRAFTW1_V66=on REACH_CRAFTW1_ROSTER_V66=on REACH_CRAFTW1_WALK_V66=on REACH_EDGECAPS_V68=on REACH_SHELLOPEN_V68=on"
R() { tag=$1; shift; env $E "$@" timeout 900 godot --headless --fixed-fps 60 --path . --script res://tests/v68/shellopen/probe_shellopen_68.gd -- $ARGS > /home/user/w/shell/add2b/runs/$tag.log 2>&1; }
ARGS="" R st01_on REACH_SHOTTRI_V68=on &
ARGS="yaw=45 at_x=12 at_z=-7" R st02_yaw45 REACH_SHOTTRI_V68=on &
ARGS="" R st03_red_off REACH_SHOTTRI_V68=off &
ARGS="" R st04_red_noback REACH_SHOTTRI_V68=on REACH_SHOTTRI_CONTROL=noback &
wait
ARGS="" R st05_red_noexclude REACH_SHOTTRI_V68=on REACH_SHOTTRI_CONTROL=noexclude &
ARGS="" R st06_red_zoneshift REACH_SHOTTRI_V68=on REACH_SHOTTRI_CONTROL=zoneshift &
ARGS="tri=0" R st07_add2_rows REACH_SHOTTRI_V68=off &
wait
for f in /home/user/w/shell/add2b/runs/st0[1-7]*.log; do echo "== $(basename $f): $(grep -c 'SCRIPT ERROR' $f) script errors"; grep -E "^SHELLOPEN68: " $f | cut -c1-260; done
# hook reds (tool copy + its put-back json in add2b/hk)
H="python3 -I /home/user/w/shell/add2b/hk/hook_shottri_v68.py /home/user/w/shell/lab/tree"
O=/home/user/w/shell/add2b/runs
$H --remove --only rifle_hit > $O/st08_hook_rifle_hit_out.tool.log 2>&1
ARGS="" R st08_red_one_hook_out REACH_SHOTTRI_V68=on
$H --apply > $O/st08b_hook_back.tool.log 2>&1
$H --remove > $O/st09_hooks_out.tool.log 2>&1
ARGS="" R st09_red_hooks_out REACH_SHOTTRI_V68=on
$H --apply > $O/st09b_hooks_back.tool.log 2>&1
$H --check > $O/st09c_hooks_check.tool.log 2>&1
for f in $O/st08_red*.log $O/st09_red*.log; do echo "== $(basename $f): $(grep -c 'SCRIPT ERROR' $f) script errors"; grep -E "^SHELLOPEN68: |SHOTPATHS:" $f | cut -c1-200; done
echo "put-back: $(grep -c 'MATCHES master' $O/st09_hooks_out.tool.log) files MATCH master, $(grep -c 'DIFFERS' $O/st09_hooks_out.tool.log) differ; after re-apply: $(tail -1 $O/st09c_hooks_check.tool.log)"
