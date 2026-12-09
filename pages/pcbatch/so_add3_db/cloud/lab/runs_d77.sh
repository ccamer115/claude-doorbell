#!/bin/bash
# SHELLOPEN ADD3 Drawbridge cloud rows (lab tree + add3 src installed); logs in add3/runs/
cd /home/user/w/shell/lab/tree
R() { tag=$1; shift; env "$@" timeout 900 godot --headless --fixed-fps 60 --path . --script res://tests/v68/shottri/probe_shottri_d77.gd > /home/user/w/shell/add3/runs/$tag.log 2>&1; }
if [ "$1" = "a" ]; then
R d03_on REACH_SHOTTRI_PELICAN_V68=on REACH_D77SHOT_DUMP=/tmp/d03_dump.json &
R d04_red_off REACH_SHOTTRI_PELICAN_V68=off &
R d05_red_noback REACH_SHOTTRI_PELICAN_V68=on REACH_SHOTTRI_CONTROL=noback &
R d06_red_nofollow REACH_SHOTTRI_PELICAN_V68=on REACH_SHOTTRI_CONTROL=nofollow &
wait
fi
if [ "$1" = "b" ]; then
R d07_red_noexclude REACH_SHOTTRI_PELICAN_V68=on REACH_SHOTTRI_CONTROL=noexclude &
R d08_red_zoneshift REACH_SHOTTRI_PELICAN_V68=on REACH_SHOTTRI_CONTROL=zoneshift &
wait
fi
for f in /home/user/w/shell/add3/runs/d0[3-9]*.log; do echo "== $(basename $f): $(grep -c 'SCRIPT ERROR' $f) script errors; $(grep -E '^D77SHOT: ' $f)"; grep -E "^D77SHOT (PASS|FAIL)" $f | cut -c1-200; done
