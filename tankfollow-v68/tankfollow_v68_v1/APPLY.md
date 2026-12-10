# TANKFOLLOW_V68 v1 (10 Dec 2026): AI tanks follow their road orders without stalling
Thread "Fix AI tanks stalling on ridge roads". Fiction: a video game. Switch `tankfollow_v68`, **OFF** (data/v68/tankfollow.json flag false;
env `REACH_TANKFOLLOW_V68=on|off` wins). Off = V68 behaviour byte-for-byte in effect (every hook hands back what it got).

## Cause (cloud diag, ridgefix v1.3 roads, drive_up_rf with a per-tank log: results/baseline_diag/)
1. **P1 Scorpion stops half way (110 m).** Three P1 road points sit on cells the Wraith-class nav grid keeps closed. `crew_v58._think` plans to the
   nearest open cell, so the path ends there. The tank reached the path end (4.8 m from it) but was 8.1 m from the raw order point;
   `_objective` only pops an order inside `arrive_m + 2` = 8 m of the raw point, and `_think` only replans when the goal moves or the path is
   empty. So it held forever, 0.1 m outside the ring. (Warthogs plan on the Ghost grid, where those points are open.)
2. **P2 Scorpion circles its first waypoint at the foot.** The waypoint (about 10 m away) was inside the tank's turning circle (3-5 m/s at about
   0.43 rad/s, so a radius of about 9.5 m). Full lock plus the 0.25-0.5 throttle floor kept it orbiting at 7-11 m, never inside the 4 m reach,
   for all 900 s.
Not the road: the Wraith grid has both roads open end to end (P1 3 of 182 points closed, P2 0 of 232).

## Fix (fps/v68/tankfollow/tankfollow.gd, three hooks in fps/v58/crew_v58.gd)
- `settle()` (top of `_think`): the path is done, an order is left, and the hull is within arrive_m + 2 + 2 m of where that order lands on its
  grid. The order counts as reached and the next one is planned.
- `pivot()` (in `_steer`): a `pivot_ids` hull (Scorpion, Grizzly, Rhino, Wolverine, Cobra, Elephant, Wraith, Bull, Badger) with a yaw_rate
  mover. When its waypoint is more than 1.0 rad off the nose and inside 2.2 turning radii, it brakes (the hover brake) and turns on the spot.
  It lets go under 0.35 rad, or after 5 s (then a 2 s cooldown). The stuck/reverse timer is paused while it pivots.
- `watch()` (in `_steer`): a waypoint not closed on by 1 m in 10 s is skipped. On the last waypoint the path is dropped, so `_think` replans.
- Numbers are in data/v68/tankfollow.json (UNRATIFIED tuning).

## PC steps
1. Copy `tree/` over the V68 source (new files only: fps/v68/tankfollow/, data/v68/tankfollow.json, tests/v68tankfollow/drive_diag_tf.gd).
2. `python -I tools/patch_tankfollow_v68.py "<source>" --check`, which must print `TANKFOLLOW-CHECK: PASS (4 of 4 hooks, 0 BAD)`. Then `--apply`, which must print
   `TANKFOLLOW-APPLY: PASS`. On the fold2 base, crew_v58.gd goes f76c0fa9… to 5c1d4cd9… (EXPECTED_SHAS.txt). `--revert` puts it back byte-exact.
   No import pass needed (GDScript + json only).
3. Needs ridgefix_v68 (v1.2 is in V68_1; v1.3 add-on is what was gated here) for the drive rows.

## PC rows (headless, base env = the play bat: REACH_DESERTRIM_V67=on; all with REACH_SURVIVAL_V67=off, REACH_RIDGEFIX_V68=on unless said)
| id | command (after `--path <source>`) | env | want |
|---|---|---|---|
| tf1 drive_rf_tf_on | `--fixed-fps 60 --script res://tests/v68ridgefix/drive_up_rf.gd -- --secs=900` | REACH_TANKFOLLOW_V68=on | RIMRP-TOP PASS (0 of 4 below 150 m), RIMRP-REACH PASS, RIMRP-GROUND PASS |
| tf2 drive_rf_tf_off_red | same | REACH_TANKFOLLOW_V68=off | RIMRP-TOP **FAIL** (2 of 4: the two Scorpions) |
| tf3 rf_noroad_red | same | REACH_RIDGEFIX_V68=off, REACH_TANKFOLLOW_V68=on | RIMRP-TOP **FAIL** (4 of 4) |
| tf4 rf_tank_only_on | same + `--rows=scorpion` | REACH_TANKFOLLOW_V68=on | RIMRP-TOP PASS (0 of 2) |
| tf5 desveh_on | `--fixed-fps 60 --script res://tests/v66desert/des_vehicles.gd -- --secs=240` | REACH_TANKFOLLOW_V68=on (no ridgefix needed) | DESVEH-DRIVE PASS (V68 off FAILs it on cloud: 1 short) |
| tf6 rim3_on | `--fixed-fps 60 --script res://tests/v67s4_rim/drive_up.gd -- --secs=900` | REACH_TANKFOLLOW_V68=on | RIMRP-TOP PASS (0 of 6), same as off |
Watchdog limit 1500 s per row (cloud: about 40-240 s each at 4 cores). Logic only, so there is no timing row. The change is a few float compares per crew per tick.
When the play bat turns it on, add `set "REACH_TANKFOLLOW_V68=on"` next to REACH_RIDGEFIX_V68 in PLAY/MENU/PLAY_BASE.bat.

## Cloud results (Linux runner, V68 fold2 tree + ridgefix v1.3, Godot 4.7.2 headless; results/)
- final/: 5 of 5 OK. Both Scorpions reach the road head on the top: P1 6.3 m from it at 191.4 m, P2 4.9 m at 211.3 m. The Warthogs are
  unchanged (13.2 / 13.6 m). Red with the switch off: 2 of 4 low (as before). No-road red: 4 of 4 low.
- robust/: tank-only (it starts 30 m out) PASS. Tank first then Warthog PASS. Move-noise off PASS. Old Rim v4 roads (drive_up.gd, 6 vehicles)
  PASS both on and off. des_vehicles: DRIVE PASS on / FAIL off. DESVEH-REV FAILs in both arms (it already failed on V68, so this fix did not cause it).
  rim_drives.gd (bridges/trail) does not parse on V68 (a stale test, line 369 type inference): not run.
- TFSTATS in the 900 s on-run: 52 orders settled, 15 pivots (2 timed out), 0 waypoints skipped, 23 last-waypoint replans.
- Not checked: the Rhino 0.9 m block (that's the existing climb limit, a separate item), and the LAN joiner (crews are host only).
