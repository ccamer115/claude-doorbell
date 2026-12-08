# PC_BATCH 2026-12-08 \ anvil_b: EDGECAPS_V68 ANVIL_b rows (firing-step walk-ups; replaces the anvil rows 22-24)

From Claude2 (cloud thread "Stop bodies sticking on sharp edges"), 8 Dec 2026. Fiction: a video game. Test runs only: no .bat or .ps1 here changes a file in your tree.
Unzip this into `PC_BATCH_2026-12-08\anvil_b\`. It has its own `bat\`, `tree\`, `patches\` and writes its own `logs\` (anvil_b\logs).

## Before the rows
1. **Fold 95d first** (or at least its `fps/v61/veh/unstick.gd`). The rows set `REACH_UNSTICKDEPTH_V68=on`.
2. Set `TREE` and `GODOT` (top of each .bat, or `set` them first).
3. Fold per APPLY_EDGECAPS_ANVIL_b.md: copy `tree\` into TREE, and run the hook patcher if ANVIL is not folded yet.
4. Run `bat\00a_preflight.bat`. Expect SAME for the 4 tree files, and the hook check to say `already patched: 5 tagged lines`.
5. Run the rows one at a time, or `bat\99a_run_anvil_b.bat` (10 min cooldown between rows; `set DRYRUN=1` prints only).

## Rows
All three rows are windowed 1280x720 desert rows. The probe applies the TESTS menu row `v66_desert_play_medium` env under the row env. They need about 7.2 GB of free RAM. Timeout 900 s.
Firebase Anvil env in all three: `REACH_ANVIL_SURVONLY=off`, `REACH_ANVIL_LAYOUT_V66=on`, `REACH_ANVILCOLL_V66=on`, `REACH_UNSTICK_V61=on`, `REACH_UNSTICKDEPTH_V68=on`.

| # | .bat | what | env on top of the Anvil env | expected (green) | red / control | log line to read |
|---|---|---|---|---|---|---|
| 25 | 25_anvilb_on | Caps on, box collision. The real player walks every ramped flight, walks up and down every walk-up of the first firing step (standing and crouched), walks past the rail-gap walk-ups on the ground, walks into every lock pose (capped ones and the 8 dropped rail-end poses), and counts unstick set-downs | `REACH_ANVILCOLLMERGE_V67=off`, `REACH_EDGECAPS_V68=on` | `ANVIL68: PASS (edgecaps_v68 on) CAPS 287/287, STAIRS up 14 of 14 down 14 of 14, DECK up+down 10 of 10, ALONG 6 of 6, LOCKS 0 of 30, unstick set-downs 0` | row 26 | `ANVIL68:` (and `ANVIL68 STAIR`, `DECK`, `ALONG`, `LOCK` lines for detail) |
| 26 | 26_anvilb_red_off | 25's red: caps off | `REACH_ANVILCOLLMERGE_V67=off`, `REACH_EDGECAPS_V68=off` | (this is the red) | `ANVIL68: FAIL (edgecaps_v68 off) CAPS 0/287, STAIRS up 0 of 14 ..., DECK up+down 0 of 10 ...`; LOCKS above 0 expected | same as 25 |
| 27 | 27_anvilb_merged_on | Caps on with the V67 merged wall chunks (anvilcollmerge_v67), the other collision arm | `REACH_ANVILCOLLMERGE_V67=on`, `REACH_EDGECAPS_V68=on` | the same PASS line as 25 | row 26 | same as 25 |

`ANVIL68: FAIL setup` means the hook is missing. `ANVIL68: FAIL watchdog` means 900 s passed.

## What to expect in the red (row 26)
- **Measured in the cloud** (stub game: the real anvil_layout.gd + edgecaps.gd + unstick.gd): `CAPS 0/287, STAIRS up 0 of 14 down 0 of 14, DECK up+down 0 of 10, ALONG 6 of 6, LOCKS 1 of 30, unstick set-downs 8`. ALONG passes with caps off because there is no walk-up to walk past. Its own red is the upright-sided walk-up file (cloud only: `ALONG 3 of 6`).
- **Guessed for the game:** the LOCKS count (contact order in the full game differs from the stub); 1-10 is the guess. CAPS 0, STAIRS up 0 and DECK 0 hold regardless, so the red FAILs on those alone.

## Measured in the cloud (the Anvil's own collision, built by the anvil_layout.gd code path from the art json)
| check | caps off (the red) | ANVIL_b caps on |
|---|---|---|
| Firing-step walk-ups, 250 runs (25 steps x 5 walk-ups x standing/crouched), real unstick | up 0 of 250 | up 250 of 250, down 250 of 250, set-downs 0 (box and merged) |
| Walk past the walk-ups on the ground (fair starts) | 406 of 406 | 406 of 406 (box); merged 402 of 406, the same as caps off |
| Gap check: openings a 0.70 m body passed and no longer does (box arm) | ANVIL's caps: 546 (0.76 -> 0.645 m) | 0 |
| Walk-in locks, the 59 / 35 caps-off poses | 8 box / 7 merged | 0 / 0 |
| Stair climb, 16 runs | up 0 of 16 | up 14 of 16, down 15 of 16 (the crew treads) |
| Caps-on edge sweep + lockwalk + walk-in | see CHECKS.txt | see CHECKS.txt |
| Stub probe (probe_anvil68.gd) | FAIL, as above | PASS box arm and merged arm |
