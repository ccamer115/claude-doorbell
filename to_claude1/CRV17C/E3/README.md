# Backlog E3 (navbake.gd:120 "unhashed get_var() on load, object deserialization"): main claim REFUTED with a repro, one real gap patched. Fiction: a video game.
Cloud, Godot 4.7.2 headless, 13 Dec. Base 8d973774 (+ CRV17 stack, same result). Nothing pushed. Patch `E3_navbakesafe_v70_on_8d973774.diff` applies clean on 8d973774.

## Diagnosis (measured, gauge.txt)
- `FileAccess.get_var()` has allow_objects = false by default. A navbake file holding an encoded Object (script res://tests/v70navbakesafe/evil_probe.gd,
  whose _init sets a flag) is read by the real `_read()` as: no Object built, script never run, 0 points (file rebuilt). Row OBJECT.
- Control (row PROBE): the same file read with get_var(true) DOES build the Object and run its _init, so the check can see one. Refuted, not blind.
- Also: navbake is off in every shipped bat (REACH_NAVBAKE_V67 unset = off) and skips desert rows, so `_read()` doesn't run in the demo anyway.
- Real gap: a file of the right shapes with cells outside the nav grid was read as points off the map (red: cell (500,-7) -> a point at (500.5, 0, -6.5)).

## Fix (switch navbakesafe_v70, default ON in data/v70/navbakesafe.json; env REACH_NAVBAKESAFE_V70=off wins)
- `_read()`: every cell must be nav.in_bounds(), else the file counts as unreadable (rebuilt and saved again, the existing path).
- `get_var(false)` written out explicitly (same behaviour; documents the safety). OFF = old read.
- No hash added: the file is already named by a sha256 of everything it is built from, and the shape checks + bounds check cover a corrupt file. PLAY_SAFE: `set REACH_NAVBAKESAFE_V70=off`.

## Gauge tests/v70navbakesafe/ri_navbakesafe.gd
| Row | ON | RED env=off |
|---|---|---|
| OBJECT no Object built, no script run | PASS | PASS (refutation holds either way) |
| PROBE get_var(true) would build it | PASS | PASS |
| GOOD valid 3-point file read | PASS | PASS |
| OFFGRID cell outside grid | PASS (rejected) | **FAIL** (point at 500.5, -6.5) |
ON `RESULT PASS` exit 0; OFF `RESULT FAIL OFFGRID` exit 1. Stand-in: a 10 x 10 nav with merge02 nav.gd's in_bounds/pos_of rules.
