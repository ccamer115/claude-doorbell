# pathfix_v64: STAYS OFF, measured worse than off (2026-12-14T15:37:18Z, Claude2 cloud thread "Harden network play")
- What it is: the master switch for two soldier-path layers on the r7 hangar map (fps/v64/pathfix/loader.gd). pathfix_gate_v64 crosses wide zone links at the nearest crossing. pathfix_legcut_v64 keeps a jittered leg cut only on the same floor sheet. Both layers are true in data, but they act only when the master is on.
- Why OFF (data/v64/pathfix.json, D-V64-PATHFIX-1): "it is not green (REALMOVE 12 failing on against 9 off over seeds 1-6; ZONEPATH ORDER/TIME red on)". Turning it ON makes soldiers walk worse, which is exactly the back-and-forth Costa calls a failure.
- Scope: r7 hangar/deck zone links (fps/v61/floor/zone_map.gd, fps/merge02/brain.gd _cut_legs). This is not the desert navmesh path.
- What would flip it ON: a fix that turns REALMOVE and ZONEPATH green (a design and diagnosis job), then data true with PLAY_SAFE REACH_PATHFIX_V64=off and the ZONEPATH red.
- ON date: none planned. Proposed: retire it with the r7 hangar maps after the demo, unless Costa wants the hangar AI work.
