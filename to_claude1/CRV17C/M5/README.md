# CRV17C M5: F6 GUARD (sweepfast only with bombardlag_v67 ON). MONDAY, ON. Claude2 cloud, 13 Dec ~18:50Z. Fiction: a video game.

Base: 8d973774 + main 895bbfae + I5 v3. `M5_f6guard_on_v3_895bbfae.diff` applies clean. It touches 2 files: fps/actors/dropship/controller.gd (one condition plus its comment) and the new gauge tests/crv17c/m5_f6guard.gd. No data change and no binaries.

## Change (K7 F6 note 1)
In `rotate_local_safe`, the F6 open-air shortcut condition gains `and FCTL67.lag_on()`.

The shortcut's proof ("start and end open, so every pose between is open") only holds while `cp66_clear` is bombardlag's hull-box volume test. That test uses a 4 m margin. With `REACH_BOMBARDLAG_V67=off`, `cp66_clear` falls back to the old two rays from the hull centre, and two clear rays say nothing about the poses between. With the guard, bombardlag off means every 0.25° step is tested again (the base behaviour).

The comment now also records K7 note 2: the proof needs bombardlag `margin_m` ≥ ~2.5 m. Today it is 4.0.

The switches are unchanged:
- F6 is still `crv17c_f6_sweepfast` (ON); `REACH_CRV17C_F6_SWEEPFAST=off` gives the full sweep.
- Every bat sets bombardlag ON (PLAY_SAFE too), so play is unchanged. This only hardens a latent case.

## Gauges (cloud Godot 4.7.2, real controller in the flight lab, 600 turns at 300 m / 30 m / 6 m / 4 m from a wall)
| Run | bombardlag ON arm | bombardlag OFF arm | Result |
|---|---|---|---|
| **M5 gauge, with guard** | shortcut used 150, 0 different answers, pose diff 0 | **shortcut used 0**, 0 different answers | **PASS** (exit 0) |
| **Red: same gauge, tree without the guard** | 150, 0 diff | **shortcut used 382** (it took the unproven path at 30 m, 6 m and beside the wall) | **FAIL** (exit 1) |
| F6's own gauge after the change (f6_sweepfast.gd) | 150 used, 0 different answers | n/a | PASS |

Note: with no guard, the 382 unproven shortcuts still gave the same answers on this flat lab ground. The risk is thin obstacles between the end poses, which the lab doesn't have. The guard removes the case instead of trusting luck.

Logs: gauge_m5_guard.txt, gauge_m5_red_noguard.txt, gauge_f6_sweepfast_after.txt.
