# PC_BATCH 2026-12-08 \ e2c: EDGECAPS_V68 e2c Trebuchet E2 rows (31c-35c replace e2b's 31b-35b)

From Claude2 (cloud thread "Stop bodies sticking on sharp edges"), 8 Dec 2026, for Claude1's 11:45Z ruling (e2c before the demo). Fiction: a video game.
Test runs only: no .bat or .ps1 here changes a file in your tree. L0 packs and ships this; the design is Claude2's.
Unzip it into `PC_BATCH_2026-12-08\e2c\`. It has its own `bat\` and `tree\`, and it writes its own `logs\` (e2c\logs).

## Before the rows
APPLY_E2c.md: e2 and e2b folded, then copy e2c's 2 tree files over e2b's. Then `bat\00d_preflight_e2c.bat` should print `2 SAME`. Set `TREE` and `GODOT` first.

## What the probe does now
Everything e2b's probe did, plus three verdict zones and aimed walks into them (NOTES_E2c.md section 4):
- **gap:** the +x console/wall pocket (now filled).
- **slab:** the -x bulkhead under the cockpit floor slab's corner (now capped).
- **cockpit:** past the door, the aisle and the seats (now capped).

SWEEP has 964 walks in bare mode, and the lite desert sweep uses the first start of each. The SWEEP line counts locks per zone as `(wedge a, gap b, slab c, cockpit d)`. A lock in any of the four zones fails the row.

## Rows
Env for 31c-33c (headless, `--fixed-fps 60`, bare mode): `PT_REAL=1`, `REACH_UNSTICK_V61=on`, `REACH_UNSTICKDEPTH_V68=on`, `REACH_CRAFTW1_V66=on`, `REACH_CRAFTW1_ROSTER_V66=on`, `REACH_CRAFTW1_WALK_V66=on`, `REACH_VULFIX_V66=off`, `REACH_VULENGINES_V66=off`.
Env for 34c-35c (desert, windowed 1280x720, TESTS menu row `v66_desert_play_medium` env first): `REACH_DESERTRIM_V67=on` (Rim ON), `REACH_UNSTICK_V61=on`, `REACH_UNSTICKDEPTH_V68=on`, the 3 craftw1 switches, `%E2BIND%` (default `REACH_FFX02_TREBUCHET_E2_V66=on`).

| # | .bat | what | env on top | expected (green) | red / control | log line |
|---|---|---|---|---|---|---|
| 31c | 31c_e2c_bare_on | fix on: walk floor, 23 routes standing + crouched, 29 lock walks, SWEEP 964, refusal check, set-downs | `REACH_EDGECAPS_V68=on` | `E2EDGE68: PASS (edgecaps_v68 on, mode bare) WALK 108/108, ROUTES standing 23 of 23 crouched 23 of 23 (DOOR ... 2 of 2 ...), LOCK 0 of 29 walks, SWEEP 0 of 964 walks (outside the verdict zones: LOCK 0, SWEEP 0), REFUSE ok, unstick set-downs 0` | row 32c | `^E2EDGE68` |
| 32c | 32c_e2c_bare_red_off | 31c's red: fix off (the game today) | `REACH_EDGECAPS_V68=off` | (this is the red) `E2EDGE68: FAIL (edgecaps_v68 off, mode bare) WALK 71/108, ROUTES standing 20 of 23 ...`, LOCK and SWEEP locks > 0 | | same |
| 33c | 33c_e2c_bare_on_yaw45 | 31c with the craft turned 45 deg and moved | `REACH_EDGECAPS_V68=on`, `yaw=45` | the same PASS as 31c | cloud caps-off at 45 deg: FAIL | same |
| 34c | 34c_e2c_desert_on | 31c in the real desert (Rim on): real player, real parked Vulture; lite sweep | `REACH_EDGECAPS_V68=on` | `E2EDGE68: PASS (edgecaps_v68 on, mode desert) WALK 108/108, ROUTES 23/23 both, LOCK 0 ..., SWEEP 0 of ... walks ...` | row 35c | same |
| 35c | 35c_e2c_desert_red_off | 34c's red | `REACH_EDGECAPS_V68=off` | (red) FAIL: WALK 71/108, door routes standing 0 of 2, LOCK > 0 | | same |

- Timeouts: 31c-33c 900 s (cloud: 50-190 s each with the 964-walk sweep). 34c/35c 2400 s (e2's row 34 took 356 s on the PC; **guessed** 7-9 min with the lite sweep).
- `E2EDGE68: VOID no Vulture with a walk floor` = the craftw1 switches are off, or no Vulture in the desert. `VOID the Vulture's collision file is not the Trebuchet E2's` = E2BIND is off.
- The red rows' SWEEP counts change with heading (contact order). They FAIL on WALK and the door routes at every heading, whatever the sweep finds.

## Measured in the cloud (stub project = e2b's stub with the e2c files; cloud/README.txt)
- Bare, fix on, 48 craft headings (0, 7.5, ... 352.5): **PASS at 48 of 48**. At every heading: WALK 108/108, routes 23 of 23 both heights, LOCK 0 of 29, SWEEP 0 of 964 in all four zones, nothing outside them, set-downs 0.
- Bare, fix off, 12 headings: FAIL at 12 of 12. Summed over the 12: WALK 71, routes standing 20 of 23, 92 LOCK walks locked, SWEEP locks wedge 375, gap 34, slab 27, cockpit 14.
- Each fix's own red (fix on, that one fix taken out; NOTES_E2c.md section 1):
  - no gap fill: FAIL 8 of 12.
  - no slab cylinder: FAIL 4 of 12.
  - no seat cylinders: FAIL 12 of 12.
  - no seat-recess fill: a cockpit lock at 67.5 deg.
  - no ramp-top corners: FAIL 2 of 48.
  - e2b's file with this probe: FAIL 12 of 12 (gap 13, slab 4, cockpit 26).
- The walk test (cloud_tests/e2walk.gd on the lab with the e2c file; 23 routes + 8,032 fan walks, real unstick):
  - Every route walked both heights.
  - 0 locked: standing 0 of 3,984, crouched 0 of 4,048. e2b's lab had 1 crouched lock, at the console/wall gap.
  - Set-downs 3: the known ramp-side ones, their own V68 item.
- The shipped CRLF tree files in a fresh stub:
  - on: PASS at yaw 0 and 45 (WALK 108/108, LOCK 0, SWEEP 0 of 964).
  - off: FAIL at yaw 0 (WALK 71/108, routes standing 20 of 23, LOCK 8 of 29, SWEEP 44 of 888) and at 45 (routes 19 of 23, LOCK 4, SWEEP 33 of 888).
- The desert path in the stub (a stand-in at (37.5, 3.2, -21.4) turned 31 deg):
  - on: PASS (SWEEP 0 of 248).
  - off: FAIL (WALK 71/108, routes standing 20 of 23, LOCK 7 of 29). Its lite sweep found 0 locks at that heading, so in the desert the red fails on WALK, the door routes and LOCK. The bare rows are the sweep's own red.
- **Guessed for the game:** the desert rows' counts.
