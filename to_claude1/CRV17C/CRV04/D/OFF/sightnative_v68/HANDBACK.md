# OFF row sightnative_v68: ON in data (2026-12-14T16:02:01Z, cloud, base PC main fec5a422)
Diff sightnative_ON_on_fec5a422.diff: data/v68/sightnative.json sightnative_v68 true (hearnative_v68 already ON). git apply --check clean.

## What ON does
brain._perceive's up-to-8 sight checks per think go to one C++ call (ReachSight in bin/reach_sight) for plain soldiers; player, net proxies, craft, turrets and riding crew still use GDScript _can_see in the same order. Same rays, same budget, same answers. Flag on + library missing = one loud error, then the GDScript path.

## Checks (cloud, Linux .so from CRV17C/L3/so, tests/merge02/fight_harness.gd R23 hangar, seed 1, 40 s, 22 soldiers, stand-in bodies)
- SHADOW (REACH_SIGHTNATIVE_SHADOW=1: GDScript plays, C++ answers beside it): 33,086 sight answers compared, 0 diffs; 5,185 ray-budget checks, 0 diffs; hearing 0 diffs.
- ON vs OFF: ON = 5,186 native calls, 0 GDScript _can_see calls; OFF = 33,092 GDScript calls. Rays 2,051 both. Harness AI log (1.56 MB) byte-identical; los_rays 11,366 both.
- RED REACH_SIGHTNATIVE_CONTROL=nohead (C++ skips the head ray) under shadow: budget_diff 1, first diff "soldier 18 C++ 58/1 rays GDScript 58/2" -> FAIL as wanted.
- Timing: not measured here (shared cloud CPU, stand-ins). Wall/tick numbers in the summaries are noise.
- Not run: tests/v68sight/sight_same.gd (desert skirmish, needs walk grids not in cloud).

## PLAY_SAFE (sent to the 6f thread)
set "REACH_SIGHTNATIVE_V68=off"

## Deciding PC rows (owed, dated)
- AIBUDGET-DESERT ON vs off, tonight's PC AIBUDGET run (14 Dec evening). Turn back only on a measured cost.
- tools/run_sight_probe.py on the PC (desert, --n=200): SIGHTNATIVE-SAME PASS + DIGEST on == off. Needs a Windows reach_sight DLL with ReachSight (the same DLL sightcast_v70 1.1 needs; laptop rebuild was owed per CRV17B 1). Without it the game prints one error and runs GDScript, so ON is safe.
