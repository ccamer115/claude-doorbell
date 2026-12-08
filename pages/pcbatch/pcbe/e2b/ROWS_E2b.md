# PC_BATCH 2026-12-08 \ e2b: EDGECAPS_V68 e2b Trebuchet E2 rows (31b-35b replace e2's 31-35)

From Claude2 (cloud thread "Stop bodies sticking on sharp edges"), 8 Dec 2026, for Claude1 review 6238479681 (row 34 caught a lock). Fiction: a video game.
Test runs only: no .bat or .ps1 here changes a file in your tree. L0 packs and ships this; the design is Claude2's.
Unzip it into `PC_BATCH_2026-12-08\e2b\`. It has its own `bat\` and `tree\`, and it writes its own `logs\` (e2b\logs).

## Before the rows
APPLY_E2b.md: e2 folded, then copy e2b's 2 tree files over e2's. Then `bat\00c_preflight_e2b.bat` should print `2 SAME`. Set `TREE` and `GODOT` first.

## What the probe does now
Everything e2's probe did, plus two things.
- **SWEEP:** walks into the wedge, the slot fill and the console corners. 13 headings in 7.5 deg steps: 247.5..337.5 on the +x side (292.5 included), mirrored on the -x side. Standing and crouched, 1.5 s each, from starts round the wedge's front. Every stop is probed in 8 directions, as LOCK does.
  - Bare mode: 15 starts a side, 780 walks.
  - Desert mode: 3 starts a side, 156 walks. The PC's start (0.3, 4.0, -8.9) is first.
  - The walks run 6.7 m, past the wedge. A lock in the **wedge zone** (craft frame |x| <= 1.6 m, z -11.6..-8.0 m: the stairs, the slot fill, the console corners by the stairs, the door's bay side) fails the row.
  - A lock outside the zone prints as `E2EDGE68 SWEEP outside the wedge zone (finding, not in the verdict): ...`. These are the bay corners past the console and the cockpit seats (NOTES_E2b.md, "Findings"). LOCK's 30 walks use the same zone, since some replays run on through the door into the cockpit. The verdict line counts both as `(outside the zone: LOCK n, SWEEP m)`.
- **CRAFT line:** `E2EDGE68 CRAFT: <name> at <pos>, yaw <deg>`. If a desert row finds a lock, `mode=bare yaw=<that yaw>` replays the heading headless.

## Rows
Env for 31b-33b (headless, `--fixed-fps 60`, bare mode): `PT_REAL=1`, `REACH_UNSTICK_V61=on`, `REACH_UNSTICKDEPTH_V68=on`, `REACH_CRAFTW1_V66=on`, `REACH_CRAFTW1_ROSTER_V66=on`, `REACH_CRAFTW1_WALK_V66=on`, `REACH_VULFIX_V66=off`, `REACH_VULENGINES_V66=off`.
Env for 34b-35b (desert, windowed 1280x720, TESTS menu row `v66_desert_play_medium` env first): `REACH_DESERTRIM_V67=on` (Rim ON), `REACH_UNSTICK_V61=on`, `REACH_UNSTICKDEPTH_V68=on`, the 3 craftw1 switches, `%E2BIND%` (default `REACH_FFX02_TREBUCHET_E2_V66=on`).

| # | .bat | what | env on top | expected (green) | red / control | log line |
|---|---|---|---|---|---|---|
| 31b | 31b_e2b_bare_on | fix on: walk floor, 23 routes standing + crouched, 30 lock walks, SWEEP 780, refusal check, set-downs | `REACH_EDGECAPS_V68=on` | `E2EDGE68: PASS (edgecaps_v68 on, mode bare) WALK 91/91, ROUTES standing 23 of 23 crouched 23 of 23 (DOOR ... 2 of 2 ...), LOCK 0 of 30 walks, SWEEP 0 of 780 walks (outside the zone: LOCK 0, SWEEP 0), REFUSE ok, unstick set-downs 0` | row 32b | `^E2EDGE68` |
| 32b | 32b_e2b_bare_red_off | 31b's red: fix off (the game today) | `REACH_EDGECAPS_V68=off` | (this is the red) `E2EDGE68: FAIL (edgecaps_v68 off, mode bare) WALK 71/91, ROUTES standing 20 of 23 ..., LOCK 8 of 29 walks, SWEEP 33 of 728 walks (outside the zone: LOCK 0, SWEEP 3) ...` (cloud, yaw 0) | | same |
| 33b | 33b_e2b_bare_on_yaw45 | 31b with the craft turned 45 deg and moved | `REACH_EDGECAPS_V68=on`, `yaw=45` | the same PASS as 31b (cloud: outside the zone SWEEP 1) | cloud caps-off at 45 deg: FAIL (routes standing 19 of 23, LOCK 4, SWEEP 23 of 728) | same |
| 34b | 34b_e2b_desert_on | 31b in the real desert (Rim on): real player, real parked Vulture; lite sweep (156 walks) | `REACH_EDGECAPS_V68=on` | `E2EDGE68: PASS (edgecaps_v68 on, mode desert) WALK 91/91, ROUTES 23/23 both, LOCK 0 of 30, SWEEP 0 of 156 walks ...` | row 35b | same |
| 35b | 35b_e2b_desert_red_off | 34b's red | `REACH_EDGECAPS_V68=off` | (red) FAIL: WALK 71/91, door routes standing 0 of 2, LOCK > 0 | | same |

- Timeouts: 31b-33b 900 s (cloud: 50-60 s each with the sweep; e2's rows took 9-14 s on the PC). 34b/35b 2400 s (e2's row 34 took 356 s on the PC; the lite sweep adds about 156 x 2.5 s of game time, **guessed** 6-7 min).
- `E2EDGE68: VOID no Vulture with a walk floor` = the craftw1 switches are off, or no Vulture in the desert. `VOID the Vulture's collision file is not the Trebuchet E2's` = E2BIND is off.
- 32b and 35b's SWEEP counts change with heading (contact order). They FAIL on WALK and the door routes at every heading, whatever the sweep finds.

## Measured in the cloud (stub project = e2's stub with the e2b files; cloud/README.txt)
- Bare, fix on, 48 craft headings (0, 7.5, ... 352.5): **PASS at 48 of 48**. LOCK 0 and SWEEP 0 of 780 in the wedge zone at every heading, routes 23 of 23 both heights, set-downs 0. At 352.5 one LOCK replay ran on through the door into the cockpit and locked at a side seat. That is a finding outside the zone. The run used the probe one step before the shipped one, which also sorts LOCK walks by zone; re-run with the shipped probe it PASSes.
- Bare, fix off, 12 headings (0, 30, ... 330): FAIL at 12 of 12. SWEEP 24-38 wedge-zone locks of 728-754 walks per heading, LOCK 6-9 of 29, routes standing 20 of 23.
- e2's file with the new probe, 48 headings: wedge-zone locks at **8 of 48** headings. These are 8 stops at the PC's spot (1.25, 4.0, -10.5) and 1 at (0.35, 4.95, -10.84). So the sweep sees the lock that e2's 24 headings missed.
- The shipped CRLF tree files in a fresh stub:
  - on: PASS at yaw 0 and 45 (WALK 91/91, LOCK 0, SWEEP 0 of 780).
  - off: FAIL at yaw 0 (WALK 71/91, routes standing 20 of 23, LOCK 8 of 29, SWEEP 33 of 728) and at 45 (routes 19 of 23, LOCK 4, SWEEP 23).
- The desert path in the stub (a stand-in at (37.5, 3.2, -21.4) turned 31 deg):
  - on: PASS (SWEEP 0 of 156).
  - off: FAIL (WALK 71/91, routes standing 20 of 23, LOCK 7 of 29). Its lite sweep found 0 locks at that heading, so in the desert the red fails on WALK, the door routes and LOCK. The bare rows are the sweep's own red.
- The walk test (cloud_tests/e2walk.gd on the lab with the e2b file; routes + 8,032 fan walks, real unstick):
  - Every route walked end to end.
  - Standing: 0 locked of 3,984 walks.
  - Crouched: 1 locked of 4,048, at (2.61, 4.0, -10.78). That is the +x console-to-wall gap, a finding outside the zone.
  - Set-downs 3: the known ramp-side ones (own V68 item); e2 had 3.
- **Guessed for the game:** the desert rows' counts. Contact order in the full game differs, which is how the PC found a lock the cloud's 24 headings missed.
