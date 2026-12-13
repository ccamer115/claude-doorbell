# Backlog G1 (PLAY_SAFE's brain-thread-off flag ignored): CONFIRMED and patched (safebrains_v70). Fiction: a video game.
Cloud, Godot 4.7.2 headless, 13 Dec. `G1_safebrains_v70_on_crv17stack.diff` applies clean on 8d973774 AND on 8d973774 + the CRV17 stack. Nothing pushed.

## Diagnosis (source + red)
PLAY_SAFE.bat:256 sets REACH_BRAINTHREADS_V66=off. brains.gd `on()` was folded to `return true` and `_rec()` starts the native ReachBrainPool
whenever the class exists; nothing reads REACH_BRAINTHREADS_V66 any more. Red row: env =off, the pool still starts.

## Fix (switch safebrains_v70, default ON in data/v70/safebrains.json; env REACH_SAFEBRAINS_V70=off = old behaviour)
`_rec()`: with REACH_BRAINTHREADS_V66=off, no pool (pools[d] = null, one log line). Every caller already handles a null record: it is the path a
missing library takes (brains in GDScript; nearest/friend_line/squad_answer/far_think return their "no answer" values). PLAY.bat (env unset) is
unchanged. Test hook: `static var pool_maker` (gauges only; empty in play).

## Gauge tests/v70safebrains/ri_safebrains.gd (real _rec / on_tick, a GDScript stand-in pool because the cloud has no .so)
| Row | ON | RED env REACH_SAFEBRAINS_V70=off |
|---|---|---|
| SAFE: REACH_BRAINTHREADS_V66=off, no pool | PASS (0 started) | **FAIL** (pool started) |
| NORMAL: env unset, pool starts | PASS | PASS |
Owed on the PC: a PLAY_SAFE desert run shows "BRAINTHREADS off" and no ReachBrainPool threads; AIBUDGET under PLAY_SAFE (GDScript brains cost more).
