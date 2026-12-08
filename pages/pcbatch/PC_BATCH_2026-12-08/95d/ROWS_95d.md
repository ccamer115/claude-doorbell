# PC_BATCH 2026-12-08 \ 95d: EDGECAPS_V68 95d rows (unstickdepth_v68)

From Claude2 (cloud thread "Stop bodies sticking on sharp edges"), 8 Dec 2026. Fiction: a video game. Test runs only: no .bat or .ps1 here changes a file in your tree.
Unzip this into `PC_BATCH_2026-12-08\95d\`. It has its own `bat\`, `tree\`, `patches\` and writes its own `logs\` (95d\logs).

## What 95d is
- **Caps:** the 95c caps, unchanged. `tree\data\v68\edgecaps\pelsite95.json` is the same file as 95c (sha 07ad3eaa).
- **New:** `unstickdepth_v68`, a fix in `fps/v61/veh/unstick.gd` (Claude1 review 6234405703, option A). The V61 unstick tested "inside a wall" with a margin-0 overlap test. Godot leaves a capsule that pushes into a wall overlapping it by under 5 mm, so a player leaning on a wall was set down 5 cm.
  - With the switch on, an overlap of at most 5 mm (TOUCH) is a touch, not "inside".
  - A real pin (deeper) is still set down.
  - Red / put-back: `REACH_UNSTICKDEPTH_V68=off`.
- **Gauge controls:** `unstick.gd` gets one more, `depth_control_off`, next to its existing `control_off`. `rescue_r7.gd` uses both.

## How to use it
Same as the main batch:
1. Set `TREE` and `GODOT`.
2. Run `bat\00d_preflight.bat`. Expect `fps/v61/veh/unstick.gd` DIFF or MISSING against an unfolded tree (it is the change), and the two `tests/v68/unstick/*.gd` MISSING. Copy all three in.
3. Run the rows one at a time, or `bat\99d_run_95d.bat` (10 min cooldown between rows; `set DRYRUN=1` prints only).

You do not need to edit `data/v61/veh.json` for the rows, because every row sets `REACH_UNSTICKDEPTH_V68` itself.

`bat\run_row.ps1` is the main batch's runner plus one option: `-Extra`, which adds engine args before `--script` (rows 18-19 use `--fixed-fps 60`, as `tools/fix_veh/probe_frozen.gd` did).

## Rows
- **Desert rows** (01d, 02d, 16, 17, 20, 21): windowed 1280x720. The probe applies the TESTS menu row `v66_desert_play_medium` env under the row env. They need about 7.2 GB of free RAM.
- **#95 switches** (01d, 02d, 16, 17): `REACH_PELSITE_V66`, `REACH_PELSITE_WALK56_V66`, `REACH_PELSITE_WRECK95_V66` and `REACH_PELSITE_REAR95_V68`, all `on`.
- **Firebase Anvil env** (20, 21): `REACH_ANVIL_SURVONLY=off`, `REACH_ANVIL_LAYOUT_V66=on`, `REACH_ANVILCOLL_V66=on`.

| # | .bat | what | how it runs (env / command) | expected (green) | red / control | log line to read |
|---|---|---|---|---|---|---|
| 01d | 01d_rear95_on | #95 crouched walks, 95d (replaces held row 01) | windowed `--script res://tests/v68wreck/probe_rear95.gd`; #95 switches + `REACH_EDGECAPS_V68=on` + `REACH_UNSTICKDEPTH_V68=on`; dump `user://edgecaps_95_on.json` | all 5 walks reach the bay; no `REAR95-OUT` TRAPPED; `EDGECAPS_V68 pelsite95: 4 caps added` | row 02d | `REAR95-WALK: N of 5`, `REAR95-OUT`, `EDGECAPS_V68` |
| 02d | 02d_rear95_off | 01d red: caps off | as 01d with `REACH_EDGECAPS_V68=off` | (this is the red) | 3-4 of 5, no caps line | same as 01d |
| 16 | 16_rear95_stand_on | **#95 standing walks, game set-downs** (in-game twin of the cloud WALK95 gauge) | windowed `--script res://tests/v68/unstick/fbwalk.gd -- --route=rear95`; #95 switches + caps on + `REACH_UNSTICKDEPTH_V68=on`. 10 standing lines (hull x -2.25..+0.5) from hull z -19 along +z for 9 s, then back out for 6 s | `UNSTICKWALK: set-downs 0` | row 17 | `UNSTICKWALK:` and any `UNSTICKWALK setdown at` |
| 17 | 17_rear95_stand_red_off | 16 red: V61's test | as 16 with `REACH_UNSTICKDEPTH_V68=off` | (this is the red) | set-downs > 0 (the 95c finding) | same as 16 |
| 18 | 18_rescue_on | **The real rescue still works**: HUNT-A1's two r7 frozen spots + a vehicle put onto the player | headless `--fixed-fps 60 --script res://tests/v68/unstick/rescue_r7.gd -- --scenario=merge02_reach`; `REACH_UNSTICK_V61=on`, `REACH_UNSTICKDEPTH_V68=on`. Every case runs 3 arms in one run: none (unstick off), v61 (old test), v68 | `UNSTICKRESCUE: PASS`. Each pinned R7 spot shows `PINNED ... v68 freed >=3/4 set-downs >0 -> RESCUED`. The DEEP SIDE and LID lines end `OK (v68 >= v61)` | row 19 | `UNSTICKRESCUE` |
| 19 | 19_rescue_red_unstickoff | 18 red: no unstick at all | as 18 with `REACH_UNSTICK_V61=off` | (this is the red) | `UNSTICKRESCUE: FAIL`: the pinned spots stay pinned | `UNSTICKRESCUE` |
| 20 | 20_fbwalk_on | **Game-wide count: a normal 2-minute Firebase walk** | windowed `--script res://tests/v68/unstick/fbwalk.gd`; Anvil env + `REACH_UNSTICKDEPTH_V68=on`. The player walks with W from the Anvil start to each of the 10 buildings in turn, leans 2 s on whatever wall stops it, every 3rd leg crouched, 120 s | `UNSTICKWALK: set-downs N ...` with N far lower than row 21 (ideally 0); `touch_skips` = the stops left alone | row 21 | `UNSTICKWALK:`, `UNSTICKWALK setdown at` |
| 21 | 21_fbwalk_red_off | 20 red: V61's test | as 20 with `REACH_UNSTICKDEPTH_V68=off` | (this is the red) | set-downs M, with M > N | same as 20 |

Timeouts are 900 s for every row.

## Reading 18 / 19
- **VOID:** `UNSTICKRESCUE: VOID` means neither r7 spot starts more than 5 mm deep, or neither stays put with unstick off. The r7 hangar has changed since V61, so the replay proves nothing. That is not a regression; report it as VOID.
- **Setup failure:** a missing `merge02_reach` scenario or `tools/realinput` shows as `UNSTICKRESCUE: FAIL setup`.
- **DEEP LID:** a Warthog set down on top of the player. In the cloud lab the old unstick never freed this either: the player is pressed into the floor and unstick's level ring search finds no free spot. In the lab 11 of 12 poses stayed pinned in all three arms alike. 95d does not change that, so the row checks only that v68 frees at least as many headings as v61.

## Measured in the cloud (the real `fps/v61/veh/unstick.gd`, rebuilt #95 collision, 95c caps)
| run | switch on (95d) | switch off (V61 test, the red) |
|---|---|---|
| WALK95 standing, 63 lines | 0 set-downs; 33 of 63 lines in (the rest blocked under the hinge and bay mouth: crouch) | 84 set-downs; 53 of 63 in (20 carried in by 5 cm hops) |
| WALK95 crouched, 63 lines | 0; 63 of 63 in and out | 0; 63 of 63 |
| FAN95 standing / crouched, 225 walks | 0 / 0 (190 / 194 back) | 6 / 0 |
| REACH95 standing / crouched | 0 / 0 (0 traps) | 13 / 9 |
| lab: plain wall, standing, 0-38 deg floors, 3 headings | 0 | head-on only: 2 on flat, 0 at 20 deg, 1 at 30 deg, 1 at 38 deg; 20 and 45 deg headings 0 |

Guessed, not measured: the in-game counts of rows 16, 17, 20 and 21. The cloud has no desert game.
