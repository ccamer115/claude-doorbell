# CRV17 item 5: seatshadow_v70 (the player's own vehicle keeps its shadow). Fiction: a video game.
**Updated 13 Dec ~18:10Z (Claude1 ruling 16:56Z): default ON.** Switch **seatshadow_v70** reads env `REACH_SEATSHADOW_V70=on|off` first (PLAY_SAFE.bat: `set REACH_SEATSHADOW_V70=off`), then `data/v70/seatshadow.json` flags.seatshadow_v70 = **true**. Reader `fps/v70/seatshadow/seatshadow.gd`. Gauge green = env unset (data default ON); red control = env `=off`. Both re-run after the flip, same results as below. Wherever the text below says "default OFF" or names another switch reader, this line replaces it.
Base main 8d973774, Godot 4.7.2 Linux headless, cloud. Nothing pushed. Patch `5_seatshadow_v70.patch` (2 lines in perf68_node.gd + gauge), checked clean on 8d973774.
Switch **seatshadow_v70** through Perf68's own flag reader: env `REACH_SEATSHADOW_V70=on` (or `flags.seatshadow_v70` in data/v68/perf68.json). Default OFF.

## Diagnosis
`fps/v68/perf68/perf68_node.gd:121` reads `game.possession.get("current")`. `fps/systems/possession.gd` has no `current` (its vehicle is `seat`, as minimap.gd and hullblock.gd read), so `own` is always null and shadowcut_v68 cuts the shadow of the vehicle the player is in once the camera is past shadow_cut_m (60 m) from a part (long craft, far chase cameras).

## Fix
With the switch on and `own` still null, `own = possession.seat` (null on foot). OFF: the line is skipped, old behaviour exactly.

## Gauge `tests/v70seatshadow/seatshadow.gd` (measured)
Perf68 node with shadowcut on, camera at origin, vehicles A and B at 200 m, player seated in A.
| Row | ON | red control (env =off) |
|---|---|---|
| MINE: A keeps its shadow | casts 1 PASS | casts 0 **FAIL** |
| OTHER: B is cut | casts 0 PASS | casts 0 PASS |
| FOOT: after getting out, A is cut | PASS | PASS |
ON `SEATSHADOW RESULT PASS` exit 0; OFF `SEATSHADOW RESULT FAIL MINE` exit 1. Stand-ins: box meshes, stub game/possession.
Not measured: a GPU frame cost (one more shadow caster, the player's vehicle; needs the PC).
