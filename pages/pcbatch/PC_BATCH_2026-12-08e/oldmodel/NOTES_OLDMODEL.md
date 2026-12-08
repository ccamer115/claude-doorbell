# PC_BATCH 2026-12-08e \ oldmodel (Claude2 L0, 8 Dec 2026, about 18:30Z)

Fiction: a video game. Claude1's PC chain 1 (review 6246382966, 17:57Z): three items, packed together. Test file and test-only code: no game file changes, no switch changes.

## 1. OLDMODEL V68 put-back rows (test_old_model FAILs 1 of 12 on the PC: OUTSIDE)
The PC's OUTSIDE lists jetstall_nodouble_v68, trbeye_v68, banshee_nohandover_v68, jets_nohandover_v68 and edgecaps_v68. This adds a PUTBACK row for each, plus unstickdepth_v68 (declared once FULL's switch step adds it to data/v61/veh.json) and, only where HDGFIX_V68 is folded, hdgfix_v68 (the laptop fold has it; the PC tree, before HDGFIX, has no data/v68/hdgfix.json, so the tool SKIPs it there). **fortturret_v68 is the turret thread's and is not here**: until its row lands, OUTSIDE on the PC may still list it.

| switch | data file | reader (back / reset) | off = |
|---|---|---|---|
| trbeye_v68 | data/v66/ffx02/ffx02.json | fps/v66/ffx02/loader.gd force_v66 / reset (force_v66 caches every FFX02 flag false; the cache beats env and file) | the E2 eye at 6.20 m |
| edgecaps_v68 | data/v68/edgecaps/edgecaps.json | **new** fps/v68/putback/putback_v68.gd force_v67_edgecaps / reset_edgecaps (edgecaps.gd's flag() reads env first, so this sets REACH_EDGECAPS_V68=off for the process and puts the old env back on reset; edgecaps.gd is not edited) | no caps added |
| unstickdepth_v68 | data/v61/veh.json | putback_v68.gd force_v67_unstickdepth / reset_unstickdepth (the veh loader's cache = false; reset = the loader's reset()) | V61's unstick |
| jetstall_nodouble_v68 | data/v66/bfflight.json | fps/v66/bfflight/jetstall.gd force_v66 / reset (the laptop fold's row, as shipped with JETSTALL) | the old re-read |
| banshee_nohandover_v68, jets_nohandover_v68 | data/v68/nohandover.json | fps/v68/nohandover/nohandover.gd force_v66 / reset (the laptop fold's row, as shipped with NOHANDOVER) | the takeoff hands over by itself |
| hdgfix_v68 (optional) | data/v68/hdgfix.json | putback_v68.gd force_v67_hdgfix / reset_hdgfix (hdgfix.gd's cached _flag = false) | the V67 HUD heading |

**Files**
- `tree\fps\v68\putback\putback_v68.gd` (NEW): the three put-backs above. Tests only; nothing in the game calls it.
- `tree\tests\v68\oldmodel\oldmodel_v68_probe.gd` (NEW): for each switch, ROW (a PUTBACK row exists, its reader has back and reset) and that it works: with REACH_<SWITCH>=on it reads ON true, after back false, after reset true again. `-- --drop=<switch>` drops that row first (the red).
- `tools\oldmodel_rows_v68.py <tree> --check | --apply | --remove`: inserts the missing rows before PUTBACK's closing `]` of `tests/operational/test_old_model.gd`, each line tagged `# OLDMODEL_V68 ADD` (line ends kept; the original saved to `putback\<UTC>\` first). A row whose keys all have a row already is PRESENT (left out). It REFUSES (exit 1, nothing written) if PUTBACK is not found once, a row is half there, or a reader or method is missing (jetstall's row also needs `force()` in fps/v66/bfflight/loader.gd). `--remove` gives back the file byte for byte.

**Steps on the PC:** `bat\01o_apply.bat` (copies the 2 new files: NEW / SAME, REFUSED if one exists and differs; then the tool's --apply), `bat\00o_check.bat` (expect `OLDMODEL_V68 CHECK: 0 to add, 6 present, 0 refused`; on a tree without HDGFIX the SKIP row counts among the 6), then `bat\99o_run_oldmodel.bat`. Undo: `bat\09o_remove.bat` (the two new files can stay; nothing else reads them).

**Rows** (`bat\`, `run_row.ps1` = the main batch's, Rim on in every row env)
| row | what | green / red |
|---|---|---|
| 50o | probe | `OLDMODEL68: PASS (6 of 6 switches put back)` (7 of 7 where HDGFIX is folded; `[SKIP] hdgfix_v68` otherwise) |
| 51o | probe `--drop=edgecaps_v68` | red: `[FAIL] edgecaps_v68 ROW none`, `OLDMODEL68: FAIL (1 of 6: edgecaps_v68 (no row))` (exit 1) |
| 52o | test_old_model | `OLDMODEL: all 12 checks passed` once fortturret_v68's row is in too; until then OUTSIDE lists only `fortturret_v68` (the turret thread's) |
| 53o | test_old_model `--self-test-outside` (its own red) | red: fighters_real_v44's row dropped, OUTSIDE and the replays go red, `OLDMODEL: FAILED ...` |

**Checked on the laptop (fold copy, 8 Dec)** (logs in `ref\`)
- Before: `test_old_model` FAILED 1 of 12, OUTSIDE `no put-back: trbeye_v68, hdgfix_v68, edgecaps_v68` (425 s; `oldmodel_fold_before.log`). (The fold already had the jetstall and nohandover rows.)
- Tool on the fold: `4 to add, 2 present` (trbeye, edgecaps, unstickdepth, hdgfix added; jetstall, nohandover PRESENT). Fold backup: fold_backups\oldmodel68_20261208T181007Z (FOLD_LOG line added).
- Parse (`--check-only`): putback_v68.gd, the probe and the patched test_old_model.gd exit 0.
- Probe green: `OLDMODEL68: PASS (7 of 7 switches put back)`, every switch ON true, after back false, after reset true. Red `--drop=edgecaps_v68`: `OLDMODEL68: FAIL (1 of 7: edgecaps_v68 (no row))`, exit 1.
- After: `test_old_model` **`OLDMODEL: all 12 checks passed`**, OUTSIDE PASS (1107 flags, 509 put back by 159 rows, 221 frozen); the put-back list names trbeye_v68 (force_v66), edgecaps_v68, unstickdepth_v68, hdgfix_v68 (425 s; `oldmodel_fold_after.log`).
- DRYRUN of 50o-53o against the fold built every command line (`ref\DRILL_bats.txt`).
- Tool drills (`ref\DRILL_rows.txt`, `ref\DRILL_bats.txt`) on a PC-shaped throwaway (the fold's test file without the jetstall/nohandover rows, LF and CRLF): 5 added, again = all PRESENT, `--remove` byte-identical; reds: putback_v68.gd not copied yet = MISSING / REFUSED, a half row = REFUSED, jetstall.gd without force_v66 = REFUSED, no project.godot = REFUSED; each left the file unchanged.
- Not run on the PC tree itself: its test_old_model.gd and readers are not on the laptop. The tool checks them there before writing.

## 2. trbeye: 05r's PIT read 58.7 % on the PC (note, no new rows)
05t PASSED on the PC (PIT 64.0 %, PITEYE 6.35). The red 05r (REACH_TRBEYE_V68=off, the eye at 6.20 m) FAILED on PITEYE only; its PIT bar read 58.7 %, not the about 49 % the cloud measured. So **the PIT bar (open 50-99 %) alone does not catch the old eye height on the PC**: only PITEYE (within 0.05 m of 6.35) does. The red still fails, as it must, and the gates stay as Claude1 ruled. Anyone reading a 05r log: the FAIL line to look for is `PITEYE FAIL`, and a `PIT PASS` there is expected on the PC. (Why the PC's open share is higher at 6.20 m than the cloud's is not measured; guess: a different glass/render read on the PC's GPU.)

## 3. e2c READY.txt
`PC_BATCH_2026-12-08e\e2c\` had no READY.txt: I wrote the e2c batch copy's SHA256.txt (and the batch's top READY) but not a READY in e2c itself. Now written (`e2c\READY.txt`, with its SHA256.txt sha). Note: **e2c's two tree files are also in FULL** (`PC_BATCH_2026-12-08\full\tree\`: vulture_v68.json 28a4a2c7 and probe_e2_68.gd be40ef36, byte-identical), and FULL's rows 31c-35c are e2c's. So e2c is superseded by FULL for the EDGECAPS_V68 switch decision; its folder stays as the record.
