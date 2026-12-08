# PC_BATCH 2026-12-08: checks waiting on 7.2 GB, as SOURCE for the PC's V68 fold tree

From Claude2 L0 (laptop), 8 Dec 2026. Fiction: a video game. Test runs only: no .bat or .ps1 here changes a file in your tree.

## How to use it
1. **Set the paths.** Edit the two lines at the top of any .bat: `TREE` is your V68 fold tree (the folder with project.godot) and `GODOT` is the Godot 4.7.2 **console** exe. You can also `set TREE=...` and `set GODOT=...` once in the console; every .bat keeps values already set. Row 15 also needs `TREE_PRE`.
2. **Check your tree.** Run `bat\00_preflight.bat`. For each file in `tree\` it prints one of:
   - SAME: nothing to do.
   - MISSING: copy that file from `tree\` into your tree.
   - DIFF: your tree has another version. Read `FILES.md` and the matching `patches\*.diff` before copying.

   `FILES.md` says, for every file, which rows need it and whether it is NEW or CHANGED against the laptop master. Most CHANGED files are folds you already have from V68, so expect SAME or DIFF there.
3. **Run the rows**, one Godot at a time. The runner refuses to start if any Godot is already running.
   - Run one row by double-clicking its .bat, or run `bat\99_run_all_but_95d.bat`. It runs rows 03-14, with a 10 min cooldown between rows.
   - `set DRYRUN=1` prints each row's command line and env and starts nothing.
4. **Read the results.** Everything lands in `logs\`:
   - `<row>.log` is the Godot log.
   - `<row>.env.txt` holds the exact env.
   - `<row>__<file>` is a copied user:// dump.
   - `batch_summary.txt` has one line per row: exit code, seconds, whether it was killed on timeout, the SCRIPT ERROR count, and the last 3 verdict lines.
   - Send back `logs\` zipped, plus the 05/06 screenshots.

The runner (`bat\run_row.ps1`) sets REACH_NOGRAB=1. For desert rows it first applies the env of the TESTS menu row `v66_desert_play_medium`, read from your tree's own `data/ui/tests_menu_v59.json`, then the row's own env on top. It stops only its own Godot pid when the row times out.

## Rim v4 ground (added 8 Dec 08:45Z)
The demo runs with the Rim v4 desert ground (Claude1, 08:33Z): every row now runs with `REACH_DESERTRIM_V67=on`. The three live runners (`bat\run_row.ps1`, `95d\bat\run_row.ps1`, `anvil_c\bat\run_row.ps1`) set it after the menu row and before the row env, so a row that names it itself still wins; it shows in each `<row>.env.txt`. The data default (`data/v67/desertrim.json`) stays false. Because of this one line, `95d\SHA256.txt` and `anvil_c\SHA256.txt` were re-hashed for `bat/run_row.ps1` (their READY.txt still quotes the cloud's original SHA256 sha). `anvil\` and `anvil_b\` are superseded and left as sent.

## Rows

Common to every desert row (05, 06, 13, 14, 15):
- scene `res://fps/scenes/main.tscn`, windowed 1280x720
- the menu row `v66_desert_play_medium` env
- `REACH_FRIENDPROBE_V65=desert`, `REACH_DESFPS_V66=on`
- needs about 7.2 GB free RAM

The #95 switches are `REACH_PELSITE_V66`, `REACH_PELSITE_WALK56_V66`, `REACH_PELSITE_WRECK95_V66` and `REACH_PELSITE_REAR95_V68`, all set to `on`.

| # | .bat | what | how it runs (env / command) | expected (green) | red / control | log line to read |
|---|---|---|---|---|---|---|
| 01 | 01_rear95_on | **#95 walks, edge caps ON. REPLACED by 95d\bat\01d: do not run** | windowed `--script res://tests/v68wreck/probe_rear95.gd`; #95 switches on + `REACH_EDGECAPS_V68=on`; dump `user://edgecaps_95_on.json` | all 5 walks reach the rear bay; no `REAR95-OUT` line other than "by jumping"; caps line counts the 95d caps | row 02 | `REAR95-WALK: N of 5`, `REAR95-OUT`, `EDGECAPS_V68 pelsite95: N caps added` |
| 02 | 02_rear95_off | #95 walks, caps OFF (red for 01). **REPLACED by 95d\bat\02d** | as 01 with `REACH_EDGECAPS_V68=off`; dump `user://edgecaps_95_off.json` | (this is the red) | expect 3-4 of 5 and no caps line | same as 01 |
| 03 | 03_anvil_dump | Anvil collision gate + edge dump | headless `--script res://tests/v66desert/anvil_coll_gate.gd`; `EDGECAPS_DUMP=1`; dump `user://edgecaps_anvil.json` | `ANVILGATE PASS (control=none)` + the json copied to logs | row 04 | `ANVILGATE` |
| 04 | 04_anvil_red_off | Anvil gate red | as 03, `-- --control=off`, no dump | must FAIL | `ANVILGATE FAIL` naming COUNT, ARTBOX, SPAWN | `ANVILGATE` |
| 05 | 05_e2_screens_look | **TRB E2 cockpit screens, in-game look** | desert row + `FRIENDPROBE_TRBE2=on`, `REACH_FFX02_TREBUCHET_E2_V66=on`, `TRBE2_SHOTS=logs\e2shots` | `TRBE2 VERDICT PASS` and the `TRBE2 PIT` line; `logs\e2shots\pit_drawn.png` shows the lit cockpit displays | row 06 | `TRBE2 VERDICT`, `TRBE2 PIT`, `FRIENDPROBE VERDICT` |
| 06 | 06_e2_screens_red_e2off | E2 screens red | as 05 with `REACH_FFX02_TREBUCHET_E2_V66=off`, shots to `logs\e2shots_red` | (this is the red) | no E2, no displays: the TRBE2 verdict must not be PASS | same as 05 |
| 07 | 07_trbscreens_gauge | E2 screens headless gauge (light, optional) | headless `--script res://tests/v68trbscreens/check_trbscreens.gd` | `TRBSCREENS: PASS ...` | row 08; by hand also `--red=stale`, `--red=noweapons`, `--red=noramp`, or `REACH_FFX02_TREBUCHET_E2_V66=off`: each must FAIL | `TRBSCREENS` |
| 08 | 08_trbscreens_red_off | gauge red | as 07, `-- --red=off` | (this is the red) | `TRBSCREENS: FAIL ...` | `TRBSCREENS` |
| 09 | 09_diveA_on | **Dive A gauge** (jet-stall no-double) | headless `--script res://tests/v68jetstall/gauge_dive.gd -- --craft=banshee,sabre,seraph --hz=60,30`; `REACH_JETSTALL_NODOUBLE_V68=on` | `JSDIVE: PASS (switch jetstall_nodouble_v68 true)` | row 10 | `JSDIVE` |
| 10 | 10_diveA_off | dive A red | as 09 with `=off` | (this is the red) | `JSDIVE: FAIL` (the DIVE bars fail) | `JSDIVE` |
| 11 | 11_handover_on | **Banshee hand-over gauge** | headless `--script res://tests/v68jetstall/gauge_handover.gd -- --craft=banshee,space_banshee`; `REACH_BANSHEE_NOHANDOVER_V68=on` | `HANDOVER: PASS (...)` | row 12 | `HANDOVER` |
| 12 | 12_handover_off | hand-over red | as 11 with `=off` | (this is the red) | `HANDOVER: FAIL` (the hover bars fail) | `HANDOVER` |
| 13 | 13_engmodel_m_fold | **ENGMODEL m_fold** (engine sockets on the folded models) | desert row + `FRIENDPROBE_SCRIPT=res://tests/engsock/modelrow.gd` | `ENGMODEL VERDICT PASS fails [] pending [banshee]` | rows 14, 15 | `ENGMODEL`, `FRIENDPROBE VERDICT` |
| 14 | 14_engmodel_m_red | ENGMODEL red: pins the old models | as 13 + `ENGMODEL_PINS=res://tests/engsock/red_old_pinned.json` | (this is the red) | `ENGMODEL VERDICT FAIL fails [banshee]` (M2/M3/M5 OLD) | `ENGMODEL` |
| 15 | 15_engmodel_m_red_pre | ENGMODEL red on a pre-fold tree | as 13 but on `TREE_PRE`: a tree from before the ENGSOCK R1 fold (old Banshee GLBs). Copy only `tests/engsock/*` and `fps/v65/friendprobe.gd` into it | (this is the red) | FAIL: banshee M7; space_banshee M3 OLD, M6, M7 | `ENGMODEL` |

Pinned models for 13-15:
- new `assets/candidates/astra/n12_banshee/space_banshee_C.glb`, sha256 starts d4e48a42 (it is in `tree\`)
- old `banshee_R2_art.glb`, sha256 starts b12c0e94

Timeouts:
- 900 s for desert rows, gauges and #95
- 600 s for Anvil
- 180 s for the trbscreens gauge

A row killed on timeout says `killed=timeout` in batch_summary.txt.

## 95d (added 8 Dec 05:10Z): use rows 01d/02d and 16-21 in `95d\`
EDGECAPS_V68 95d is in `95d\`, which has its own `bat\`, `tree\`, `patches\` and `logs\`. **Read `95d\ROWS_95d.md`** for its rows; `95d\APPLY_EDGECAPS95d.md` has the fold steps.
- 95d = the 95c caps unchanged (pelsite95.json is still 07ad3eaa, same as `tree\` here) + `unstickdepth_v68`: one fix in `fps/v61/veh/unstick.gd` so leaning on a wall (overlap of 5 mm or less) no longer sets the player down 5 cm. Red/put-back `REACH_UNSTICKDEPTH_V68=off`.
- **Rows 01 and 02 above are replaced by `95d\bat\01d` and `02d`** (same probe, plus `REACH_UNSTICKDEPTH_V68=on`). Do not run 01/02.
- New rows: 16/17 #95 standing walks (set-downs 0 vs red > 0), 18/19 r7 rescue still works (headless, `--fixed-fps 60`; red = unstick off), 20/21 a 2-minute Firebase walk counting set-downs (on far lower than the red).
- Order: run `95d\bat\00d_preflight.bat`, copy in the three files it flags (unstick.gd + `tests/v68/unstick/*.gd`), then `95d\bat\99d_run_95d.bat` (or one row at a time). Every row sets the switch itself; add `"unstickdepth_v68": true` to `data/v61/veh.json` only after 16, 18 and 20 pass and 17, 19 and 21 show their red.
- `95d\bat\run_row.ps1` is this batch's runner plus `-Extra` (engine args before `--script`).
- `99_run_all_but_95d.bat` above still skips 01/02 and runs rows 03-14 only.

## Anvil (added 8 Dec 06:10Z): rows 22-24 in `anvil\`: SUPERSEDED by ANVIL_b, then ANVIL_c (below). Do not run 22-24 and do not switch ANVIL's caps on (its rail posts close the 0.76 m rail gaps to 0.645 m)
EDGECAPS_V68 Anvil (walkable stair ramps + rounded edges on the Firebase Anvil) is in `anvil\`, with its own `bat\`, `tree\`, `patches\` and `logs\`. **Read `anvil\ROWS_ANVIL.md`** for the rows; `anvil\APPLY_EDGECAPS_ANVIL.md` has the fold steps.
- **Fold 95d first** (its `unstick.gd`): the Anvil rows set `REACH_UNSTICKDEPTH_V68=on`.
- Then copy the 4 files in `anvil\tree\` (edgecaps.gd CHANGED, anvil_v68.json, probe_anvil68.gd, tools/patch_anvil_edgecaps68.py) and hook the Anvil: `python "%TREE%\tools\patch_anvil_edgecaps68.py" "%TREE%" --check`, then `--apply` (+5 lines in fps/v66/desert/anvil_layout.gd, backup `.pre_edgecaps68`; `--remove` is byte-exact).
- Run `anvil\bat\00a_preflight.bat`, then rows 22 (caps on, box collision), 23 (red: caps off) and 24 (caps on, merged wall chunks), or `anvil\bat\99a_run_anvil.bat`. All three are desert rows (7.2 GB).
- Green: `ANVIL68: PASS (edgecaps_v68 on) CAPS 1618/1618, STAIRS up 14 of 14 down 14 of 14, LOCKS 0 of 30, unstick set-downs 0` on 22 and 24; red 23: `ANVIL68: FAIL (edgecaps_v68 off) CAPS 0/1618, STAIRS up 0 of 14 ...`.
- Only after 22 and 24 PASS and 23 FAILs: set `"edgecaps_v68": true` in data/v68/edgecaps/edgecaps.json (turns on the #95 and Anvil caps together).
- Order across the batch: this folder's rows 03-14, then `95d\` (01d, 02d, 16-21), then `anvil_c\` (28-30; ANVIL_c replaces these rows).

## ANVIL_b (added 8 Dec 07:25Z): rows 25-27 in `anvil_b\`: SUPERSEDED by ANVIL_c below. Do not run 25-27
ANVIL_b replaces ANVIL's caps file and probe: 37 caps, 287 shapes (7 stair ramps + 5 firing-step walk-ups, walk-only layer 512; 21 rounded box corners; 4 gate-guide posts; the 32 rail end posts are gone). The loader `edgecaps.gd` and the hook `tools/patch_anvil_edgecaps68.py` are identical to ANVIL's. **Read `anvil_b\ROWS_ANVIL_b.md`** and `anvil_b\APPLY_EDGECAPS_ANVIL_b.md`.
- If ANVIL is folded: copy `anvil_b\tree\data\v68\edgecaps\anvil_v68.json` and `anvil_b\tree\tests\v68\edgecaps\probe_anvil68.gd` over it. If not: fold 95d, copy all 4 `anvil_b\tree\` files, run the patcher --check then --apply.
- Run `anvil_b\bat\00a_preflight.bat`, then 25 (caps on, box collision), 26 (red: caps off), 27 (caps on, merged wall chunks), or `anvil_b\bat\99a_run_anvil_b.bat`. Desert rows (7.2 GB).
- Green 25 and 27: `ANVIL68: PASS (edgecaps_v68 on) CAPS 287/287, STAIRS up 14 of 14 down 14 of 14, DECK up+down 10 of 10, ALONG 6 of 6, LOCKS 0 of 30, unstick set-downs 0`. Red 26: `ANVIL68: FAIL (edgecaps_v68 off) CAPS 0/287, STAIRS up 0 of 14 ..., DECK up+down 0 of 10 ...`.
- Only after 25 and 27 PASS and 26 FAILs: `"edgecaps_v68": true` in data/v68/edgecaps/edgecaps.json (#95 and Anvil caps together).
- (superseded: the batch order is in the ANVIL_c section)

## ANVIL_c (added 8 Dec 08:10Z): rows 28-30 in `anvil_c\` REPLACE 25-27 (and 22-24)
ANVIL_c replaces ANVIL_b's caps file, loader and probe: 42 caps, 532 shapes (ANVIL_b's 37 + 2 corner walk-ups onto the walkways at 47 corners + 3 walkway outer rail end posts). The hook `tools/patch_anvil_edgecaps68.py` is unchanged. **Read `anvil_c\ROWS_ANVIL_c.md`** and `anvil_c\APPLY_EDGECAPS_ANVIL_c.md`.
- If ANVIL or ANVIL_b is folded: copy the 3 replaced files from `anvil_c\tree\` (data/v68/edgecaps/anvil_v68.json, fps/v68/edgecaps/edgecaps.gd, tests/v68/edgecaps/probe_anvil68.gd). If neither: fold 95d, copy all 4 files, run the patcher --check then --apply.
- **Check `data/v66/desert/anvil_layout.json` sha256 = a4dabf792e5ddb19c6d61024bb4c38baeb54a7ad9ccc467f96b051f43c7ffa9e** (the caps file is now stamped with it too). If it differs, the loader adds no Anvil caps (`CAPS 0/532` + a warning naming the file): send the file back for a rebuild.
- Run `anvil_c\bat\00a_preflight.bat`, then 28 (caps on, box collision), 29 (red: caps off), 30 (caps on, merged wall chunks), or `anvil_c\bat\99a_run_anvil_c.bat`. Desert rows (7.2 GB); probe watchdog 1500 s.
- Green 28 and 30: `ANVIL68: PASS (edgecaps_v68 on) CAPS 532/532, STAIRS up 14 of 14 down 14 of 14, DECK up+down 10 of 10, ALONG 6 of 6, CORNER landing 5 of 5 up+down 10 of 10 graze LOCKED 0 of 10, LOCKS 0 of 31, unstick set-downs 0`. Red 29: `ANVIL68: FAIL (edgecaps_v68 off) CAPS 0/532, STAIRS up 0 of 14 ..., DECK up+down 0 of 10, ..., CORNER ... up+down 0 of 10 ...`.
- Only after 28 and 30 PASS and 29 FAILs: `"edgecaps_v68": true` in data/v68/edgecaps/edgecaps.json (#95 and Anvil caps together).
- **Order across the batch: rows 03-14 here, then `95d\` (01d, 02d, 16-21), then `anvil_c\` (28-30).** Skip `anvil\` (22-24) and `anvil_b\` (25-27).

## Checked on the laptop before sending (8 Dec 04:32Z)
- **Preflight against the laptop fold copy:** `PREFLIGHT: 55 SAME, 0 DIFF, 0 MISSING`.
- **DRYRUN of all 15 rows against the fold copy:** every command line was built. The menu row `v66_desert_play_medium` was found in the tree's tests_menu, and its env was applied under the row env.
- **Reds for the runner:**
  - a TREE with no project.godot gives `NOT RUN: no project.godot` (exit 2)
  - a missing Godot exe gives `NOT RUN: no Godot exe` (exit 5)
- **95d (05:10Z):** `95d\bat\00d_preflight.bat` against the fold copy with 95d applied gives `PREFLIGHT: 4 SAME, 0 DIFF, 0 MISSING`; DRYRUN of 01d, 02d and 16-21 built every command line.
- **Anvil (06:10Z):** the Anvil applied on the laptop fold copy (95d already in): patcher --check OK (4 anchors), --apply 5 lines, --remove byte-exact on a copy, --check on a wrong file exits 2 (red); `anvil\bat\00a_preflight.bat` and DRYRUN of 22-24 against the fold copy: `PREFLIGHT: 4 SAME, 0 DIFF, 0 MISSING` + `already patched: 5 tagged lines`; DRYRUN of 22-24 built every command line with the Anvil env.
- **ANVIL_b (07:25Z):** applied on the laptop fold copy over ANVIL (2 files; edgecaps.gd and the patcher byte-identical to ANVIL's); `anvil_b\bat\00a_preflight.bat` and DRYRUN of 25-27 against the fold copy: `PREFLIGHT: 4 SAME, 0 DIFF, 0 MISSING` + `already patched: 5 tagged lines`; DRYRUN of 25-27 built every command line with the Anvil env.
- **ANVIL_c (08:10Z):** applied on the laptop fold copy over ANVIL_b (3 files; the hook unchanged; the fold's anvil_layout.json is a4dabf79, the stamp); `anvil_c\bat\00a_preflight.bat` and DRYRUN of 28-30 against the fold copy: `PREFLIGHT: 4 SAME, 0 DIFF, 0 MISSING` + `already patched: 5 tagged lines`; DRYRUN of 28-30 built every command line.
- **Not run on the laptop:** the rows themselves. Free RAM is 3.5-4.6 GB (Costa's apps), below the 7.2 GB desert floor and the 4.5 GB light-run floor. Their expected lines come from the laptop's earlier runs of the same scripts (ENGMODEL, TRBE2 smoke, ANVILGATE, gauges) and from each script's own red arms.

## Files
- `bat\`: the 17 .bat files, `run_row.ps1` (the runner) and `preflight.ps1`
- `tree\`: 55 files at their game paths, from the laptop V68 fold copy
- `patches\`: 14 diffs, fold copy vs laptop master, for the CHANGED text files
- `FILES.md`: per file, its rows, sha and status
- `SHA256.txt`: every file
- `95d\`: EDGECAPS_V68 95d as sent (84 files with its own SHA256.txt and READY.txt)
- `anvil\`: EDGECAPS_V68 Anvil as sent (111 files with its own SHA256.txt and READY.txt)
- `anvil_b\`: EDGECAPS_V68 ANVIL_b as sent (66 files with its own SHA256.txt and READY.txt); replaces `anvil\`'s rows
- `anvil_c\`: EDGECAPS_V68 ANVIL_c as sent (84 files with its own SHA256.txt and READY.txt); replaces `anvil\` and `anvil_b\` rows
- `READY.txt`: written last
