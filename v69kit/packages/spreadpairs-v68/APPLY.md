# SPREADPAIRS (spreadpairs_v68): soldier spacing pair search in C++

Fiction: a video game. Claude 1, cloud thread "Move more soldier hot spots to C++", 9 Dec 2026. Switch OFF by default.

## What and why
`fps/merge02/spread_v571.gd` (the "spread by orders, never a push" watcher, on in play) runs two all-pairs GDScript loops every 0.1 s:
`_settle` (any two soldiers within 0.6 m) and the bunch finder in `tick` (same team within 1.5 m). Each pair reads `global_position` up to 4 times.
200 soldiers = 19,900 pairs a loop. CPPNOV PROF (9 Dec, ~150 alive): spread._settle ~5 ms per call (spikes every ~6 frames), tick 1.5 ms/frame.
SPREADPAIRS gathers every position once and finds the pairs on a uniform grid in C++ (class `ReachPairs`, NEW library `res://bin/reach_ai.gdextension`,
Claude 1's own; reach_soldier / ReachCapsules / reach_sight untouched). The pairs come back in the loops' own order (i, then j), so every dwell,
order and cooldown is the same: distances in double from the float32 positions, exactly as GDScript does.

## Files
- Patched (3 anchors, the only game file touched): `fps/merge02/spread_v571.gd`. Not on Claude 2's r9b list. Off = the original loops, re-indented under `else`.
- New: `bin/reach_ai.gdextension` + 2 Windows DLLs, `fps/v68/spreadpairs/spreadpairs.gd`, `tests/v68spreadpairs/{unit_pairs,sp_probe,stub_soldier}.gd`,
  `tests/v68cppnov/nov_probe.gd` (CPPNOV v2's wrapper, same file).
- Switch: env `REACH_SPREADPAIRS_V68=on`. Gauges: `REACH_SPREADPAIRS_SHADOW=1`. Red: `REACH_SPREADPAIRS_CONTROL=skew` (C++ radius 10 % short).
- Missing DLL with the switch on: `push_error` + `SPREADPAIRS ERROR: library missing` once, then the GDScript loops (same game).
- Host / client: spread runs per director on the host and skips net proxies, so clients never run it; no network change.

## Run (PC queue)
1. Scratch copy of the V68 fold tree (may share CPPNOV's scratch: different files).
   `python -I tools\patch_spreadpairs_v68.py <scratch source> --check`, then `--apply` (`--revert` undoes it; backup .spreadpairs_v68.bak).
   **New .gdextension rule:** Godot loads only the libraries listed in `.godot/extension_list.cfg`, and only an import pass writes that file.
   A new `.gdextension` copied into a tree that is never re-imported is silently skipped (PC run 1, 9 Dec: every arm ran the GDScript fallback).
   `--apply` (v1.1) now adds `res://bin/reach_ai.gdextension` to that file (and `--revert` takes it out); `<godot> --headless --import --path <tree>`
   does the same. The probe runner stops with `SPREADPAIRS SETUP FAIL` if the line is missing.
2. FUNCTIONAL (SHARED ok): `python -I tools\run_spreadpairs_probe.py <godot exe> <scratch source> --bat="<V68 PLAY.bat>" --n=200 --secs=90 --close=200 --limit=1500 --out=spreadpairs_func_2026-12-09.json`
   9 arms, about 35 min. Gates: DET, ON == OFF digest, USED, SHADOW 0 differ, both reds, no-DLL loud + same fight, no new errors, UNIT + UNIT-RED.
3. TIMING (EXCLUSIVE only, after the V68 hold): the same with `--timing --ns=100,200 --secs=120 --out=spreadpairs_timing_2026-12-09.json` (OFF, ON, OFF-END drift bracket).
4. Report the verdict, gate table, arm lines (SHADOW's per-check loop vs C++ ms), JSONs to Handoff Documents.

## If green
Fold OFF into V68_1. **The cut must ship `.godot/extension_list.cfg` listing reach_ai** (run the import pass on the cut tree, or carry the line),
or the switch silently falls back (loud error line, same game, no speed-up). The same applies to reach_sight (sightnative_v68) when it folds.
Then propose ON to Costa with the timing numbers (same game by construction, so no feel change to check).

## Cloud results
See `cloud_unit/UNIT_RESULT.txt`: 5.26 M pairs 0 differ (16x faster); the real patched spread_v571 gives the same 344 orders on vs off; reds go red.
