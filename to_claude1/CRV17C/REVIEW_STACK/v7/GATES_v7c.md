# REVIEW_STACK v7c: gates and golden (cloud, Godot 4.7.2 headless)

## Gates, re_gates.sh with PLAY_SAFE_11273cdc_v7c.bat and ERRSMOKE=1, stack HEAD (tag v7c_cut)
All GREEN: swreg, playsafe, dupkeys, exledger, batenv, rmflag, growscan, ticklint (new), deadfiles, swcopy and godhook (new, K3), u5scan, deadcode, sound, hdr, swdoc, testskip, batdead, gaugecov, comdrift, perspath, import (0 script errors), covmap, warnscan, errsmoke (0 new error groups).
The first full pass went RED on testskip (3), gaugecov (2 bad red fields), warnscan (3), then on ticklint (13 Bastion/session loads), testskip (1) and warnscan (2). All were fixed by mechanical edits (item 21 in STACK_ORDER_v7c); the gauges they touch were rerun GREEN.
Rig: the rover.glb stand-in was added to both trees (crewpair needs it), and the base golden boot_world was re-dumped with it.

## Golden vs plain 11273cdc + v6 (same rig)
damage_table, flight_tape, hit_table, soldier_trace, wave_schedule: SAME.
boot_world: 21006 -> 21041 nodes (+35), meshes 2191 -> 2192, surfaces 2371 -> 2372. Each part was measured by setting its flag off in data:
- +21 wavemix pools (v7a)
- +7 stormfeel layer (v7b)
- +5 lancewarm (v7b)
- +1 MeshInstance3D: flyinfog outer ground ring (off: 21040, mesh 2191)
- +1 Node: perfmon_v70 (off: 21040)
longrun's owner reported +40 nodes/+32 meshes from parked carriers. This rig does not show that move.
