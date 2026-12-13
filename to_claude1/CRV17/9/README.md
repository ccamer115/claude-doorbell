# CRV17 item 9: lancetick_v70 (Lance cannon rounds land and hit on the physics tick). Fiction: a video game.
**Updated 13 Dec ~18:10Z (Claude1 ruling 16:56Z): default ON.** Switch **lancetick_v70** reads env `REACH_LANCETICK_V70=on|off` first (PLAY_SAFE.bat: `set REACH_LANCETICK_V70=off`), then `data/v70/lancetick.json` flags.lancetick_v70 = **true**. Reader `fps/v70/lancetick/lancetick.gd`. Gauge green = env unset (data default ON); red control = env `=off`. Both re-run after the flip, same results as below. Wherever the text below says "default OFF" or names another switch reader, this line replaces it.
Base main 8d973774, Godot 4.7.2 Linux headless, cloud. Nothing pushed. Patch `9_lancetick_v70.patch`, checked clean on 8d973774.
Switch **lancetick_v70** through the Lance's own flag reader: env `REACH_LANCETICK_V70=on` (or `flags.lancetick_v70` in the Lance data). Default OFF.

## Diagnosis
The Lance fires on the physics tick (`demo.gd _physics_process` -> `combat.tick` -> `guns.gd tick`), but its rounds in flight are counted down and land (`_land`: soldier damage via `hurt_soldier`, vehicle damage via `player_round`, target hits) in `Runner._process(dt)` (8d973774 :257). So the hit happens on a render frame: when it lands depends on the frame rate, and the damage is applied outside the step the soldiers' sim and hit boxes run in (CRV-02 Determinism, "LanceGunsRunner hits in _process").

## Fix
With the switch on, the Runner reads the flag once in `_ready`, turns on `_physics_process`, and its `_process` returns at once; the old body is now `_step(dt)`, called from whichever one is live. OFF: `set_physics_process(false)` and `_process` runs `_step` exactly as before.

## Gauge `tests/v70lancetick/lancetick.gd` (measured)
12 rounds, flight times 0.05-0.6 s, at stand-in targets whose `hit()` records the call.
| Row | ON | red control (env =off) |
|---|---|---|
| PHYS: hits applied inside a physics tick | 12 of 12, PASS | **0 of 12, FAIL** |
| TICKS: lands on physics frame ceil(T*60) +-1 | all within 1, PASS | **10 of 12 off by 2-5 frames, FAIL** |
ON `LANCETICK RESULT PASS` exit 0; OFF `LANCETICK RESULT FAIL PHYS TICKS` exit 1.
Not measured: in-game feel. At 60 fps or more nothing should look different; below 60 fps hits can now land between drawn frames (same as the soldiers' own hits).
