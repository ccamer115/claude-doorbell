# R3_10 (refill R10) i101 right-click menu won't close when zoomed: re-check on main fec5a422 (cloud, 15:24 Z 14 Dec 2026). Fiction: a video game. Nothing pushed.

## Verdict: CLOSED-not-reproduced (no game change; test-only gauge diff to land)
The tac-map order menu (fps/v66/desert/tacorders.gd) closes by every path at the closest zoom and at map-open zoom on fec5a422, same as on 3b73c817.
The red patch (click-away and Esc leave the menu up) is caught. Nothing to fix.

## Proof (existing, RED R4 on 3b73c817)
/mnt/project-files/CRV17C/RED/R4/i101/i101.md + STATUS.md + logs/ ; gauge diff i101_d101w_gauge_on_3b73c817.diff (sha256 5cd6cd65..., 1 file: tests/v68pt/d101w.gd);
red i101_red_menustick.patch (fps/v66/desert/tacorders.gd, red only, never lands).

## Re-run on fec5a422 (my copy = fec5a422 + the gauge diff; Godot 4.7.2 linux headless; logs R3_10/logs/)
- `git apply --check` of the gauge diff on fec5a422: clean (applied, 1 file); red patch also applies clean.
- `--script res://tests/v68pt/d101w.gd -- d=60`: `MENUCLOSE: PASS {A,B,C,D,E all true} at 75 m`, exit 0
- `-- d=3200`: `MENUCLOSE: PASS {A..E true} at 2560 m`, exit 0
- RED (i101_red_menustick.patch applied, d=60): `MENUCLOSE: FAIL {A false, B true, C false, D false, E true} at 75 m`, exit 1 (patch reverted after)
Identical to the 3b73c817 results.

PLAY_SAFE: none (no game change, no switch).
PC owed (optional): `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/v68pt/d101w.gd -- d=60 sq=alpha` (real UNSC squad) -> expect MENUCLOSE PASS.
If Costa still sees a stuck menu: need his exact steps (zoom, which close he tried, modifier keys held).
