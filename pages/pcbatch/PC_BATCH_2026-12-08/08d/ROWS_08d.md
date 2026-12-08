# PC_BATCH 2026-12-08 \ 08d: EDGECAPS_V68 08d rows (decisive reds for #95 and the Anvil walk)

From Claude2 (cloud thread "Stop bodies sticking on sharp edges"), 8 Dec 2026, for Claude1 review 6237926849 (items A, B, C). Fiction: a video game.
Test runs only: no .bat or .ps1 here changes a file in your tree. L0 packs and ships this; the design is Claude2's.
Unzip it into `PC_BATCH_2026-12-08\08d\`. It has its own `bat\` and `tree\`, and it writes its own `logs\` (08d\logs).

## What changed (rows only for what changed)
- **One file:** `tree/tests/v68/unstick/fbwalk.gd` (test only, CRLF). It adds two routes, `--route=lip95` and `--route=lean`. The default walk and `--route=rear95` work as before. The one exception: a leg that ends because the 120 s walk ran out now says "walk time up" instead of "timeout".
- **New rows:** 01e/02e and 20e/21e.
- **Retired rows:** 20/21 (the old default walk). They can't tell the two arms apart.
- **Kept rows:** 01d/02d and 16/17 stay as they ran. NOTES_08d.md explains their numbers (items A and B).
- **No game file changes.** The caps (`pelsite95.json` 95c/95d and ANVIL_c) and `unstick.gd` (95d) are as approved.

## How to use it
1. Set `TREE` (the V68 fold tree that ran 95d) and `GODOT`.
2. Run `bat\00e_preflight.bat`. Expect `tests/v68/unstick/fbwalk.gd` DIFF (the 95d copy, sha 15ed0365). Copy the 08d file over it. It is a test file only.
3. Run the rows one at a time, or run `bat\99e_run_08d.bat` (10 min cooldown between rows; `set DRYRUN=1` prints only).

## Env for all rows
- **All rows** are desert rows: windowed 1280x720, Rim ON (`REACH_DESERTRIM_V67=on`), `REACH_UNSTICK_V61=on`. The probe applies the env of the TESTS menu row `v66_desert_play_medium` under the row env. Each needs about 7.2 GB of free RAM.
- **#95 switches** (01e, 02e): `REACH_PELSITE_V66`, `REACH_PELSITE_WALK56_V66`, `REACH_PELSITE_WRECK95_V66` and `REACH_PELSITE_REAR95_V68`, all `on`, plus `REACH_UNSTICKDEPTH_V68=on`.
- **Firebase Anvil env** (20e, 21e): `REACH_ANVIL_SURVONLY=off`, `REACH_ANVIL_LAYOUT_V66=on`, `REACH_ANVILCOLL_V66=on`, plus `REACH_EDGECAPS_V68=on` (the ANVIL_c caps, as in the demo). The rows differ only in `REACH_UNSTICKDEPTH_V68`.

## Rows
| # | .bat | what | how it runs | green | red | line to read |
|---|---|---|---|---|---|---|
| 01e | 01e_lip95_on | **#95 caps, decisive:** 23 crouched walks across the capped bay lip | `--script res://tests/v68/unstick/fbwalk.gd -- --route=lip95`; #95 switches + `REACH_EDGECAPS_V68=on`. Hull x -1.60..-0.50, 5 cm apart, from hull z -19 along +z. Each walk that gets in walks back out. A walk-out that stops short is side-stepped (A, then D, 0.5 s each). | `LIP95: PASS`: 0 stopped at the bay lip, 0 locked, 0 set-downs, at least 15 of 23 in. Cloud replay on the PC's 01d colliders: 20 of 23 in, 0 at the lip. | row 02e | `LIP95 line ...`, `LIP95:` |
| 02e | 02e_lip95_red_off | 01e red: caps off | as 01e with `REACH_EDGECAPS_V68=off` | (this is the red) `LIP95: FAIL`. Cloud replay on the PC's 02d colliders: 10 of 23 stopped AT THE BAY LIP, 10 in. | | same |
| 20e | 20e_lean_on | **unstickdepth_v68, decisive:** head-on leans on the Anvil's walls (replaces row 20) | `--script res://tests/v68/unstick/fbwalk.gd -- --route=lean`; Anvil env + caps on + `REACH_UNSTICKDEPTH_V68=on`. Rays find wall spots on a 6 m grid, 312 m square round the Anvil. The test picks 90 of them evenly, every 3rd crouched. At each spot the player faces the wall from 0.9 m out, stands 0.2 s, then holds W for 2 s. | `LEAN: PASS`: set-downs while leaning 0 and touch_skips > 0. Cloud, same protocol: 0 set-downs, touch_skips 109-133. | row 21e | `LEAN:`, `LEAN setdown at` |
| 21e | 21e_lean_red_off | 20e red: V61's test | as 20e with `REACH_UNSTICKDEPTH_V68=off` | (this is the red) `LEAN: FAIL`. Cloud, same protocol: 11-13 set-downs on 11 of 90 leans, touch_skips 0. | | same |

- **Run time (guessed):** about 6 min for each row, including load. The watchdog is 900 s.
- **LEAN: VOID** (fewer than 60 wall spots found) means the Anvil isn't in the run or has no collision. Check the Anvil env.
- **LIP95: VOID** means the #95 site isn't in the run. Check the #95 switches.
- **Measured vs guessed:** the cloud numbers are from Godot 4.7.2 headless runs, using the game's own collider dumps (01d/02d json for #95; the Anvil merged and ANVIL_c dumps) and the controller's tick twin (ptick.gd with the real unstick.gd). The in-game counts are guessed until the PC runs these rows.
