#!/bin/bash
# SHELLOPEN ADD3 Bombard (Longsword) cloud rows (lab tree + add3 src installed); logs in add3/runs/
cd /home/user/w/shell/lab/tree
R() { tag=$1; shift; env "$@" REACH_NOGRAB=1 timeout 600 godot --headless --fixed-fps 60 --path . --script res://tests/v68/shottri/probe_shottri_w1.gd -- craft=longsword > /home/user/w/shell/add3/runs/$tag.log 2>&1; }
if [ "$1" = "a" ]; then
R b05_red_off REACH_SHOTTRI_LONGSWORD_V68=off &
R b06_red_noback REACH_SHOTTRI_LONGSWORD_V68=on REACH_SHOTTRI_CONTROL=noback &
R b07_red_nofollow REACH_SHOTTRI_LONGSWORD_V68=on REACH_SHOTTRI_CONTROL=nofollow &
wait
fi
if [ "$1" = "b" ]; then
R b08_red_noexclude REACH_SHOTTRI_LONGSWORD_V68=on REACH_SHOTTRI_CONTROL=noexclude &
R b09_red_zoneshift REACH_SHOTTRI_LONGSWORD_V68=on REACH_SHOTTRI_CONTROL=zoneshift &
wait
fi
for f in /home/user/w/shell/add3/runs/b0[4-9]*.log; do echo "== $(basename $f): $(grep -c 'SCRIPT ERROR' $f) script errors; $(grep -E '^W1SHOT: ' $f)"; grep -E "^W1SHOT (PASS|FAIL)" $f | cut -c1-260; done
