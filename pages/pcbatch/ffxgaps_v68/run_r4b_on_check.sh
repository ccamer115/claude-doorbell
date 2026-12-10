#!/usr/bin/env bash
# R4B_ON_CHECK runner (Claude2 L0, 10 Dec 2026; Claude1 01:29Z). Fiction: a video game. Bash (Git Bash on the PC, bash in the cloud).
#   GODOT=<godot console exe> bash run_r4b_on_check.sh <tree> <outdir> [rows]      rows (default all): hull unit r4bon gaps fx crash wreck seated gapslook
# FFXGAPS_V68 (Claude1 10 Dec): rows gaps (headless) and gapslook (windowed: DARK-PIXELS + LOOK pictures in <outdir>/gaps_png) need the FFXGAPS patch in the tree.
# Set GAPS_CRAFT=pelican (default) or all. Every row below also runs with the three FFXGAPS switches ON ($NEW); the data stays OFF.
# Every row runs with the Drawbridge R4b + its skinned merge ON through the environment only (data stays OFF), one Godot at a time,
# and its red next to it. SUMMARY.txt gets one line per run: the verdict line, rc, and want PASS / want FAIL.
# Windowed rows (fx, wreck, seated) need a renderer (the PC, or the cloud under xvfb-run). wreck and seated load the desert row (RAM >= 7.2 GB free).
set -u
T="$1"; O="$2"; ROWS="${3:-hull unit r4bon gaps fx crash wreck seated gapslook}"
mkdir -p "$O"; S="$O/SUMMARY.txt"; : > "$S"
NEW="REACH_FFX02_CHILDFOLLOW_V68=on REACH_FFX02_SHEARPOSE_V68=on REACH_FFX02_CRUMPLEDARK_V68=on"
ON="REACH_FFX02_DRAWBRIDGE_R4B_V66=on REACH_FFX02_DRAWBRIDGE_MERGE_V66=on REACH_FFX02_HULLPARTS_V66=on $NEW"
GP=res://tests/v68/r4bcheck/probe_r4b_gaps.gd; GC="--craft=${GAPS_CRAFT:-pelican}"
OFF="REACH_FFX02_DRAWBRIDGE_R4B_V66=off REACH_FFX02_DRAWBRIDGE_MERGE_V66=off REACH_FFX02_HULLPARTS_V66=off"
run() {   # name want env secs godot-args...
  local nm="$1" want="$2" envs="$3" secs="$4"; shift 4
  ( cd "$T" && env $envs REACH_NOGRAB=1 timeout "$secs" "$GODOT" --path . "$@" ) > "$O/$nm.log" 2>&1; local rc=$?
  local v; v=$(grep -E "^(FFX02 HULL|FFX02 UNIT|R4BON|FFXGAPS|FFX02 DRAWS|FFX-DRAWS|FFX-BEHIND|WRECK|FFX02 WRECK|CRASH-[A-Z]+|DRAWC)[^a-z]*:? ?(PASS|FAIL)" "$O/$nm.log" | tail -1)
  [ -z "$v" ] && v=$(grep -E "PASS|FAIL" "$O/$nm.log" | tail -1)
  echo "$nm rc=$rc want=$want :: ${v:0:220}" | tee -a "$S"
}
for r in $ROWS; do case $r in
 hull)  run hull PASS "$ON" 300 --headless --script res://tests/v66ffx02/unit_ffx02_hull.gd
        run hull_RED_off FAIL "$ON" 300 --headless --script res://tests/v66ffx02/unit_ffx02_hull.gd -- --red=off;;
 unit)  run unit PASS "$ON" 300 --headless --script res://tests/v66ffx02/probe_ffx02_unit.gd
        run unit_RED_mode FAIL "$ON" 300 --headless --script res://tests/v66ffx02/probe_ffx02_unit.gd -- --red=mode;;
 r4bon) run r4bon PASS "$ON" 300 --headless --script res://tests/v68/r4bcheck/probe_r4b_on.gd
        run r4bon_RED_shift FAIL "$ON" 300 --headless --script res://tests/v68/r4bcheck/probe_r4b_on.gd -- --red=shift
        run r4bon_RED_switchesoff FAIL "$OFF" 300 --headless --script res://tests/v68/r4bcheck/probe_r4b_on.gd;;
 gaps)  run gaps PASS "$ON" 600 --headless --script $GP -- $GC
        run gaps_RED_nocascade FAIL "$ON" 600 --headless --script $GP -- $GC --red=nocascade
        run gaps_RED_noshear FAIL "$ON" 600 --headless --script $GP -- $GC --red=noshear
        run gaps_RED_nodark FAIL "$ON" 600 --headless --script $GP -- $GC --red=nodark
        run gaps_RED_childfollow_off FAIL "$ON REACH_FFX02_CHILDFOLLOW_V68=off" 600 --headless --script $GP -- $GC
        run gaps_RED_shearpose_off FAIL "$ON REACH_FFX02_SHEARPOSE_V68=off" 600 --headless --script $GP -- $GC
        run gaps_RED_crumpledark_off FAIL "$ON REACH_FFX02_CRUMPLEDARK_V68=off" 600 --headless --script $GP -- $GC;;
 gapslook) run gapslook PASS "$ON" 900 --resolution 960x540 --script $GP -- $GC "--save=$O/gaps_png"
        run gapslook_RED_nodark FAIL "$ON" 900 --resolution 960x540 --script $GP -- $GC --red=nodark
        grep -h "FFXGAPS LOOK" "$O/gapslook.log" | tee -a "$S";;
 fx)    run fx PASS "$ON REACH_FFX02_DRAWBRIDGE_FX_V66=on" 600 --resolution 960x540 --script res://tests/v66ffx02/probe_ffx02_draws.gd -- "--save=$O/fx_png"
        run fx_RED_behind FAIL "$ON REACH_FFX02_DRAWBRIDGE_FX_V66=on" 600 --resolution 960x540 --script res://tests/v66ffx02/probe_ffx02_draws.gd -- --red=behind;;
 crash) run crash_wreck PASS "$ON" 600 --headless --fixed-fps 60 --script res://tests/v66/crash/test_crash.gd -- --arm=wreck
        run crash_flare PASS "$ON" 600 --headless --fixed-fps 60 --script res://tests/v66/crash/test_crash.gd -- --arm=flare;;
 wreck) run wreck PASS "$ON" 900 --script res://tests/v66ffx02/probe_ffx02_wreck.gd
        run wreck_RED_tpose FAIL "$ON" 900 --script res://tests/v66ffx02/probe_ffx02_wreck.gd -- --red=tpose
        run wreck_RED_shearpose_off FAIL "$ON REACH_FFX02_SHEARPOSE_V68=off" 900 --script res://tests/v66ffx02/probe_ffx02_wreck.gd;;   # FIX1: WRECK-POSE (T1) sees the lost squash
 seated) run seated_on INFO "$ON" 900 --script res://tests/v68draw/probe_drawcraft.gd
        run seated_off INFO "$OFF" 900 --script res://tests/v68draw/probe_drawcraft.gd
        grep -h "DRAWC-CRAFT pelican" "$O/seated_on.log" "$O/seated_off.log" | tee -a "$S";;
esac; done
echo "R4B_ON_CHECK done $(date -u +%H:%MZ)" | tee -a "$S"
