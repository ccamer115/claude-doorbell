# stallflight_v69 v1: stall-speed flight physics (package for Claude 1)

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
1. TRANSITION. Hover tops out far below stall speed (64 m/s for the Drawbridge), so leaving the takeoff hop or HOVER mode the lift jets carry
   what the wings cannot, only until the craft first passes 1.3 x stall speed (or 25 s), then fade over 3 s and stay off until the pilot lands or
   goes back to HOVER. `transition_max_s = 0` removes it (then FLIGHT mode needs height to dive for speed).
2. `stall_nose_drop` 0.6: once stalled the nose-heavy hull drops toward the fall even with no airspeed (not in the lab; without it a craft
   stalled near zero speed hung nose-up for 20 s and more).
3. `vref_top_frac` 0.4: stall speed scales with each craft's top speed (0.4 x 225 = the lab's 90 m/s for the Drawbridge; stall about 28 % of top).
4. The Space landing in FLIGHT mode still brakes to a stop in the air and descends. That is a stop in flight mode; whether jets keep it is Costa's call.

Red controls: env `REACH_STALLFLIGHT_CONTROL=nogravity|nolift|noswing|freethrust|holdup`. Per-craft numbers: `values.craft.<actor id>`.

## Files
- New: `fps/v69/stallflight/stallflight.gd`, `data/v69/stallflight.json`, `tests/v69stallflight/stallflight.gd`, `tests/v69stallflight/stub_model.tscn`.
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

## Rows still owed
Cloud runner (logic only, no timing): R1 `--check` + apply in a copy of the current V68/V69 tree; R2 all 8 arms PASS and all 8 reds FAIL
there on Godot 4.7 (drop `--top` so the build's own speed table is used); R3 with `flyfeel_v65`, `bfjet_v66`, `bfspeed_v66`, `jetstall_v66`,
`zkeep2_v67`, `flightdmg_v67`, `freefall_v68`, `gscrape_v68` each on: the 8 arms again (soft stick with FLYFEEL's turn and the gscrape bounce
are the two most likely misfits: this hook overwrites the velocity gscrape sets during a hop).
PC: R4 in the game on the desert with `REACH_STALLFLIGHT_V69=on`: take off, HOVER to FLIGHT, a climb to the stall, a dive, a landing; R5 an
engine shot out in FLIGHT (enginedmg on): top speed and thrust drop, yaw pull still there; R6 shot down mid-flight: the hand-over to the
dead-stick fall keeps the velocity (no jump); R7 real mouse and keys for the pull (the cloud arms call `request_pitch`); R8 Sabre, Bombard and
Trebuchet rows of the 8 arms; R9 frame time on and off (no physics queries were added; expect no change); R10 core gate with the switch off.

## Gaps
- Every number that is not the lab's is a guess until Costa flies it. One airframe (the Drawbridge's lab block) scaled by top speed for every
  craft; fighters want their own rows. A disabled fighter falls on the fixed 90 m/s reference, so its lift changes a little at the hit.
- NPC-flown and sim-flown craft keep the old flight. Not synced over the network.
- Desert only. Space and the hangar keep the old model on purpose.
- The HUD reuses FREEFALL's STALL WARNING / STALL label and writes STALL and TRANSITION lines to `flight_message`; no speed tape, no sound.
- `plane_speed` is now the speed along the nose; code that shows speed should read `StallV69.hud_speed(c)` (airspeed). Not hooked.
- Mouse yaw turns flatter than before (the airflow resists a skid, as in the lab): banking and pulling is how it turns.
- After a ground hit and CRAWL, flight starts again with a fresh transition.
