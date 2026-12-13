# FLYIN_HITCH: fly-in first-play-tick hitch (n01/n02, C2 cloud, 13 Dec 2026)

**Verdict: no 5-7 s stall is left on ac57a0e2; one ~1.0 s hitch was left on the first 2 play frames (physics sweeping teleported bodies), fixed to ~0.3 s with a red.**

Fiction: a video game. Cloud headless Godot 4.7.2 Linux, `--fixed-fps 60`, base env = sunday_lan PLAY.bat. Cloud stand-ins: flat desert heights, no native .so, no art.
Headless cannot see render/shader-compile hitches; ms are this cloud CPU, not the PC. Pair counts are engine counts and should match on the PC.

## Timeline (ri_flyin --row=start, logs/timeline_*.txt)
| | frame 60 (1st play) | frame 61 | physics step itself (60+61) | broadphase pairs (frame 60) |
|---|---|---|---|---|
| before (= fix off, control sweep) | 649 ms | 354 ms | ~660 ms | 423,540 |
| after fix | 206 ms | 99 ms | ~7 ms | 142 |
Load frames (1: ~0.8 s, 2: ~0.2 s) are under the menu/black, same in both. Steady flight ~10-14 ms mean; 331 play frames, no other gap over 110 ms.
Left after fix (not physics): ~100 ms of physics scripts on frame 60 and one ~107 ms process frame at 62 (both arms); not chased.

## Cause
GodotPhysics3D reads a teleport of a KINEMATIC body as one tick of motion: next step its shapes are swept along the whole jump and paired
with everything on the way. Two sources on the first unpaused step (server is off during menu/load, demo.gd set_paused):
1. Fly-in: craft (+ its CharacterBody3D craft proxies + seated player) jumps pad -> start ~8 km out, 7 km up: ~296k pairs.
2. Parked survival craft (SurvDragonfly0-9, pooled lich/vulture/hawk/falcon/gigas/banshee/sabre/seraph/longsword...) and their CraftProxyV66
   children: server transform still (0,0,0), node at pool slots 3.7-5.7 km away (logs/parked_bodies_off_by_km_frame59.txt): ~127k pairs.
   This half is not fly-in specific: the switch-off path (V67 cutscene) shows it too (127,019 pairs, 257/117 ms).

## Fix (flyhitch_on_ac57a0e2.diff, `git apply` -p1; also applies clean on the 5 pm stack tip d245499c)
- fps/v69/flyin/flyin.gd: `_warp()` places a kinematic body as STATIC for the move, then back to KINEMATIC (no motion to sweep); used for the
  craft, its proxies and the seated player. `_resync_parked(game)` once at launch (on the black fade): every kinematic body whose server place is
  >20 m from its node is placed the same way. 33 bodies, 19.9 ms cloud, once.
- Red control: REACH_FLYIN_CONTROL=sweep (= the old plain teleports, no resync).
- tests/v70flyhitch/ri_flyhitch.gd: gauge. Runs the ri_flyin row, max broadphase pairs over the first 3 frames after unpause <= 5,000 AND base row passes.
  Use --row=start or high (not land: its setup is a test teleport inside the window).

## Checks (logs/rows_SUMMARY*.txt; rows file extra/rows_hitch.json, runner = G16 pack runrows.py)
- ac57a0e2 + diff: 10/10 as expected. hitch_start PASS 152 pairs, hitch_high PASS 155, RED_hitch_sweep FAIL 423,540 pairs (red seen failing),
  ri_flyin start/high/land/crash/cap/skip/off all PASS (same text as before the fix).
- Stack tip d245499c + diff: hitch_start PASS 152, RED FAIL 423,540, flyin start/land PASS.
- Parse: 0 errors (only the no-.so extension noise).
- Not run: goldens (diff only acts at fly-in launch), PC/laptop rows, the windowed game.

## Extra
extra/flyin_timeline.gd = the timeline harness (scratch, extends ri_flyin; prints TL-GAP/TL-SUMMARY/TL-TOP); extra/rows_tl.json.
