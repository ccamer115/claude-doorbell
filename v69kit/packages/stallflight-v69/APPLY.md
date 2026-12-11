# stallflight_v69 v1.2: stall-speed flight physics (package for Claude 1) (latest section: v1.4h)

Fiction: Project Reach is a video game. Ruling (Costa, 5 Dec 2026 21:44Z): in FLIGHT mode every craft has a stall speed even with all
engines (only HOVER / VTOL mode is safe), and gravity changes speed: a dive gains it, a climb loses it until the wing stalls and the nose
falls through. Built 9 Dec 2026 by a cloud thread. Target: the build after V68. Hook anchors were read from
`Experiments\x_v68fold2_2026-12-07\source` (PC, 9 Dec ~20:30Z).
**Run in the cloud against the V66 source snapshot (ProjectReach-Source main, 4a44dd4) with the game's own craft controller on Godot 4.5.1,
a stand-in model, and V68's `fps/v68/freefall/freefall.gd` + `data/v68/freefall.json` copied in. Not run in the V68 tree, not run in the
game, not flown by a person.**

## What it does (switch `stallflight_v69`, data `data/v69/stallflight.json`, default OFF; env `REACH_STALLFLIGHT_V69=on|off` wins)
For a piloted craft in fast flight (`tick_plane`, `flight_state == "flight"`, in air, desert map) the velocity becomes a real state instead of
throttle x top speed along the nose: weight, wing lift (speed squared x the angle between nose and path), drag, thrust along the nose, a stall.
The step is `FreeFallV68.step_velocity`, the same one a disabled craft falls on, flown "healthy" exactly as Crash Lab v15/v16 does before the
hit: no jam, no buffet, no damage drag, thrust that fades to the drag of level flight at the craft's table top speed. Lift, drag and stall
numbers come from `data/v68/freefall.json` (Costa's signed-off rev 15 block); nothing is copied.

- No assists: the stick's attitude is the controller's own. Added turning is only the air's: sideslip turns the nose into the airflow, and past
  the stall the nose swings onto the fall and stays wherever it ends (the pilot pulls out).
- Throttle is thrust, not speed. Full throttle level settles at the table's top speed. Q (the brake) is an air brake: drag, lever to zero.
- Engine damage: ENGDMG already scales `tuning.maximum` inside the tick; thrust follows it.
- Untouched: HOVER mode, takeoff rise, the Space landing descent, space, the hangar (`bay_scale < 1`), CRAWL, a disabled craft, empty craft.
- When ON it overrides (they still run, then the hook overwrites velocity and plane_speed): the throttle speed ladder and floor,
  `jetstall_v66`, `zkeep2_v67`'s path bend, BFFLIGHT `shape_accel`, FLYFEEL's travel.

Design calls made here, not ruled by Costa (all in the data file):
1. NO HELP OUT OF HOVER (Costa's pick, 9 Dec 21:24Z): `transition_max_s` is 0. Going to FLIGHT below flying speed nothing carries the craft:
   it drops, the nose falls onto the fall, the dive buys speed, the pilot pulls out. The lift-jet TRANSITION (jets carry what the wings cannot
   until 1.3 x stall speed, once) is still in the code behind `transition_max_s = 25` and is OFF.
2. `stall_nose_drop` 0.6: once stalled the nose-heavy hull drops toward the fall even with no airspeed (not in the lab; without it a craft
   stalled near zero speed hung nose-up for 20 s and more).
3. `vref_top_frac` 0.4: stall speed scales with each craft's top speed (0.4 x 225 = the lab's 90 m/s for the Drawbridge; stall about 28 % of top).
4. The Space landing in FLIGHT mode still brakes to a stop in the air and descends. That is a stop in flight mode; whether jets keep it is Costa's call.

Red controls: env `REACH_STALLFLIGHT_CONTROL=nogravity|nolift|noswing|freethrust|holdup`. Per-craft numbers: `values.craft.<actor id>`.

## Files
- New: `fps/v69/stallflight/stallflight.gd`, `data/v69/stallflight.json`, `tests/v69stallflight/stallflight.gd`, `tests/v69stallflight/ri_stallflight.gd`, `tests/v69stallflight/stub_model.tscn`.
- Hooks: 2 anchored one-line edits in `fps/actors/dropship/controller.gd` (the preload; `StallV69.travel(self,dt,cmd)` after the
  gscrape / jetstall / FLYFEEL travel line in `tick_plane`). The call returns at once while OFF.
- Needs `fps/v68/freefall/freefall.gd` and `data/v68/freefall.json` (in V68). `freefall_v68` itself may be on or off.

## Apply
```
python -I tools\patch_stallflight_v69.py <source dir> --check     # every edit needs an anchor that matches exactly once
python -I tools\patch_stallflight_v69.py <source dir>             # backs up controller.gd as *.stallflight_v69.bak, hooks, copies files\
python -I tools\patch_stallflight_v69.py <source dir> --revert    # put back
```
Checked here: `--check`, apply and `--revert` against the staged copy of the V68 fold tree's controller.gd (revert is byte-identical).

## What ran in the cloud (V66 snapshot, Godot 4.5.1, stand-in model, top speed set to 225 with `--top`)
`godot --headless --fixed-fps 60 --path . --script res://tests/v69stallflight/stallflight.gd -- --arm=<arm> [--control=<red>] [--set=k=v]`

| Arm | Result | Red control | Result |
|---|---|---|---|
| unit (thrust tops out at table speed, stall speed 63.6 m/s, past-stall pull, lift-jet share) | PASS | --control=freethrust | FAIL |
| off (switch off: 5 s level = old model, module keeps no state) | PASS | --control=on | FAIL |
| handsoff (5 s hands off at 185 m/s: nose and bank do not move) | PASS | --set=weathervane_past_stall_only=0 | FAIL |
| dive (15 s full throttle from 185: 30 deg dive 264 m/s, level 199, table top 225) | PASS | --control=nogravity | FAIL |
| climb (75 deg climb: 185 down to 18 m/s, stalls at 32.5 s, nose 20 deg under the horizon 7.5 s later with no stick, flying again) | PASS | --control=noswing | FAIL |
| nostop (throttle shut 40 s: lowest airspeed 42 m/s, stalls, comes down 1,285 m) | PASS | --control=nogravity | FAIL |
| topspeed (120 s full throttle: 224 of 225 m/s, never past it) | PASS | --control=freethrust | FAIL |
| transition (standstill, full throttle: jets carry it 17.7 s, 11 m lost, off at 97 m/s; throttle shut later: stalls, jets stay off) | PASS | --control=holdup | FAIL |

Feel traces (`--arm=trace`): full pull held from 185 m/s level costs 100 m/s in 6 s and stalls at about 35 m/s after 16 s; a 60 degree banked full
pull is down to 65 m/s in 14 s; hands off nose level at 150 m/s sinks about 8 m/s (level flight needs the nose about 3 degrees up); the steep
climb's fall-through ends in a 35 degree dive that reaches 282 m/s if nobody pulls (the lab's own figure).

## v1.1 (9 Dec, after the cloud runner passed R1 to R3)
- `stallflight.gd --craft=sabre|bombard|trebuchet|<tuning id>` (R8): that craft's own tuning row; every speed in the arms scales with its top speed.
  Without `--top` the build's own speed table is used (a table under 150 m/s, the 28 Nov snapshot, is flown at the 29 Nov tops and says so).
  Cloud: Sabre and Bombard pass off, handsoff, dive, climb, nostop, topspeed, transition (7 of 7 each). Sabre: stall 85 m/s, 30 deg dive 331 of
  300, 75 deg climb stalls at 43 s. Bombard (0.9 g engines): stall 69 m/s, climb stalls only after 62 s and ends in an 18 deg dive.
  Trebuchet (`vulture`) prints SKIP in this tree: it is a hover craft with no fast-flight mode here, so stall flight never runs on it. If the
  PC tree gives it a FLIGHT mode the arms run; if it still SKIPs, that is the answer for R8.
- A swinging nose now counts as stalled (a quick craft swung its nose down before the stall angle showed again, so the flag and the STALL label never came on).
- `ri_stallflight.gd` (R4 to R7): three in-game rows on top of the real-input flight driver. It `extends res://tests/v68/ri_flight/ri_flight.gd`
  (driver v2.4, doorbell f7d8a00 `engdmg2-v68/driver_v2_4/`), so that file must be in the tree at that path. Windowed, desert:
  `godot --audio-driver Dummy --path . --script res://tests/v69stallflight/ri_stallflight.gd -- --row=sf_fly|sf_engine|sf_handover [--control=<red>] [--bat=<PLAY.bat>]`
  - `sf_fly` (R4 + R7): lift jets carry it out of HOVER and switch off; a real mouse pull to +70 degrees stalls it; hands off the nose falls
    through; a held 40 degree dive passes the table's top speed; a mouse pull-out. Reds `--control=off` and `--control=noswing` must FAIL.
  - `sf_engine` (R5): level at full throttle, WING L shot out: thrust and level speed drop, it still flies. Red `--control=nohit` must FAIL.
  - `sf_handover` (R6): four engines out in level flight: the velocity over the 3 ticks after Disabled is within 6 m/s and 4 degrees of the
    tick before. No red (reported with numbers).
  **UNRUN.** The desert game cannot boot in the cloud. Checked here only: it parses, an unknown row is refused, and a known row reaches the
  driver's own file check. The first PC run is its first run; expect a round or two of fixes like the driver itself needed.
  Likely trouble: the map edge (the climb and dive are steep to stay close; the result line prints the distance from the start), and `to_flight`
  holding height by pitch while the lift jets still carry the craft.

## v1.2 (9 Dec 21:45Z: Costa's "No help at all", and the cloud runner's first in-game run)
- Default `transition_max_s` 0. New arm `nohelp` (red `--set=transition_max_s=25`); the `transition` arm now turns the option on itself.
  Cloud, standstill at full throttle, robot pilot (hands off until 1.8 x stall speed, then a pull never past 10 deg of angle of attack):
  Drawbridge flying speed after 6 s, level again 2,139 m lower; Sabre 2,489 m; Bombard about 1,200 m. Flying speed alone costs about 210 m
  and leaves the nose 64 degrees down; the rest is the pull-out. A human will do better than this robot, not ten times better.
  CONSEQUENCES for Costa (told 9 Dec): HOVER climbs at 5 m/s, so a Drawbridge needs minutes of climbing before FLIGHT; a jet's 4 m takeoff hop
  cannot get it flying at all.
- FINDING: on its lab numbers the Drawbridge cannot hold level flight under about 114 m/s (1.8 x stall speed) even at full throttle: drag from
  lift (0.8 g at 95 m/s) beats its 0.63 g engines. That is why the first in-game runs mushed down from 95 to 58 m/s into the ground.
  `thrust_static_g` (the lab's "engine push at low speed") is the lever; it is Costa's to tune.
- FINDING: a full-rate pull stalls a fighter at once (its stick is far quicker than its lift), and a stalled nose keeps swinging until the angle is
  back under 6 degrees. Fighters need their own numbers before this is pleasant.
- In-game rows fixed from the runner's logs: every row now enters FLIGHT the no-help way from `--alt` (2500 m default; `--jets` flies the
  lift-jet option from 900 m via `REACH_STALLFLIGHT_SET=transition_max_s=25`), reaches 2 x stall speed before levelling, reads the table top
  in FLIGHT mode (HOVER carries its own 60 m/s row), skips the dive under 900 m, pulls with a measured mouse move (`ease_to`, never past
  10 deg of angle of attack); `sf_engine` judges thrust (speeds reported); `sf_handover` no longer misses a craft that reads Disabled in
  the same tick as the shots. Watchdog default 1200 s (the HOVER climb to 2500 m is over 8 minutes). STILL UNRUN in this form.
- New gauge-only env `REACH_STALLFLIGHT_SET="key=value,..."` lays numbers over the data file.

## v1.3 (9 Dec 22:30Z: Costa's entry ruling, 22:05Z)
Costa: "have a boost effect that can get you to 80% of stall speed, but not all the way. So you still need speed" and "make the boost the
shift thing where the player has to activate it". Fixed-wing craft get a rolling wheeled takeoff instead: NOT in this package (see
`ROLLING_TAKEOFF_HANDOFF_2026-12-09.md` next to this folder).
- Nothing is automatic. On a craft with a HOVER mode, while the game's own Shift boost burns (`boost_active`: key held, lever up, charge
  left; drains over `boostDuration`, recharges as before) and the airspeed is under `boost_to_stall_frac` (0.8) x stall speed, the engines
  push along the nose at `boost_g` (2.0), never past the 0.8. From there to stall speed Shift adds nothing (no boost top either); at
  flying speed Shift is the old top-speed boost. `flight_message` shows a BOOST line. `transition_max_s` stays 0.
- Cloud arm `boost` (5 checks; reds `--set=boost_to_stall_frac=0` and `--control=autoboost`): PASS, both reds FAIL. Drawbridge from a
  standstill: Shift kick 1.0 to 1.4 s to 50.9 m/s, still stalled, flying speed about 5 s in. Level again 520 m below the start with Shift
  held from the first tick, 1,446 m when pressed a second late, 2,139 m with no boost.
- In-game rows: the entry holds Shift with W, lets go at stall speed, logs the boost and fails if it passed the cap. UNRUN.
- Unchecked: FLYFEEL's own boost bar with this switch on (the module reads the controller's `boost_active` only).

## v1.3a (9 Dec 22:50Z: after the cloud runner's v1.2 in-game run)
The v1.2 in-game rows failed for one reason: the no-help entry from 2,500 m hit the ground (drop to 127 m/s, then a 60 s pull-out that
never levelled). The logic arm shows the same thing: a pull begun at 1.8 x stall speed mushes (56 s, 2,139 m). Cloud sweep: begun at
2.4 x stall speed it is level about 20 s after the start, 1,558 m down with no boost, 1,249 m with Shift pressed a second late.
- In-game rows: drop to 2.4 x stall speed before the pull; pull eased at 12 deg of angle of attack; start height 3,000 m; watchdog
  1500 s; "nose fell through" also counts 20 deg down from where the mouse was let go (the --jets run stopped at -9 deg of a -10 limit).
- Logic arms `nohelp` and `boost` pull from 2.4 x; `--at=` and `--ease=` sweep the pull.
- FINDING for Costa's feel pass: the Drawbridge pulls out of a dive slowly on the lab numbers (about 15 s and 1 km from a 65 deg dive).

## v1.3b (9 Dec 23:15Z: after the cloud runner's v1.3a in-game run)
v1.3a's entry levelled the nose at once and then tried to hold height; the Drawbridge cannot hold level under about 1.8 x stall speed, so
it mushed down to 54 m/s. The rows' pilot now flies it the way the craft needs: nose up to -5 deg, a 6 deg dive to 2.6 x stall speed,
then level off; `_cruise` holds height but puts the nose 6 deg down under 2 x stall speed. "Entry cost" is now measured from the entry's
own lowest point. New cloud arm `entry` flies this same pilot law in the logic rig: PASS (level 41.5 s after the start at 160 m/s,
1,551 m down, then holds height for 20 s while speeding up to 183 m/s). In-game rows UNRUN in this form.

## v1.3c (9 Dec 23:35Z: after the cloud runner's v1.3b run: sf_engine and sf_handover PASS, sf_fly failed at its last step)
sf_fly ran out of height: its dive reached only 143 m/s by 900 m, and the pull-out then asked for level flight with no sink, which this
craft cannot give after a pull (it bled from 144 to 80 m/s in 5 s, mushed and stalled again). New cloud arm `flyseq` flies the row's
pilot after the entry and reproduced the game's numbers (stall after 10.7 s, 144 m/s after 12.8 s). Fix: sf_fly starts at 4,800 m
(the dive past top speed and its pull-out need 2,412 m under the stall), dive floor 700 m, the pull-out ends at nose -5 deg while still
flying. Watchdog 1800 s. `flyseq`: PASS (234 m/s after 24 s; nose up 4.2 s later at 188 m/s).

## v1.3d (9 Dec 23:55Z: after the cloud runner's v1.3c run)
sf_fly from 4,800 m: the craft went Disabled in mid-air 16 s into the dive (172 m/s, 2,309 m AGL, 7.9 km from the start); the dive and
pull-out loops then ended at once. Cause not shown in the log; the passing rows ended 6.8 and 7.6 km out, so the map edge is the
suspect (UNCONFIRMED). sf_fly now skips the level-off run after the entry (about 4 km) and climbs straight from the pull-out, and it
logs state, position and distance if the craft leaves 'ok' in the air.

## v1.3e (10 Dec 01:15Z: rolltakeoff_v69 v1.1 writes fighter thrust_static_g 1.6 into this package's data file)
- Tolerated: the module reads any `values.craft.<id>` rows; this package's patcher never touches the data file. ORDER MATTERS: copying
  this package's `files/` again after rolltakeoff's patcher ran puts the data file back and drops its rows; rerun its patcher after.
- FINDING (cloud, Sabre and Bombard, `--set=thrust_static_g=1.6`): 7 of 8 arms pass; `climb` FAILS. At 75 deg and full throttle the
  speed settles (Sabre 247 to 194 m/s, Bombard 200 to 157) and the wing never stalls: the engines carry the craft. That breaks Costa's
  5 Dec rule ("flying straight up, you start losing speed slowly until you stall"). Asked Costa 10 Dec.
- New lever `thrust_fade_frac` (default 1.0 = no change; optional 5th argument of `StallV69.thrust_g`): tried 0.7, 0.5, 0.3 with 1.6:
  the climb still does not stall (it hangs on thrust under the stall angle). The fix that works is not having 1.6 in the air at all.

## v1.4 (10 Dec 01:40Z: Costa's height fade for fighter engines, 10 Dec 00:59Z)
Costa: "a fake altitude thing where the higher they go up, the weaker their engines get. So still the 1.6 G push for the takeoff, but
then as they get like above a kilometer or something, it goes down to 1.4, 1.2 to the point where they'll stall."
- `StallV69.static_at`: a craft's `thrust_static_g` is whole up to `alt_fade_from_m` and weakens in a straight line to `alt_static_g`
  at `alt_fade_to_m`. Height is world height minus `alt_zero_y` (0), not height over the dunes. Default off (0); set in this package's
  data for `sabre` and `longsword`: from 1,000 m, to 4,000 m, down to 0.6 g (1.4 g at 1.6 km, 1.2 g at 2.2 km). Top speed unchanged.
- The 1.6 g itself is still written by rolltakeoff_v69's patcher (it keeps these rows: it only sets `thrust_static_g`).
- Cloud, with `--set=thrust_static_g=1.6 --h=300`: `climb --craft=sabre` PASS (stalls after 49.8 s, nose falls through, flying again
  15 s later), `climb --craft=bombard` PASS (44.5 s); red `--set=alt_fade_from_m=0` FAILS. `unit` has UNIT-ALTFADE. All other arms PASS.
- Not checked in the game. Above 4 km a fighter has its ordinary engines and cannot hold level under about 150 m/s (Sabre).

## v1.4a (10 Dec 02:25Z: PC R8 on v1.3b: `boost` FAILED on Sabre and Bombard with "ran for 0.0 s")
Not a bug: fixed-wing craft have no HOVER mode, so by Costa's ruling they get no Shift kick (they take off on their wheels). The arm now
says so: on a craft with no HOVER mode `boost` is judged by one check, BOOST-FIXEDWING-NONE (Shift held 4 s, the kick never fires):
Sabre and Bombard PASS in the cloud; red `--arm=boost --control=fixedkick` (Drawbridge judged as fixed-wing) FAILS.

## v1.4b (10 Dec 02:40Z: in-game rows on driver v2.15)
`ri_stallflight.gd` now needs `tests/v68/ri_flight/ri_flight.gd` v2.15 or later (doorbell claude/project-thread-95sv3p fa5c44a,
engdmg2-v68/driver_v2_15/): its drop-in gate and key guard are inherited through `super._run()`, and the rows' held W and Shift go
through the guard's `_key` so a dropped key is pressed again. Parse-checked against v2.15 here; not run (no V68 tree in this container).

## v1.4c (10 Dec 09:00Z: full cloud pass on the V68 tree with driver v2.16, run in this thread's own runner)
Logic: 44 rows as expected (12 Drawbridge arms PASS, 12 reds FAIL, Sabre and Bombard 8 arms each PASS, height-fade climbs PASS, their
reds FAIL). In-game rows changed after what the runs showed:
- MAP EDGE. The pad is at the middle of a square 6,000 m to each edge and the rows flew straight along an axis: earlier "passes" ended
  6.8 to 7.6 km out, inside the 10 s countdown; this time the out-of-bounds fire hit sf_engine (hull -87 % at x -8849) and sf_handover.
  Now: in HOVER before the entry the pilot yaws with the mouse toward the nearest corner (8 km of room); the entry is shorter (the drop
  runs to 3.1 x stall speed and the pull goes straight to level: about 3.4 km instead of 6); the cruises are 6 s and 8 s; and every
  verdict includes "inside the map" (`edge_ok()`, 5,800 m), with a log line the moment a run crosses.
- sf_engine must end still flying (state ok); before, Disabled also passed, which hid the out-of-bounds hit.
- FREE FALL. The play bat leaves `freefall_v68` off, so sf_handover was measuring the old glide script, which lays the velocity along
  the nose at once: a jump of speed x sin(angle of attack) (5.75 to 7.46 m/s, which is why it sat on the 6 m/s limit). The rows now set
  `REACH_FREEFALL_V68=on` (`--oldfall` keeps the bat's value): handover change 0.24 m/s and 0.06 deg over 3 ticks.
  FINDING: stall flight should only go ON together with freefall_v68; with the old glide script a hit in a hard pull would kick the
  path sideways by tens of m/s.
- The hover yaw by mouse is not precise (one run turned 90 deg, one stopped 16 deg short); the turn accepts any corner within 15 deg
  and the edge check guards the verdict.

## v1.4d (10 Dec 11:40Z: stall flight together with MOTH_V68d, cloud)
Tree: V68 fold2 + PC_BATCH 08/08c + MOTH_V68d, then this package (patcher: both anchors match once), freefall on, driver v2.16.
- Coexist: no script errors; MOTH mo08 (drop40, 4 craft) PASS with stall flight off and on (on: the Moth falls at 1.00 g, nose to -82 deg,
  stall flight's own fall); mo01 FAILS the same way off and on (HOVER sinks 3 m after takeoff, then "not seated"): not stall flight.
  sf_fly, sf_engine, sf_handover with the four MOTH switches on: see the results folder.
- CLASH FOUND AND FIXED: with stall flight ON jetstall is overridden in FLIGHT, so MOTH's ruled Moth stall speed (44 m/s,
  jetstall_craftstall_v68, bfflight.json stall_mps_by_craft) was ignored and the Moth would have stalled at 28 % of its 450 m/s top, about
  127 m/s. Now `StallV69.own_stall_mps`: a craft with `values.craft.<id>.stall_mps` here, or a row in MOTH's stall_mps_by_craft while its
  switch is on, stalls at that speed (reference speed laid there; plain drag scaled so level drag at top speed is unchanged).
  `use_jetstall_craftstall` 0 turns the lookup off. Cloud: UNIT-OWNSTALL PASS (reads 44 for the Moth; 0 with the MOTH switch off), red
  `--arm=unit --set=use_jetstall_craftstall=0` with REACH_JETSTALL_CRAFTSTALL_V68=on FAILS; Sabre with `--set=stall_mps=44` passes handsoff,
  dive, climb, nostop, topspeed. NOT flown as the Moth itself: the gauge rig has no Moth row and mo01 cannot seat one yet.
- Still jetstall's and unused in FLIGHT with stall flight on: onegee and nodouble (stall flight's fall is 1 g by construction: mo08).

## v1.4e (10 Dec 12:05Z: two faults in the gauge file, found by the PC R8 run and this thread's rerun; the game module is unchanged from v1.4d)
- `--arm=entry` FAILED at 58c6bb3 and 22b24f6 (PC: "flying level 0.0 s ... slowest 1000000000 m/s"): a test default of mine pushed the nose
  to -60 deg in the drop instead of hands off, which the in-game rows never do. Default is hands off again (`--pitch=-60` tries the push).
- UNIT-OWNSTALL read MOTH's switch from the env only; it now reads the data flag with the env winning, as the game does.
- Cloud rerun of all 46 logic rows: with MOTH_V68d in the tree 46 of 46 as wanted; without MOTH 45 of 46, the one miss being the own-stall
  red, which needs MOTH's row to exist (run it only on a tree with MOTH).

## v1.4f (10 Dec 12:50Z)
- EXTRA THRUST INPUT for other packages (boost_v69): craft meta `sf69_extra_g` (g along the nose), set each tick by the writer, added
  whatever the lever says, capped at `extra_g_max` (5), cleared every tick. Nothing in this package sets it. Cloud: `--arm=extra` PASS,
  red `--set=extra_g_max=0` FAIL.
- Moth under stall flight (with MOTH_V68e hovertrim on): MOTHFLY hover, z0, drop40 PASS; zspeed fails only its "climbing at the end" bar
  (hands off after Z the old model climbed by itself; stall flight holds the nose and sinks a little: no assists). See
  /mnt/project-files/MOTH_V68/MOTH_V68e_hovertrim/APPLY.md.
- All 47 logic rows as wanted on the V68 tree; in-game rows rerun: see results-2026-12-10/stallflight_v1_4f/.

## v1.4g (10 Dec 13:50Z, made by the rolling-takeoff thread; the stall-flight thread is retired)
- PER-CRAFT SKIP: `values.craft.<id>.skip = 1` in data/v69/stallflight.json keeps that craft on the old flight model: `StallV69.applies()`
  returns false for it (new `StallV69.skips(id)`). Set for `banshee` (the Moth). Set it to 0 to put the Moth back under stall flight.
  Red control `REACH_STALLFLIGHT_CONTROL=noskip` (nobody skipped); gauge lever override `skip_craft`.
- Gauge arm `--arm=skip` (SKIP-DATA, SKIP-OLDMODEL, SKIP-OTHERS-FLY): Drawbridge, Sabre, Bombard PASS; red `--control=noskip` FAIL.
- Cloud: 51 logic rows as wanted (the 47 of v1.4f + 4), run WITHOUT the play build's settings as before. Rows file: now sf14h_logic.json.
  In-game sf rows not rerun (the change only adds an early return for a skipped craft).
- Re-copying data/v69/stallflight.json drops the rows rolltakeoff_v69 and boost_v69 wrote: rerun those two patchers after this apply.
- NOTE 1: with the play build's settings (V68_PLAY.bat as the runner's base env) the flat-rig rows C_sabre_nostop and C_bombard_nostop FAIL
  (speed reaches 0, no stall). Same with the v1.4f files, so not from this change; cause not looked into.
- NOTE 2: the Moth was NOT flown in the game here. The test tree lacks PC_BATCH 08/08c + MOTH_V68d/e, and there the Moth is knocked down
  one second after takeoff with or without the skip (the known hover fault MOTH_V68e fixes). MOTH_V68e's own run flew the Moth under stall
  flight with hovertrim on. So the earlier "Moth cannot take off under stall flight" finding (rolltakeoff v1.6) came from a tree without
  the Moth fixes and should not be relied on.

## v1.4h (10 Dec 14:40Z, rolling-takeoff thread) - FLIGHT BUG FIX, needs a RE-PATCH of controller.gd
- BUG (in every version before this, in the build Costa plays): the old stall rule `jetstall_v66` is ON in V68_PLAY.bat. Its sink and speed were
  replaced by stall flight, but its NOSE PUSH was not: under its own stall speed (0.40 x top: Sabre 130 m/s, stall flight's real stall is 92)
  it turns the hull nose-down at up to 0.8 rad/s. A fighter slowing down had its nose pushed over at 130 m/s without the pilot asking, never
  reached the real stall and dived (flat rig: throttle shut from 150 m/s, 5,989 m lost into the ground). Found by bisecting the 198 play settings
  on the C_sabre_nostop row: REACH_JETSTALL_V66=on alone does it. Dropships were not touched (jetstall skips them).
- FIX: two new calls around the controller's jetstall line, `StallV69.old_pre(self)` before and `StallV69.old_post(self)` after: while stall
  flight flies the craft, the hull keeps the attitude it had before the old rule. Off / skipped craft / not in flight: nothing.
  Red control `REACH_STALLFLIGHT_CONTROL=oldnose` (the push stays).
- APPLY: the patcher has 4 edits now. On a tree with an older stallflight: revert boost, rolltakeoff, stallflight (that order), then apply
  stallflight, rolltakeoff, boost. Hook order checked in the cloud tree: old_pre, jetstall, old_post, BoostV69.flight, StallV69.travel.
- Cloud: sf14h_logic.json = 55 rows (51 + 4 with REACH_JETSTALL_V66=on, one a red): 55/55 as wanted with NO play settings and 55/55 with
  V68_PLAY.bat as base env (ROWS_CLOUD_V14H_2026-12-10.txt, ROWS_CLOUD_V14H_PLAYENV_2026-12-10.txt). From now on run the logic rows BOTH ways.
  Desert, play settings, rolltakeoff v1.7 + boost v1.1 + ridgefix v1.4: rt_takeoff_gravel, rt_land, rt_boost_takeoff for Sabre and Bombard PASS
  (landings stop a little later than before: Sabre 765 m, Bombard 801 m of 1,100; the old push was part of those approaches).
  NOT rerun: the long in-game sf_fly / sf_engine / sf_handover rows (Drawbridge; jetstall never applied to it).

## Rows still owed
PC: R4/R7 `sf_fly` and its two reds; R5 `sf_engine` and its red; R6 `sf_handover`; cloud: arm `boost` and its two reds. R8 the 8 arms (with `boost`; fighters have no HOVER mode so `boost` should FAIL BOOST-ON there, which is the rule) with `--craft=sabre`, `--craft=bombard`,
`--craft=trebuchet` on the PC tree (real art, the build's speed table); R9 frame time on and off; R10 core gate with the switch off.
Still open from R3: `gscrape_v68` was not in the tree, so the bounce misfit (this hook overwrites the velocity gscrape sets during a hop) is unchecked.

## Gaps
- Every number that is not the lab's is a guess until Costa flies it. One airframe (the Drawbridge's lab block) scaled by top speed for every
  craft; fighters want their own rows. A disabled fighter falls on the fixed 90 m/s reference, so its lift changes a little at the hit.
- NPC-flown and sim-flown craft keep the old flight. Not synced over the network.
- Desert only. Space and the hangar keep the old model on purpose.
- The HUD reuses FREEFALL's STALL WARNING / STALL label and writes STALL and TRANSITION lines to `flight_message`; no speed tape, no sound.
- `plane_speed` is now the speed along the nose; code that shows speed should read `StallV69.hud_speed(c)` (airspeed). Not hooked.
- Mouse yaw turns flatter than before (the airflow resists a skid, as in the lab): banking and pulling is how it turns.
- After a ground hit and CRAWL, flight starts again with a fresh transition.
