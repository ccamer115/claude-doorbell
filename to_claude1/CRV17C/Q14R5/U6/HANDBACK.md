# U6 test coverage map (refill 5) - DONE 18:45Z 14 Dec, cloud, base PC main fec5a422

Diff: U6_on_fec5a422.diff (sha256 64b75cce8f813738), 3 new files, nothing changed in game code.
Applies clean on fec5a422, the R2K/T10 stack (ac90b50b + T10) and rangex2.

## Result
- 119 *_v70 switches in swreg: 118 are named by at least one test that carries a red arm; 1 allowed (buyold_v70, OFF inverted, deletion after tonight per Costa 16:50Z ruling 4).
- Only real gap: wreckfloor_v70 had a diagnostic (tests/v70g19fix/diag_wreck.gd) but no red. New unit gauge tests/v70cov/g_wreckfloor.gd: ON PASS 3/3 (box gap -0.000 m vs exact), red -- --red FAIL GAP-ON (gap -6.553 m = old floating wreck), rc 1.
- 127 fps/v70 files: 104 named by a test, 17 reached through their switch, 6 only indirect (engoff_ring, factory_mammoth, nospirit stand-ins x4, fps3drec); each mapped to the gauge that runs it in covmap.py INDIRECT.
- So "top 10 uncovered" came out as 1: by name coverage was already near complete. Honest limit: this is a TEXT map. It proves a gauge and a red exist, not that they pass today.

## New files
- tools/v70/covmap/covmap.py: write (docs/v70_coverage.md), check (gate: RED if a v70 switch has no test or no test with a red, or a fps/v70 file is reached by nothing and not in INDIRECT), selftest.
- docs/v70_coverage.md: generated map on fec5a422. Re-run write on the stack after landing (stack has more switches).
- tests/v70cov/g_wreckfloor.gd.

## Checks (logs/)
- covmap_check_GREEN.txt: GREEN 119 switches, 127 files, 0 red.
- Gate red: same check before the gauge existed = RED "wreckfloor_v70: NO RED" (rc 1).
- covmap_selftest.txt: PASS (clean 0, test with no red 1, switch with no test 1).
- wreckfloor_on.txt PASS / wreckfloor_red.txt FAIL.
- Cost: check takes ~2 min on the full tree (2,081 test files); gate run, not per-commit.

## Run
python3 -I tools/v70/covmap/covmap.py check .   |   write .   |   selftest
godot --headless --path . --script res://tests/v70cov/g_wreckfloor.gd [-- --red]
