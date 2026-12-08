# APPLY: EDGECAPS_V68 FULL ADDENDUM 1 (over FULL)

Fiction: a video game. Unzip into `PC_BATCH_2026-12-08\full_add1\` (next to `full\`). Nothing here changes a tree file by itself.

1. FULL first, as FULL's APPLY_FULL.md says (its hooks, its data, its switch state). If FULL is already applied, go on.
2. Copy the 3 files of `full_add1\tree\` over the same paths in the V68 fold tree (they replace FULL's copies):
   - `fps/v68/edgecaps/edgecaps.gd` (CRLF)
   - `data/v68/edgecaps/vehicles_v68.json`
   - `tests/v68/edgecaps/probe_eleph_68.gd` (CRLF)
   No hook changes: the vehicle_v58.gd line FULL added stays as it is.
3. Run `bat\00i_preflight_add1.bat`. Expect `PREFLIGHT: 3 SAME, 0 DIFF, 0 MISSING` and `HOOK present`.
   FULL's own `00_preflight_full.bat` will now print these 3 files as DIFF: that is expected after this addendum (16 SAME + 3 DIFF,
   or 15 SAME + 4 DIFF once the switch is ON in edgecaps.json).
4. Rows: ROWS_ADD1.md (36i green, 37i red). They replace FULL's 36h/37h; skip 36h/37h once ADD1 is applied
   (36h's expected line, CAPS 31/31, no longer holds with the new file).
5. Switch: unchanged. `"edgecaps_v68": true` in data/v68/edgecaps/edgecaps.json turns everything on together, as in FULL.
   To keep FULL's Elephant set instead, put FULL's three files back (shas in README_ADD1.md).

Undo: put FULL's three files back (FULL zip, `tree\`). Nothing else was touched.
