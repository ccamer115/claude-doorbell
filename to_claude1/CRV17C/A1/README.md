# CRV17C A1: remotewatch_v70 (joiner bodies get the host's desert collision). Fiction: a video game.
CRV-02 Astra #3 "a remote walker can lose the ground". Base main 8d973774, Godot 4.7.2 Linux headless, cloud. Nothing pushed.
Patch `A1_remotewatch_v70.diff` (git apply, -p1). Checked clean on: bare 8d973774; 8d973774 + CRV17 3 + 14; 8d973774 + CRV17 1+2+12.
Switch **remotewatch_v70**: default ON in `data/v70/remotewatch.json`; env `REACH_REMOTEWATCH_V70=off` wins (add `set REACH_REMOTEWATCH_V70=off` to PLAY_SAFE.bat). Reader `fps/v70/remotewatch/remotewatch.gd`. OFF = exactly the old code (both hooks are `if RemoteWatchV70.on():`).

## Diagnosis (confirmed in code, then measured)
- `fps/v66/desert/terrain_collide.gd` builds height-map tiles (128 m) only round WATCHED bodies: a 3x3 ring is built, a 5x5 ring is kept; the rest is freed.
- `desert_game_node.gd:50-53` watches `game.player` and every `game.vehicles` entry (and re-adds vehicles each tick, :704). Nothing else calls `watch`.
- `fps/v67/net/world.gd _add_remote` makes the host's body for each joiner (a CharacterBody3D the host moves with the joiner's inputs in `_host_tick`) and never watches it. Same for `_rejoin` and the held body in `_on_peer_left`.
- So a joiner more than ~2-3 tiles from the host and every vehicle walks off the last tile on the host: the host body falls, while the joiner's own game still has ground. Red control measured it: fell at x ~530 m, y -50 (host at origin).
- Also hits Astra #4's case (A4, separate item): a frozen arrival far from any watched body never gets a floor ray hit, so it never unfreezes (red SPAWN row: still frozen after 119 ticks).

## Fix (6 lines in world.gd + the reader)
1. `_host_tick` start: `RemoteWatchV70.sync(game, remotes, held)`: every live joiner body and every held body (grace window) is on the watch list; a freed body, or a NetBody no longer in `remotes`/`held`, is taken off. The host player and vehicles are never touched.
2. `_add_remote`, before the spawn floor ray: body placed, `RemoteWatchV70.add()` watches it and makes its tiles now, so the frozen loop's ray hits on the next tick (Godot's space query does not see a tile body made in the same tick, so the spawn ray itself still uses the old fallback position).
Lookup is `game/DesertGame.collide` (as mapteleport.gd), no tree walk; off the desert it returns null and does nothing.
Cost: <= 7 extra watched bodies; tiles near a body (24 m) build at once, the rest at most 1 a tick (existing streamer rule). Gauge: a 1,500 m walk built 45 tiles, max host tick 1.0 ms (cloud, flat stand-in heights). Not timed in the real game: one PC LAN row with a joiner walking far would confirm.

## Gauge `tests/v70remotewatch/ri_remotewatch.gd` (measured, real terrain_collide.gd + real world.gd `_host_tick`, stand-in game/body/session)
`godot --headless --path . --script res://tests/v70remotewatch/ri_remotewatch.gd` ; red: env `REACH_REMOTEWATCH_V70=off` + `-- --control=off`
| Row | ON (env unset, data default) | red control (env =off) |
|---|---|---|
| WALK: joiner walks to x 1,500 m, host at origin | on floor at (1500, 0, 0), PASS | **fell: (530, -50.4, 0), FAIL** |
| HELD: dropped body 1,500 m out, 60 ticks | tile live, watched, PASS | **tile FREED, FAIL** |
| GONE: grace ends, body freed | 0 joiner entries left, player watched, PASS | PASS (nothing was added) |
| SPAWN: frozen arrival 2,000 m out | unfrozen on floor after 1 tick, PASS | **STILL FROZEN after 119 ticks, FAIL** |
ON `REMOTEWATCH RESULT PASS` exit 0; OFF `REMOTEWATCH RESULT FAIL WALK HELD SPAWN` exit 1. Lines in gauge_on_lines.txt / red_off_lines.txt.
Regression: tests/v70reapcap/reapcap.gd still PASS with this patch on top of CRV17 3+14. 0 SCRIPT ERRORs.
Cloud stand-ins: flat height grids for the untracked .r16 bakes (G16_REGPACK tools/stub_heights.py); no .so (C++ extensions missing, not used here).

## Not run
The 2-process LAN pair (tests/v69lan) with a joiner walking far: worth one PC/laptop row with the switch on before the cut.

## Addendum 17:45Z: REAL 2-process LAN pair (cloud, host + headless joiner, 127.0.0.1, SURVIVAL_JOIN.bat env)
Tree: 8d973774 + CRV17B/16 ALL diff + CRV17 00 + 16 + this A1 + A6. Script `pair/a1_pair.gd` + `pair/a1_pair.sh` (put in tests/v70netpair/; built on c2_pair's boot).
Host player 5 km east of the firebase, the joiner's host-run body stood 1,500 m south (setup), 15 s watched.
| Row | ON | red REACH_REMOTEWATCH_V70=off (host) |
|---|---|---|
| A1PAIR-GROUND (host) | PASS: body on the floor at (0, 0, -1500), 0.0 m above terrain, tiles live 99 | **FAIL: body hangs 1.0 m up, not on floor (no tile under it), tiles live 90** |
| A1PAIR-JOINER (joiner) | PASS: the joiner's own player corrected to (0, 0, -1500) on the ground | PASS on its row, but the joiner stays at (3, 0, 4) while the host holds its body 1,500 m away: the split the review describes (row only checks height; a better bar is distance to the host's copy) |
Logs: pair/A1PAIR_on.txt, pair/A1PAIR_red.txt.
