# CRV17C A4: frozenfix_v70 (Astra #4 "a new arrival can stay frozen": checked against f0fd2fe2, reproduced, fixed). Fiction: a video game.
Base: main 8d973774 + CRV17 stack (needs CRV17/3 first: the new const line sits after its ReapCap line). Applies with A1 in either order (checked). Godot 4.7.2 Linux headless, cloud. Nothing pushed.
Switch **frozenfix_v70**: default ON in `data/v70/frozenfix.json` (values.long_drop_m 3000); env `REACH_FROZENFIX_V70=off` wins (PLAY_SAFE.bat). Reader `fps/v70/frozenfix/frozenfix.gd`.

## Verdict: Astra #4 is real on 8d973774; f0fd2fe2 does not cover it; A1 covers only part of it
- `world.gd _add_remote` makes each new joiner body **frozen** and places it at the host player + offset, using a ray from +3 m to -20 m (no hit: it stays where it was put). The `_host_tick` frozen loop clears the joiner's inputs every tick and unfreezes only when the same +3/-20 m ray hits. There is no timeout and no other relocation.
- **f0fd2fe2** (g16b, already in main) only changed the guard `holding()` -> `holding_floor()` (unfreeze once the base drop has landed, under flyin). It does not touch the ray.
- **A1 (remotewatch_v70)** builds desert tiles under far joiner bodies, so a body far out on the map gets a floor. It does not help a body **more than 20 m above** its floor.
- **Failing case, reproduced:** a joiner arrives while the host is flying (after the drop-in, so no landing-spot override). `possession.enter` puts the player at the seat anchor, so `game.player` is up in the air, the joiner's body is placed 300 m up, both rays miss forever, and the joiner hangs frozen, his inputs dropped. Gauge HIGH red: still frozen at y 300 after 5 ticks.

## Fix
With the switch on, when the frozen loop's 20 m ray misses, a second ray goes down to 3,000 m and the body is put on the first thing it hits (then unfrozen as before). The `holding_floor()` guard is unchanged: no unfreeze while the base drop still lifts the floor.

## Gauge `tests/v70frozenfix/frozenfix.gd` (measured; real `_host_tick`, stand-in game/session/proxies, a static floor)
| Row | ON | red env =off |
|---|---|---|
| HIGH: frozen body 300 m up | unfrozen on the floor (y 0.05) on tick 1, PASS | **still frozen at y 300 after 5 ticks, FAIL** |
| NEAR: frozen body 2 m up | tick 1, as before, PASS | PASS |
| HOLD: drop-in still holding the floor | stays frozen, PASS | PASS |
Log noise: the stand-in game makes `_host_snapshot` throw (stub player/codec), after the frozen loop. It is the same in both runs and does not touch the rows.
Not run: a real LAN pair with the host flying the Drawbridge when the joiner connects (one PC/laptop row).
