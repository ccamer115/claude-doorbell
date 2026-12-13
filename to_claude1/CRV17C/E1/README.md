# CRV17C E1: drivewall_v70 (the host refuses a joiner's vehicle state that drives through the world). Fiction: a video game.
Claude2, cloud, 13 Dec ~17:55Z. Godot 4.7.2 Linux headless. Nothing pushed.
- `E1_drivewall_v70_on_8d973774.diff`: applies clean on bare 8d973774.
- `E1_drivewall_v70_on_ALL_CRV17_CRV17B.diff`: the same change on top of CRV17B/16's ALL_CRV17_CRV17B diff (CRV17B 9 drivetop_v70 edits the lines just above in `_host_drive`; the bare diff does not apply there, this one does). Gauge re-run on that tree: same results.
- Switch **drivewall_v70**: default ON in `data/v70/drivewall.json`; env `REACH_DRIVEWALL_V70=off` wins (PLAY_SAFE.bat: `set REACH_DRIVEWALL_V70=off`). Reader `fps/v70/drivewall/drivewall.gd`. OFF = the old check exactly (the new test only runs when the switch is on, and only after the old speed and jump test already passed).

## Diagnosis (finding confirmed)
`fps/v67/vehnet/vehnet.gd _host_drive` (8d973774 :665-724) judges a joiner's T_VDRIVE state only by speed (`vel <= top * 1.5 + 5`) and jump length (`<= vmax * dt + 2.5 m`). Nothing looks at the world, so a joiner's client can move its vehicle through a wall or under the ground at a legal speed, and the host stores it as the vehicle's position. Measured with the red control: a 2 m step through a 0.4 m wall is taken (host x 9.0 -> 11.0); a step from 1 m above to 5 m under the ground is taken (host y -5.0).

## Fix
In `_host_drive`, a state that passes the speed/jump test is also checked from the last state the host agreed to (`last_ok_pos`) to the new one:
- WALL: one ray from last + 0.5 m up to new + 0.5 m up on layer 1 (buildings, walls, rocks, bridges, settled wreck cover); the vehicle's own bodies are excluded; vehicles and parked hulls (layer 4) and the walk-only layer 512 are not hit. Desert ground tiles (`DesTile_*`) are skipped (up to 4 re-casts): the ground has its own test, so a far state over a dune crest is never refused.
- UNDER: the new state is more than 2 m below the ground sampler (`Terrain.height_at`, covers all 12 km, even where the host has no ground tiles built) while the last one was above that line. Already-below moves (hangar, cave) are not refused. Only runs where the desert ground is loaded.
A refused state goes down the existing refusal path: seq consumed, re-anchored on the host's copy, ONE correction to the joiner, log line now names the reason. No new protocol, no new message.
Why no invisible walls: a legal vehicle's origin stays inside its own hull, so the line between two of its states never meets layer 1 or dips 2 m into the ground. Cost: one ray per accepted drive state (≤ 60 Hz per joiner vehicle), plus one height sample.
Known effect: something on layer 1 that exists on the host but not yet on the joiner (a wreck that just became cover) refuses the joiner's move into it and snaps them back once. That is the host's world being the authority, the same as the rifle LOS check in world.gd.

## Gauge `tests/v70drivewall/drivewall.gd` (measured)
Real `vehnet.gd _host_drive` fed real packets in the joiner's encoding; stand-in vehicle (layer 4 box), wall (layer 1, 0.4 m), ground tile hump (layer 1, `DesTile_3_3`), ground sampler set flat at 0. 0.1 s between states (jump allowance 7.5 m).
| Row | ON (env unset) | red (REACH_DRIVEWALL_V70=off) |
|---|---|---|
| DRIVE 20 legal 2 m steps, open ground | 0 refused, PASS | PASS |
| SIDE 8 steps 0.3 m beside the wall | 0 refused, PASS | PASS |
| CREST step through a ground-tile hump | taken, PASS | PASS |
| HANGAR 5 steps 20 m under the ground | 0 refused, PASS | PASS |
| WALL 2 m step through the wall | refused "through the world (Wall)", host x 9.00, PASS | **taken, host x 11.00, FAIL** |
| UNDER 1 m above -> 5 m below | refused "under the ground (5.0 m)", host y 1.00, PASS | **taken, host y -5.00, FAIL** |
ON `DRIVEWALL RESULT PASS rows=6` exit 0; OFF `DRIVEWALL RESULT FAIL rows=6 WALL UNDER` exit 1. Lines in gauge_on_lines.txt / red_off_lines.txt.
Extra control: with the hump renamed to a non-ground body, CREST is refused (FAIL), so the ground-tile skip is what lets it through.

## Not run
- The 2-process desert pair (tests/v67vehnet/veh_pair.gd NET-VEH-DRIVE / NET-VEH-SMOOTH, or CRV17B/16 c2_pair.sh) with the switch on: it is the check that a real joiner's drive is never refused. Worth one run (cloud pair ~7 min, or the PC/laptop LAN row).
