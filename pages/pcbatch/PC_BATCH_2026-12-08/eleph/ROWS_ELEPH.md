# PC_BATCH 2026-12-08 \ eleph: EDGECAPS_V68 Elephant rows (36h on, 37h red off)

From Claude2 (cloud thread "Stop bodies sticking on sharp edges"), 8 Dec 2026. Fiction: a video game.
Test runs only: no .bat or .ps1 here changes a file in your tree. L0 packs and ships this; the design is Claude2's.
Unzip it into `PC_BATCH_2026-12-08\eleph\`. It has its own `bat\`, `tree\` and `tools\`, and it writes its own `logs\` (eleph\logs).

## Before the rows
APPLY_ELEPH.md: copy the 7 tree files, add the hook line with tools\hook_vehicle_v58.py --apply. Then `bat\00h_preflight_eleph.bat` should print
`PREFLIGHT: 7 SAME, 0 DIFF, 0 MISSING` and `HOOK present`. Set `TREE` and `GODOT` first. One Godot at a time.

## What the probe does (headless, bare: a box ground, the Elephant stand-in built from the tree's REAL collider glb, the REAL toewedge.gd and edgecaps.gd)
- HOOK: the hook line sits right after toewedge_v66's line in fps/v58/vehicle_v58.gd.
- CAPS: on: EdgeCapV68Walk with all 31 shapes, none refused; off: none.
- REFUSE (on): a 2nd stand-in with collider piece Col21 moved 1 cm: exactly the 3 entries on Col21 are refused by name, the other 28 are added.
- WALKIN: at 3 ride heights (ground 0, -0.15, +0.03), walk-ins from 8 directions to every lock pose the cloud lab found (about 100 per height).
- ENDS: the same walk-ins at 224 spots per ride height off the 8 open track ends (standing and crouched).
- ROUTES (ground 0): 14 routes standing and crouched (ramp, bay, platform, both stairs, bay sides, lanes, a graze along each track row, a loop).
- LOCKED = a stopped body that is dead in 6 or more of 8 directions (moved under 5 cm in 0.5 s).

## Rows
Env (both rows, headless, `--fixed-fps 60`): `PT_REAL=1`, `REACH_UNSTICK_V61=on`, `REACH_UNSTICKDEPTH_V68=on`, `REACH_TOEWEDGE_V66=on`.

| # | .bat | what | env on top | expected (green) | red / control | log line |
|---|---|---|---|---|---|---|
| 36h | 36h_eleph_bare_on | fix on | `REACH_EDGECAPS_V68=on` | `ELEDGE68: PASS (edgecaps_v68 on, mode bare) HOOK present, CAPS 31/31, REFUSE ok, WALKIN LOCKED +0.00: 0, -0.15: 0, +0.03: 0, ENDS LOCKED +0.00: 0, -0.15: 0, +0.03: 0, ROUTES standing 13 of 14, crouched 13 of 14 (LOCKED 0, stopped on drawn geometry 2), unstick set-downs 0 (track-end walk-ins: 2, a finding)` | row 37h | `ELEDGE68` |
| 37h | 37h_eleph_bare_red_off | 36h's red: fix off (the game today) | `REACH_EDGECAPS_V68=off` | (this is the red) `ELEDGE68: FAIL (edgecaps_v68 off, mode bare) HOOK present, CAPS 0/31, REFUSE n/a (switch off), WALKIN LOCKED +0.00: 77, -0.15: 95, +0.03: 85, ENDS LOCKED +0.00: 12, -0.15: 1, +0.03: 10, ROUTES standing 11 of 14, crouched 12 of 14 (LOCKED 1, ...)` | | same |

- Timeouts 1500 s (cloud: 36h 227-264 s, 37h about 490 s).
- `ROUTES 13 of 14` is green: the 14th route (bay -> onto the platform) stops at the platform's 0.11 m riser (no step-up) and can still move.
  It prints as a finding, at both heights, fix on and off.
- **Read the `ELEDGE68:` verdict line.** The `UNSTICK ELEDGE68:` line above it comes from ptick.gd (shared with the E2 probe) and says FAIL in a
  green row too: it counts every set-down, the track-end walk-ins' included, and the pinch gauge (ticks a body is stalled and overlapping by more
  than 5 mm; stricter than unstick, not in this verdict). Cloud: on 2 set-downs + 7,002 pinch ticks, almost all in the ENDS walk-ins at z -12
  (under the hull side pieces behind the rear track ends) and z +12 (the front ends); off 4 + 12,829 (at the locks). NOTES_ELEPH.md section 4.
- Set-downs at the track ends print on the ENDS line as a finding (their own V68 item), not in the verdict.

## Measured in the cloud (stub = the shipped CRLF files in a fresh copy; cloud/README.txt)
- 36h: PASS. 37h: FAIL with the numbers above. Same as the working stub.
- Each v3 fix's own red (fix on, that fix's entries taken out of the data file): CHECKS.txt 3.
- The E2 probe (row 31c) with this edgecaps.gd: PASS (WALK 108/108, 23 of 23 routes both heights, LOCK 0 of 29, SWEEP 0 of 964).
- **Guessed for the game:** the counts in the full game tree (the stand-in builds the hull pieces as _build_colliders does, from the same glb).
  The desert is not tested.
