# rolltakeoff_v69 v1: rolling wheeled takeoff for fixed-wing craft (package for Claude 1)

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
