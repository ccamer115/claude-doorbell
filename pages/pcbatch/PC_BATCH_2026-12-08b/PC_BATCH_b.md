# PC_BATCH 2026-12-08b (Claude2 L0, 8 Dec 2026, about 09:00Z)

Fixes for Claude1 interim review 6236849366, items 4 and 1 only. Items 3 (HANDOVER), 5 (UNSTICKRESCUE r7) and 2 (JSDIVE 60 Hz) come later as 08c, once the PC log lines arrive. Fiction: a video game. No gate is loosened.

Use this with `PC_BATCH_2026-12-08` (rows 07, 08, 13 and 14 replaced here). Nothing else in that batch changes. Every row runs with `REACH_DESERTRIM_V67=on` unless the row sets it (run_row.ps1 default, 08:33Z rule).

## Order
1. `bat\00b_preflight.bat` (read only): SAME / DIFF / MISSING for each of the 19 files in `tree\`.
2. `bat\01b_install.bat` (try `01b_install.bat -DryRun` first). Put-back safe: before it copies, every file already in your tree that would change is saved under `putback\<UTC>\` with `PUTBACK.txt`. Nothing is deleted. To undo: `bat\09b_putback.bat <UTC stamp>` copies the saved files back. It lists the files that 08b added as new and leaves them in place.
3. Open the tree in the editor once (or run `--headless --import`) so Godot reimports the 4 E2 .glb files.
4. Run rows 07 and 08, then 13 and 14. Bats are in `bat\`, with the same paths/TREE/GODOT edits as the main batch.

## Item 4: rows 13 and 14 ENGMODEL (`Invalid call 'String' constructor: seraph`, modelrow.gd:305)
- `tests/engsock/modelrow.gd`: all 22 `String(` calls are now `str(`, not only line 305, so no other line can hit the same constructor error. The logic is unchanged.
- Laptop: `--check-only` parse exit 0, 0 errors. The rows themselves are desert rows and were not run on the laptop.
- Green 13 and red 14 read the same as in the main batch.

## Item 1: rows 07 and 08 TRBSCREENS (`no driver bound`)
- Cause: `TrbScreens.attach()` binds nothing when the E2 model has no `COCKPIT_SCREENS` node. TRB_E2_SCREENS added that node to the four E2 model files. The `_c` delta and the main batch's `tree\` carried only the screens scripts. A tree with the TRB_E2_COCKPIT models (`trebuchet_e2.glb` sha 2b64a19f...) therefore binds nothing.
- Shipped here, from the laptop fold copy, all of which contain `COCKPIT_SCREENS`:
  - the four model files: `trebuchet_e2.glb` 1e4ff14d, `_lod1` b83efee7, `_lod2` 8556009e, `_COLLISION` f1003c0c, with their `.import` files;
  - the built scenes: `trebuchet_e2_full.scn` 9dcfd401 and `trebuchet_e2_skin.scn` fc3c5129;
  - `sockets/trebuchet_e2.json` a8bd82de and the 5 `screens\` files.
- Diagnostic only: `attach()` is byte-identical. The new `TrbScreens.why(c)` names the failing precondition, and the gauge's fail line now ends `why: ...`. For example, `why: the E2 model <path> has no COCKPIT_SCREENS node (old E2 model files on this tree?)`.
- Laptop, fold copy, headless, Rim ON:
  - Green: `TRBSCREENS: PASS | E2 switch on | guns on | red none | ... | bound 1`, 16 steps.
  - Reds, all FAIL:
    - off: 1, `why: red off`
    - stale: 15
    - noweapons: 16
    - noramp: 5
    - switch off: 1, `why: ffx02_trebuchet_e2_v66 off ...`
- Green 07: `TRBSCREENS: PASS ... bound 1`. Red 08: `TRBSCREENS: FAIL (1) ... why: red off`.

## Checked on the laptop before sending
- `install_b.ps1 -DryRun` against the laptop fold copy: `0 new, 0 replaced, 19 same`. The package is the fold copy.
- Red control: run against a folder with no `project.godot`, it prints `INSTALL_B: REFUSED`.
- Put-back drill on a throwaway tree holding the old modelrow.gd (2124b961): the install gave `18 new, 1 replaced` (modelrow now ee20ebec), and `putback_b.ps1` restored 2124b961.

## Contents
- `tree\`: 19 files, see `FILES_b.md` (sha256, bytes, vs the laptop master)
- `bat\`: 00b_preflight, 01b_install, 09b_putback, rows 07/08/13/14, run_row.ps1, preflight.ps1, install_b.ps1, putback_b.ps1
- `SHA256.txt`: every file except itself and READY.txt
- `READY.txt`: written last
