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

## Rows

Common to every desert row (05, 06, 13, 14, 15):
- scene `res://fps/scenes/main.tscn`, windowed 1280x720
- the menu row `v66_desert_play_medium` env
- `REACH_FRIENDPROBE_V65=desert`, `REACH_DESFPS_V66=on`
- needs about 7.2 GB free RAM

The #95 switches are `REACH_PELSITE_V66`, `REACH_PELSITE_WALK56_V66`, `REACH_PELSITE_WRECK95_V66` and `REACH_PELSITE_REAR95_V68`, all set to `on`.

| # | .bat | what | how it runs (env / command) | expected (green) | red / control | log line to read |
|---|---|---|---|---|---|---|
| 01 | 01_rear95_on | **#95 walks, edge caps ON. PLACEHOLDER: HOLD for edgecaps 95d** | windowed `--script res://tests/v68wreck/probe_rear95.gd`; #95 switches on + `REACH_EDGECAPS_V68=on`; dump `user://edgecaps_95_on.json` | all 5 walks reach the rear bay; no `REAR95-OUT` line other than "by jumping"; caps line counts the 95d caps | row 02 | `REAR95-WALK: N of 5`, `REAR95-OUT`, `EDGECAPS_V68 pelsite95: N caps added` |
| 02 | 02_rear95_off | #95 walks, caps OFF (red for 01). **HOLD for 95d** | as 01 with `REACH_EDGECAPS_V68=off`; dump `user://edgecaps_95_off.json` | (this is the red) | expect 3-4 of 5 and no caps line | same as 01 |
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

## 95d placeholder
Rows 01 and 02 are held. 95c is being replaced because its lip cone makes the game's unstick fire on standing players. When EDGECAPS_V68 95d lands, I'll add it here as a new subfolder, `PC_BATCH_2026-12-08\95d\`, holding:
- the new `data/v68/edgecaps/pelsite95.json` (and any changed hook)
- its loader gate
- the PASS/red lines

`tree\data\v68\edgecaps\pelsite95.json` in this folder is **95c** (sha 07ad3eaa). Don't run 01/02 with it. `99_run_all_but_95d.bat` skips them.

## Checked on the laptop before sending (8 Dec 04:32Z)
- **Preflight against the laptop fold copy:** `PREFLIGHT: 55 SAME, 0 DIFF, 0 MISSING`.
- **DRYRUN of all 15 rows against the fold copy:** every command line was built. The menu row `v66_desert_play_medium` was found in the tree's tests_menu, and its env was applied under the row env.
- **Reds for the runner:**
  - a TREE with no project.godot gives `NOT RUN: no project.godot` (exit 2)
  - a missing Godot exe gives `NOT RUN: no Godot exe` (exit 5)
- **Not run on the laptop:** the rows themselves. Free RAM is 3.5-4.6 GB (Costa's apps), below the 7.2 GB desert floor and the 4.5 GB light-run floor. Their expected lines come from the laptop's earlier runs of the same scripts (ENGMODEL, TRBE2 smoke, ANVILGATE, gauges) and from each script's own red arms.

## Files
- `bat\`: the 17 .bat files, `run_row.ps1` (the runner) and `preflight.ps1`
- `tree\`: 55 files at their game paths, from the laptop V68 fold copy
- `patches\`: 14 diffs, fold copy vs laptop master, for the CHANGED text files
- `FILES.md`: per file, its rows, sha and status
- `SHA256.txt`: every file
- `READY.txt`: written last
