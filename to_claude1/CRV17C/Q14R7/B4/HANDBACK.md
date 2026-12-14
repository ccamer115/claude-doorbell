# B4 desfarcache_v66: red visible headless (DONE, cloud, 14 Dec)
Base: e7219965 + REVIEW_STACK v3 + A4 (A4 diff 386df4b4). Switch stays ON (data unchanged).

## New gauge tests/v70desfarcache/g_desfarcache.gd (SceneTree, no map, no art)
Stand-in director (nav desert_v66) + player at (100,0,-40) + 12 soldiers at 20..1200 m, ticks 1000-1059,
compares DesFar.steps_live vs steps_cached each tick (720 answers).
Rows: DFC-SAME (0 differ), DFC-FAR (far and near branches both run), DFC-WIRED (steps() takes the cached path), DFC-BAND (75-300 m checks).

| arm | result | exit |
|---|---|---|
| ON (default) | DFC PASS bad=0 (0 of 720 differ, far 50 / near 210, band 300) | 0 |
| `-- red` | DFC-SAME FAIL 150 of 720 differ | 1 |
| env REACH_DESFARCACHE_CONTROL=skew | DFC-SAME FAIL 150 of 720 differ | 1 |
| env REACH_DESFARCACHE_V66=off | DFC-WIRED FAIL | 1 |
Logs: on.txt, red.txt, sw_off.txt here.
Run: `godot --headless --path . -s res://tests/v70desfarcache/g_desfarcache.gd [-- red]`

## Diffs
- B4_desfarcache_gauge_on_v3_plus_A4.diff: gauge + swreg gauge/red fields moved to the new gauge (the old "BLIND headless, PC row" note is gone). Needs A4 (swreg fields).
- B4_gauge_only.diff: the test file alone (applies on anything).
Checks on v3+A4+B4: swreg GREEN, gaugecov PASS 190/190, comdrift PASS, lint_skip (W8) PASS.

## PC row (optional now)
The played-desert arm tests/v66desert/desfar_same.gd (REACH_DESFARCACHE_CONTROL=skew must FAIL with a player 75-300 m out) can still run on the PC, but it is no longer the only red.
