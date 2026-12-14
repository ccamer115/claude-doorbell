# bastiondrive_v70 + bastionnav_v70 + bastionaa_v70: ON (CRV04 D OFF-burn, 14:50Z 14 Dec, Claude2 cloud)

**Diff:** BASTION_ON_on_fec5a422.diff (sha b545e586) on PC main fec5a422 + GATES (a0f29db9). Files: data/v70/bastion.json (3 flags false -> true), data/v70/swreg.json (3 entries default true, owner Claude2). Nothing else.
**PLAY_SAFE:** REACH_BASTIONDRIVE_V70=off, REACH_BASTIONNAV_V70=off, REACH_BASTIONAA_V70=off (added to GATES_fec5a422/PLAY_SAFE_fec5a422_full.bat; playsafe_gate GREEN 141/0). swreg check GREEN.

## Gauge tests/v70bastion/g_bastion.gd (SURVIVAL_JOIN bat env, cloud, flat 0 m ground, Mammoth GB3 glbs + GB3c floor bin)
| arm | result |
|---|---|
| ON (from data) | 15 of 16 PASS; FAIL D8_rider only |
| REACH_BASTIONDRIVE_V70=off | FAIL D1-D8 (red bites) |
| REACH_BASTIONNAV_V70=off | FAIL N1-N4 (+D5/D6/D8) (red bites) |
| REACH_BASTIONAA_V70=off | FAIL A1, A2 (red bites) |

With the Rim v4 heights (not flat) N2_path_deckA and D1b_seat_clear also fail: the rig (C2-STACK note: Bastion rows need flat 0 m in the cloud). logs/.

## D8_rider gap (MEASURED, diagnosed, not fixed here)
A player standing on the bridge deck while the hull crawls is NOT carried: logs/g_bastion_D8_debug.txt shows the floor collider is AnimatableBody3D HULL (layer 516) and CharacterBody3D.get_platform_velocity() = (0,0,0) every sample; the rider stays put in the world (hull-frame z 2.6 -> -31 m). helm.gd relies on Godot's platform carry and moves the hull by setting host.global_transform; the hull bodies are AnimatableBody3D sync_to_physics=false, which here reports no platform speed. C2-STACK run 2 passed D8, so it is intermittent (timing of the transform set vs the physics step, GUESS).
Who it touches: only a second player on deck while someone else drives (LAN joiner). Single-player can't stand on deck while driving; squads ride via MammothFloor (N3/N4 PASS).
Fix candidate (not done, small, own red): carry riders in helm.drive by X1*X0^-1 only when the rider's platform velocity is zero (avoids the double carry measured earlier).
**Deciding row:** PC g_bastion D8 row + LAN joiner-on-deck row, Tue 15 Dec; if it fails there, the fix candidate ships Tue 15 Dec.
