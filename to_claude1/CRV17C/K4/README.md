# K4 flight regression matrix: v3 vs base (cloud, headless)
Base = 8d973774 + main 895bbfae. v3 = same + I5 STACK_all_v3 (sha 61f92b37). Tests only; no game code changed.

## Result: no flight differences. 11/11 crafts byte-identical, v3 vs base.
Tape (tests/v70flightmatrix/fm.gd, real input only): takeoff Space 8 s, level W 5 s, dive W+mouse down 2 s,
stall W off+mouse up 3 s, recover 2 s, hover/mode Z tap + Space 2 s, hands off 2 s. Samples every 30 ticks:
pos/vel mm, euler mrad, flight_state, plane speed, mode, hull, crashes. 49 samples per craft.

| craft | v3 vs base | climb m | states seen | end | seat lost at t |
|---|---|---|---|---|---|
| banshee | IDENTICAL | 49.0 | flight takeoff | hull 100, crashes 8 | 1440 |
| falcon | IDENTICAL | 77.1 | flight parked | hull 100, crashes 2 | seated all run |
| gigas | IDENTICAL | 9.0 | flight parked takeoff | hull 97, crashes 10 | 660 |
| hawk | IDENTICAL | 77.5 | flight parked | hull 100, crashes 1 | seated all run |
| lich | IDENTICAL | 157.8 | flight parked | hull 100, crashes 0 | seated all run |
| longsword | IDENTICAL | 30.0 | flight parked | hull 100, crashes 6 | 960 |
| pelican | IDENTICAL | 57.8 | flight parked | hull 100, crashes 1 | seated all run |
| sabre | IDENTICAL | 11.0 | flight landing parked | hull 100, crashes 0 | seated all run |
| seraph | IDENTICAL | 14.1 | flight parked takeoff | hull 100, crashes 7 | 360 |
| space_banshee | IDENTICAL | 49.0 | flight takeoff | hull 100, crashes 2 | seated all run |
| vulture | IDENTICAL | 46.9 | flight parked | hull 100, crashes 1 | seated all run |

Golden flight_tape (Drawbridge, existing): also byte-identical base vs v3 (25 samples, seated).

## Red (matrix sensitivity)
`--mutate=takeoff_long` (+6 takeoff frames) on falcon vs base: 32/49 samples differ, first at t=510 (level), max 110,915 mm.
So a 0.1 s input change shows up; the matrix would catch a real flight change.
First pass (4 s takeoff) was thrown out: its red (level_long) gave identical samples, so it could not see changes.

## Why nothing differs (scope)
main 895bbfae touches no flight files. Flight-side items in v3: F6 sweepfast (controller rotate shortcut), F10 perid
(stall value per craft), F9 foldforce (only on force_off), cutsync (survival spawn place). None changed these tapes.
dbstall50, jetkeep, fl_01 are NOT in v3 or main, so they are not covered here.

## Caveats (same on both trees, not v3 bugs)
- Crafts with "seat lost" hit something on this fixed tape and the player was thrown out (banshee 1440, gigas 660,
  longsword 960, seraph 360); later phases for those crafts sample on-foot. Same tick on base and v3.
- Cloud has no art: 1,886 no-art SCRIPT ERRORs per run, equal base/v3. No GPU; feel/visuals need the PC.

## Files
K4_flightmatrix_tests_only_on_v3.diff (adds tests/v70flightmatrix/fm.gd), fmrun.sh, matrix_v3_vs_base.txt, SHA256.txt.
Run: godot --headless --fixed-fps 60 --script res://tests/v70flightmatrix/fm.gd -- --actor=<id|list> [--mutate=takeoff_long] --out=res://tests/golden/_scratch/fm_<tag>_<id>.json
