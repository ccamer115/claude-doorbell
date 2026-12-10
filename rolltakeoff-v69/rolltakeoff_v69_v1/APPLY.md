# rolltakeoff_v69 v1.7: rolling wheeled takeoff for fixed-wing craft (package for Claude 1)

Fiction: Project Reach is a video game. Ruling (Costa, 9 Dec 2026 22:05Z): "For flying vehicles let's make them take off like normal ones, with
their landing wheels rolling until they gain the lift they need." Built 9 Dec 2026 by a cloud thread, on top of `stallflight_v69` v1.3.
**Run in the cloud on the V68 fold2 tree (Linux runner cache, Godot 4.7.2 headless) with the game's own craft controller, a stand-in model and a
flat slab for ground. Not run in the desert map, not run in the game, not flown by a person.**

## What it does (switches `rolltakeoff_v69` and `rollland_v69`, data `data/v69/rolltakeoff.json`, both OFF; env `REACH_ROLLTAKEOFF_V69` / `REACH_ROLLLAND_V69` = on|off wins)
Needs `stallflight_v69` ON (no lift to take off on without it; with it off this does nothing). Craft: the ids in `values.wheeled` (sabre, longsword = Bombard), desert only.
- Parked, Space no longer hops (message: NO HOP). Hold W: the lever comes up and the craft rolls on its wheels. Thrust, drag and lift are the same
  step STALLFLIGHT flies (`FreeFallV68.step_velocity` with StallV69's thrust numbers; nothing copied). The ground carries what the wings do not.
- NO FLIGHT ASSISTS: nothing pulls the nose up, throttles or steers. Hands off at full lever it rolls on for ever (gauge: 60 s, wheels never leave).
  The pilot pulls; the wheels leave when lift beats weight; 0.8 m up the craft is in FLIGHT and STALLFLIGHT has the velocity untouched (0.4 m/s apart).
- Ground rules (all GUESSES in the data file): mouse yaw steers the nose wheel (lock 30 deg/s, tightest circle 14 m, tyre grip 0.8 g caps it at
  speed; no spinning on the spot); A/D does nothing on the wheels; Q is the wheel brake (0.6 g); wheel drag 0.03 g; the tail has no air to lift the
  nose under 60 % of stall speed; the nose cannot rise past 14 deg while the main wheels are down (tail strike); the wheels never roll backwards.
- Pull too early and hold it: the craft sits nose-high in its own drag and never reaches flying speed. The pilot has to push the nose down again.
- Lever down and under 0.4 m/s = PARKED again (exit as before). While rolling `flight_state` stays "parked" (gear down, no exit over 0.6 m/s);
  the roll's state is node meta `rt69`. The HUD line shows speed and "flying speed" = where thrust first covers the drag of carrying the weight.
- Something solid ahead: under 6 m/s it stops; faster it becomes a flight-state collision and the crash rules judge it. Wheels 0.8 m off the ground
  (a crest, the pad's edge) = FLIGHT, whatever the speed.
- `rollland_v69` (second switch, OFF): a wheeled craft in FLIGHT whose wheels reach the ground sinking under 5 m/s, within 10 deg of the ground's
  bank and between 3 deg nose-down and 16 nose-up, rolls out on its wheels. Off: touching down in flight is what it was. Not asked by Costa; built
  because a take-off that bounces needs it. His call.

Red controls: env `REACH_ROLLTAKEOFF_CONTROL=autorotate|nolift|noground|nogrip|nobrake|hop|earlyrotate`. Gauge numbers: `REACH_ROLLTAKEOFF_SET="key=value,..."`.

## Files
- New: `fps/v69/rolltakeoff/rolltakeoff.gd`, `data/v69/rolltakeoff.json`, `tests/v69rolltakeoff/rolltakeoff.gd`.
- Hooks: 2 anchored one-line edits in `fps/actors/dropship/controller.gd`: the preload (after StallV69's), and
  `if RollV69.tick(self,dt,cmd,space_edge): return` before the `flight_state=="parked" and contact_count<4` line of `tick_plane`. Off: returns false at once.

## Apply (after stallflight_v69)
```
python -I tools\patch_rolltakeoff_v69.py <source dir> --check
python -I tools\patch_rolltakeoff_v69.py <source dir>
python -I tools\patch_rolltakeoff_v69.py <source dir> --revert
```

## What ran in the cloud (ROWS_CLOUD_2026-12-09.txt): 10 arms x Sabre, Bombard = 20 PASS; 20 reds FAIL; 0 script errors
`godot --headless --fixed-fps 60 --path . --script res://tests/v69rolltakeoff/rolltakeoff.gd -- --arm=<arm> [--craft=sabre|bombard] [--control=] [--set=] [--sfset=] [--top=]`
unit, off, nohop, handsoff, liftoff, early, abort, steer, slope, land (+ trace, no verdict). The gauge sets the top speeds itself (Sabre 325,
Bombard 300, the bfflight air table) because the rig does not run the game's speed overlay.

## FINDING: the runway. Full lever, pull at 1.05 x flying speed, flat ground
Stall speed is 28 % of top (STALLFLIGHT's vref_top_frac): Sabre 92 m/s, Bombard 85 m/s. The lab's drag from lift is large, so "flying speed" sits well above the stall.
| thrust_static_g (stallflight.json) | Sabre run | Bombard run |
|---|---|---|
| 0.6 (today's Sabre) | 3,046 m, 35 s, off at 167 m/s | |
| 0.9 (today's Bombard) | 1,357 m, 20 s | 1,181 m, 19 s, off at 126 m/s |
| 1.2 | 767 m, 13 s | 677 m, 13 s |
| 1.6 | 468 m, 9 s | 420 m, 9 s |
| 2.0 | 374 m, 8 s | 335 m, 8 s |
Levers: `thrust_static_g` per craft (changes the climb in the air too), `vref_top_frac` (a lower stall speed), a Shift boost on the roll (not built), or a long strip.
Stopping: Q from 82 m/s takes 598 m (Sabre); a landing roll-out from 117 m/s takes 914 m.

## Rows owed
- Cloud: the 40 rows above again on a second machine; R1 `--check`, apply, `--revert` on the fold tree (done here once; revert compared byte-identical to the fold tree).
- Cloud or PC, UNWRITTEN: an in-game desert row (real terrain, the real Sabre and Bombard, real input) = roll from the firebase, lift off, hand over.
- PC: frame time on and off (7 rays a tick while rolling, 4 on a wheel landing check); core gate with both switches off; Costa flies it.

## Gaps
- Flat slab only. On dunes the wheels follow 4 ground rays and a 0.15 s suspension smoothing; a crest at speed throws the craft into FLIGHT under flying speed. Unseen.
- The hull's boxes do not collide during the roll: 3 forward rays (nose, wingtips) stand in. Soldiers, low walls under ray height and craft beside the path are missed.
- No wheel animation, no sound, no dust. Gear stays down because the state reads "parked"; whether the gear clip retracts after lift-off is the build's own rule, unchecked.
- NPC pilots keep the old takeoff only if they never send W while parked; unchecked. Not synced over the network.
- Shift does nothing on the roll. Space in the air is still the old stop-and-descend landing.
- `engines.gd`, `lance/clips.gd`, `vehsweep/clips.gd`, `doorseat.gd` read `flight_state == "parked"` (some with `landed`); `landed` is false above 0.6 m/s, the rest is unchecked in game.

## v1.1 (10 Dec 00:50Z: Costa's runway pick and the first desert rows). This section wins where it differs from the text above.
- ENGINES RULED (Costa 9 Dec 23:31Z, card "Stronger engines, about 450 m"): the patcher now writes `values.craft.sabre` and `.longsword` `thrust_static_g` 1.6
  into `data/v69/stallflight.json` (backup `*.rolltakeoff_v69.bak`, `--revert` puts it back). Flat slab: wheels to 3 m up after 542 m / 10.1 s (Sabre), 487 m / 9.8 s (Bombard).
- BRAKE KEY: the play build has no Q (`REACH_BFNOQ_V66=on` unbinds it), so the wheel brake is now S held with the lever at the bottom (Q still works where bound).
- HAND-OVER at 3 m, not 0.8 m: in the desert the flight collision stand-in shoved a nose-high hull 0.4 to 1.0 m out of the ground on the first flight tick and
  STALLFLIGHT took the shove for its velocity (Bombard thrown up at 59 m/s). At 3 m: handover 1, contact 0, both craft climb away.
- With 1.6 g engines a pull held from a standstill does fly away (the engines carry part of the weight nose-up); the gauge's early arm now checks only that the
  nose stays down under rotate speed and that pushing it down recovers.
- IN-GAME DESERT ROWS (new): `tests/v69rolltakeoff/ri_rolltakeoff.gd` (extends `tests/v68/ri_flight/ri_flight.gd`; real desert, real Sabre / Bombard, real keys and mouse),
  rows `rt_takeoff`, `rt_handsoff`, `rt_abort` + reds, rows file `ri_rows_cloud.json`, results `RI_ROWS_CLOUD_2026-12-09.txt`: 12 of 12 as wanted on the cloud runner.
  Needs `REACH_SURVIVAL_V67=off` (survival puts parked craft away). Measured: Sabre 708 m / 11.3 s to 3 m up (off at 127 m/s), Bombard 637 m / 11.0 s;
  stop from 50 m/s with S: 548 m, 14 s (2 s of that is the lever coming down), pilot can exit.
- FINDING, the map: no clear runway. Flattest strips within 3 km of Firebase Anvil (0,0): 500 m at (250,-750) heading 202.5, bump 0.09 m; 700 m at (500,-2500) heading 225,
  bump 0.44 m but a rock at 634 m; the rows used (-1500,2000) heading 315, bump 0.80 m, slope 0.61 deg. A rock on the strip at speed is a crash. The map lane owes a
  cleared flat strip of about 800 m at the firebase (take-off 640 to 710 m as flown by the test pilot; a landing roll-out from 117 m/s needs about 900 m).
- Rows owed now: PC frame time on/off, core gate with both switches off, the 12 desert rows on the PC tree, Costa flies it.

## v1.2 (10 Dec 01:20Z): on stallflight_v69 v1.4 (doorbell 5fa0aaf, height fade, Costa 10 Dec 00:59Z)
No code change. Costa kept 1.6 g for takeoff; STALLFLIGHT now fades fighter thrust above 1 km (its `alt_` keys). This patcher still writes `thrust_static_g` 1.6 into the
sabre and longsword rows and leaves the `alt_` keys alone. ORDER: stallflight's files first, then this patcher, and again after any stallflight re-apply (its files overwrite the rows).
Rerun on v1.4: flat gauge 20 PASS / 20 reds FAIL, 0 script errors; desert rows 12 of 12 as wanted.

## v1.3 (10 Dec 02:45Z): desert rows fixed for the PC; wheel landings approved
- PC load error fixed: every member and helper of `ri_rolltakeoff.gd` now carries an `rtk_` prefix (the PC's newer ri_flight had its own `strip`), so no later driver
  version can clash. Only the driver's hooks `_requirements`, `_initialize`, `_env`, `_finish`, `_run` are overridden (same signatures in v2.4 and v2.15).
- Built for ri_flight v2.15 (doorbell claude/project-thread-95sv3p @fa5c44a, engdmg2-v68/driver_v2_15/): the row calls the driver's `_dropin_gate` when it exists,
  and keeps its own drop-in wait on older drivers. Cloud, driver v2.15: 12 of 12 desert rows as wanted (also 12 of 12 on v2.4 before the swap). The module is unchanged since v1.1.
- Costa 10 Dec 02:18Z: "fighters can land, wheel landings when they get close to the ground": `rollland_v69` is approved (still OFF in the data file until the fold).
  Owed: an in-game desert landing row (only the flat-slab `land` arm covers it today).

## v1.4 (10 Dec 09:40Z): on stallflight_v69 v1.4c (doorbell claude/project-thread-4i8amc @58c6bb3)
Module and patcher unchanged. `ri_rolltakeoff.gd`: sets `REACH_FREEFALL_V68=on` (stall flight goes ON only together with the V68 free fall) and adds RT-INSIDE-MAP to
`rt_takeoff` (the rows end about 1.2 km from the map centre; edge check 5,800 m). Cloud on v1.4c + driver v2.15: flat gauge 20 PASS / 20 reds FAIL, 0 script errors;
desert rows 12 of 12 as wanted (slower here now, 3 min a row: give each 900 s). FOLD NOTE: turn on stallflight_v69, freefall_v68, rolltakeoff_v69 and rollland_v69 together.

## v1.5 (10 Dec 12:15Z): wheel landings flown in the desert on the gravel strip (ridgefix_v68 v1.3). This section wins where it differs.
Costa approved wheel landings (10 Dec 02:18Z). New row `rt_land` in `ri_rolltakeoff.gd` (real Sabre / Bombard, real mouse and keys from a seeded approach 1,200 m out, 60 m up),
rows file `ri_rows_land_cloud.json` (6 rows, need `REACH_RIDGEFIX_V68=on`), results `RI_ROWS_LAND_CLOUD_2026-12-10.txt`. New option `--strip=cx,cz,compass_heading,len`.
What the first landings showed, and the MODULE changes (data + code defaults):
- `land_catch_m` 0.6 -> 2.5: the flight collision stand-in held the Bombard's hull off the ground with its wheels still 1.0 to 1.3 m up (and refused nose-up turns from 2.2 m),
  so the wheels never got their turn and it crashed. The wheels now take over 2.5 m up; the velocity is left untouched there and the 5 m/s sink limit is judged when they really touch.
- `brake_g` 0.6 -> 1.0: a 116 m/s touch-down needed 1,030 m to stop; the strip is 900 m.
Cloud (stallflight v1.4c, driver v2.15, ridgefix v1.3 baked without the png import pass): landing rows 6 of 6 as wanted. Sabre: down at 112 m/s, sink 3.6 m/s, 83 m in, stopped at
746 m of 900. Bombard: 100 m/s, 2.5 m/s, 273 m in, stopped at 796 m. Reds (`REACH_ROLLLAND_V69=off`): both crash, as wanted. Take-off on the gravel: Sabre about 913 m with the
test pilot (13 m past the end; its pull is slow), Bombard 651 m. Regression: flat gauge 20 PASS / 20 reds FAIL; the 12 earlier desert rows 12 of 12.
Notes: the strip is CENTRED on (250,-750) (start (422,-1166), end (78,-334)), compass heading 202.5; the ground rises 40 m behind its start, so approaches come in over the far end.
Fighters touch down fast because stall speed is 28 % of top speed (STALLFLIGHT's `vref_top_frac`): 900 m is tight for both the Sabre's take-off and its landing.

## v1.6 (10 Dec 13:10Z): in-game desert rows for boost_v69 v1.1 (real Shift key). Module unchanged since v1.5.
`ri_rolltakeoff.gd` gains rows `rt_boost_noshift`, `rt_boost_takeoff`, `rt_moth_dash`; rows file `ri_rows_boost_cloud.json` (10 rows; env `REACH_BOOST_V69=on`,
`REACH_RIDGEFIX_V68=on`; gravel strip), results `RI_ROWS_BOOST_CLOUD_2026-12-10.txt`. Tree order: stallflight v1.4f, rolltakeoff v1.5+, boost v1.1 (its patcher hooks the
INSTALLED rolltakeoff.gd: rerun it after recopying this module).
- RUN ORDER: `rt_boost_noshift_<craft>` first, then `rt_boost_takeoff_<craft>`: the no-Shift run length is passed in `user://rtk_boost/rtk_base_<craft>.txt`
  (`--basedir=` overrides). Do not run the two in parallel on a fresh machine. (Re-parking a craft after a flight in one process was not reliable.)
- Cloud, 10 of 10 as wanted. Sabre: 913 m / 12.9 s without Shift, 653 m / 7.8 s with (28.5 % shorter, 3.98 s burn, peak +2.00 g). Bombard: 651 m / 11.2 s, 513 m / 8.6 s
  (21 % shorter, 8.4 s burn, +0.50 g). No nose assist (rt69.rot 0 until the pull). Reds: `nopush` fails BURNED + SHORTER; `autoburn` fails RT-BOOST-NEVER.
- FINDING (boost): the HUD words AFTERBURNER / LONG BURN never show on the runway: the roll's own `flight_message` line is written after boost's `roll_done` hook.
- FINDING (Moth, id banshee), `rt_moth_dash` = SKIP: with stallflight_v69 ON the Moth cannot take off at all. It has no HOVER mode and no wheels: Space hovers it up about 3 m,
  then it is in FLIGHT at 0 m/s, drops, "HIT at 6 m/s", ends DISABLED. Three real-input tries, same end. The DASH checks are written but have never run.
  Stall flight must not go ON for the Moth until it has a way into the air (a hover mode, a launch kick, or leaving it off the stall-flight list).

## v1.7 (10 Dec 2026, 13:20Z) - later sections win
- HUD: with boost_v69 folded, the roll's flight line keeps the boost word while it burns: `AFTERBURNER · 3.2 s left · 84 m/s · flying speed 96`
  (rolltakeoff.gd `_roll`; no dependency on boost.gd: it reads boost_active + the line boost's `roll_done` just wrote). The boost patcher's two
  anchors in this module are unchanged. APPLY ORDER unchanged: stallflight, rolltakeoff, boost (rerun the boost patcher after re-copying this module:
  `--revert`, copy, apply).
- New check RT-BOOST-WORD in rt_boost_takeoff (the nopush red fails it too).
- STRIP MOVED (RIDGEFIX_V68 v1.4): the desert rows now use `--strip=-1030,1580,38,1100` (end A (-1368.6,2013.4) to end B, 13.4 m fall).
  The rows need ridgefix v1.4 applied in the tree (v1.3 has no strip there). Row changes: the craft parks 40 m in from the strip end
  (the Bombard hung its rear wheels off end A and never settled); the landing pilot measures height over the strip's own grade.
  Takeoff runs A to B (downhill), landing comes in over B and rolls uphill toward A.
- Cloud, new strip (stallflight v1.4f + boost v1.1 + ridgefix v1.4, driver v2.15): ri_rows_land_cloud.json 6/6 as wanted,
  ri_rows_boost_cloud.json 8 fighter rows as wanted (Moth rows SKIP as before, last run on the old strip).
  Sabre: lift-off 957 m from the end line without Shift, 697 m with; lands and stops at 729 m. Bombard: 750 m, 586 m with Shift; stops at 750 m.
  Flat gauge: 20 arms PASS, red FAIL. Results: RI_ROWS_V17_CLOUD_2026-12-10.txt.
- MOTH: a per-craft stall-flight skip is NOT a one-line data change. StallV69.applies() has no per-craft key (checked v1.4f c5ca73e);
  it needs a small code change in stallflight (e.g. values.skip list read in applies). Not made here: that module is not this package's.
