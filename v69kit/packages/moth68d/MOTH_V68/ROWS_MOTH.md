# MOTH_V68 rows (Claude2, 9 Dec 2026)

Fiction: a video game. Apply first (APPLY_MOTH.md). Bats in `bat\`, logs land in `logs\` (batch_summary.txt). One Godot at a time. Desert rows: `-Windowed`, the gauge applies the `v66_desert_play_medium` env itself, plus `REACH_DESERTRIM_V67=on`. `DRYRUN=1` prints the command lines only. `mo19_run_all.bat` runs mo00-mo14 (about 60-90 min, 11 desert loads; `SKIP_DIVE=1` leaves out mo10/mo11).

The PC rows are the desert. The cloud lab column is the same gauge on a flat ground (`--lab`), same tree, measured today (cloud\logs). The desert was NOT run in the cloud (no height map there).

| row | what | expect on the PC | cloud lab (same switches) |
|---|---|---|---|
| (before) | r19 in the cloud: all 4 MOTH switches off = MOTH_IN data | n/a | r19 FAIL: FLIGHT at takeoff (crawl at 1.9 m), drop40 30.6 g / 23.7 g = the 7 Dec "28 g" |
| mo00_preflight | read only: tree files, the 4 game files MASTER/MOTH/OTHER, needed files | before apply: 4 MASTER; after: all SAME, 4 MOTH | n/a |
| mo01_desert_on | GATE: Moth, all 4 switches on by env, 60 + 30 Hz, arms hover / zspeed (from 80 m) / z0 / drop40 | MOTHFLY: PASS (8 bars) | r20 PASS: hover 0.01 m lost, 17.6-18.6 m/s; zspeed over stall 0.50 s, climbing 2.42/2.47 s, 74.1/75.8 m lost; z0 0.97/0.98 g; drop40 1.00 g, 38 m in 3.47 s |
| mo02_desert_data | GATE: no switch env (data ON) | PASS, as mo01 | r21 PASS, same numbers |
| mo03_red_nohandover_off | RED banshee_nohandover_v68 off | FAIL hover/zspeed/z0 (FLIGHT at takeoff, crawls) | r22 FAIL: not in HOVER, 0.5-1.0 m/s at 1.9 m |
| mo04_red_nodouble_off | RED jetstall_nodouble_v68 off | FAIL z0 + drop40 (tens of g) | r23 FAIL: drop40 13.6 g peak, 38.6 m in 1.57 s |
| mo05_red_onegee_off | RED jetstall_onegee_v68 off | FAIL z0 + drop40 (about 1.33 g) | r24 FAIL: 1.33 g peak (60 + 30 Hz) |
| mo06_red_craftstall_off | RED jetstall_craftstall_v68 off | FAIL zspeed (stall 180 in the desert: never over it) | r25 FAIL: stall 146 never reached, 85 m lost, not climbing |
| mo07_jetstall_off | same tree, jetstall_v66 off (old floor, no stall) | MOTHFLY: PASS (4 bars; z0 + drop40 REPORT) | r26 PASS: zspeed 58.5/60.7 m lost; drop40 REPORT (the floor flies it) |
| mo08_jets_drop40 | GATE game-wide: drop40 for Moth, Sabre, Seraph, Longsword | PASS (about 1.0 g each) | r27 PASS (space Moth instead of the Moth): all 1.00 g peak; long jets stop nose-down with the centre 14-29 m up |
| mo09_jets_drop40_red_nodouble_off | RED for mo08 | FAIL | r28 FAIL: 10-25 g peak (all 8 bars) |
| mo10_dive_on | 7 Dec master gauge_dive.gd (gravity along the path per second, Moth/Sabre/Seraph, 60 + 30 Hz), all switches on | JSDIVE PASS | not run (desert only) |
| mo11_dive_red_nodouble_off | RED for mo10 | JSDIVE FAIL | not run |
| mo12_names_on | GATE names probe | MOTHNAMES: PASS (strings 8/8, scene 0 show Banshee) | n10 PASS |
| mo13_names_red_off | RED REACH_NAMES_V1=off | FAIL (0/8) | n11 FAIL |
| mo14_names_red_putback | RED master names_v1.json in for one row (changes the tree, restores it, checks the sha) | FAIL (3 SPACE_BANSHEE leaks) + "RESTORED sha ok" | n12 FAIL, 3 leaks |

Also: `mo90_apply.bat` (copies tree\ in), `mo91_putback.bat` (copies the 4 master files back). Both sha-check and refuse an OTHER file.

If mo01 says "(not on the map)" for the Moth: the desert row did not place one; say so and the gauge needs the pad's id (cloud cannot see the desert's craft list).
