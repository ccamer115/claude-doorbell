# REVIEW_STACK v7b: gates and golden (cloud, Godot 4.7.2 headless)

## Gates (re_gates.sh with the v7 bat, ERRSMOKE=1), stack HEAD 82567e08
swreg, playsafe (253 switches, 0 missing off lines), dupkeys, exledger, batenv, rmflag, growscan, u5scan, deadcode, sound, hdr (0 of 228 stale),
swdoc, testskip, batdead, gaugecov (240 judged, 0 rows), comdrift, perspath, import (0 script errors), covmap (260 switches, 0 red): all GREEN.
warnscan: RED at f094252f with 6 new unused-parameter warnings from Gemini 1/2; fixed in 82567e08 (underscore prefix), rerun GREEN (0 new).
pilotlost and crewseat gauges rerun GREEN after that fix. errsmoke: GREEN (0 new code error groups).

## New gauges this cut (ON PASS, red FAIL)
stormfeel, growcap G16 (-- off), nearbudget, netcap (-- red), flightrays, engoffclear, engoffpause, gearspawn LAN pair (ON rc 0, off rc 1),
orbitalopen (ON rc 0, off rc 1), stallreview, lancewarm, bombroof, splashstarve, cockpitaim (2 reds), focusmenu, crewseat, pilotlost.

## Golden vs plain 11273cdc + v6 (same rig: stand-in gun glb in both trees)
damage_table, flight_tape, hit_table, soldier_trace, wave_schedule: SAME.
boot_world MOVES: nodes 20956 -> 20989 (+33). meshes 2154 and surfaces 2334 unchanged. Reasons (each measured with its flag off in data):
- +21 wavemix_v70 pools (v7a; Bombardier/Millipede wave slots: VehicleBody3D +7, Node3D, MultiMeshInstance3D +3, OmniLight3D +1 and Nodes).
- +7 stormfeel_v70 feel layer (2 Node, 3 AudioStreamPlayer, CanvasLayer, Control) made when the fly-in seats the player.
- +5 lancewarm_v70 warm-up nodes (owner's reason; class split matches the remaining Node/Node3D counts, total 21+7+5 = 33 exactly).
The Gemini 8/1/2 and cockpitaim folds did not move any golden (boot_world 20989 before and after).
