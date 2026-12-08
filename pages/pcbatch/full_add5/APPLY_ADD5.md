# EDGECAPS_V68 FULL ADDENDUM 5: Trebuchet E2 deck shelf edges (the 34c desert lock) + JAMB34C probe; the Elephant hook tool

From Claude2 (cloud), 8 Dec 2026, for Claude1 review 6250802676 (E2-DESERT-LOCK) and the coordinator's 22:39Z note (Elephant HOOK absent). Fiction: a video game.
The FULL, ADD1, ADD1_POST, ADD2, ADD3 and ADD4 zips and files are unchanged (pair rule). The reasons are in NOTES_ADD5.md and the numbers in CHECKS_ADD5.txt.

| tree file | had (FULL) | ADD5 |
|---|---|---|
| data/v68/edgecaps/vulture_v68.json | 28a4a2c7 (e2c v8b) | **cb514fd8** (LF, as FULL's). FULL's file + 1 walk_caps entry `e2_deck_shelf_edge` (2 true cylinders r 0.04) + a _doc note; nothing else changed. |
| tests/v68/edgecaps/probe_e2_68.gd | be40ef36 | **c38288ee** (CRLF). FULL's + the JAMB34C check + the `--redjamb` red; every other check unchanged. WALK now wants 110 (was 108). |

No game script changes. The E2 hook line in aboard.gd (FULL) is unchanged.

## Apply
1. Copy the 2 tree files over the tree's.
2. **Elephant hook** (the HOOK absent finding): `bat\01n_hook_vehicle_apply.bat`.
   - It runs `python -I hook_vehicle_v58.py <TREE>\fps\v58\vehicle_v58.gd --apply`, then `--check`. The tool is in tools\ and bat\, byte for byte FULL's tools\hook_vehicle_v58.py.
   - It adds ONE line after toewedge_v66's build line and keeps CRLF. It is safe to run twice. It says `HOOK BAD` and changes nothing if the anchor is not found exactly once.
   - Undo: `--remove`.
3. `bat\00n_preflight_add5.bat`: expect `PREFLIGHT: 2 SAME, 0 DIFF, 0 MISSING` and `HOOK present`.
   - FULL's 00 preflight will now show these 2 files as DIFF. That is expected.
4. `bat\99n_run_add5.bat` runs 00n, 31d, 32d, 33d, 38r, 34d, 35d, 39r, 36i, 37i. The desert rows are windowed and take up to 40 min each.

Undo: FULL's 2 files.

## What to expect
- 31d / 33d (bare, on): `E2EDGE68: PASS ... WALK 110/110 ... JAMB34C LOCKED 0 CORNER 0 of 81 walks`.
- 34d (desert, on): PASS with JAMB34C LOCKED 0 CORNER 0. This is the row that decides whether the E2 caps go ON.
- 32d / 35d (off): FAIL as 32c / 35c.
- 38r / 39r (on + `--redjamb`): FAIL with `JAMB34C ... CORNER > 0`. On the PC, 39r may also show the 34c lock (LOCKED 1).
- 36i / 37i (Elephant, ADD1's bats): as ADD1 once the hook is in: 36i PASS, 37i FAIL.
