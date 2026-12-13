# CRV17C J3: error/warning log diff, final stack vs main (cloud, 5 min desert survival)

Runs: same scratch boot (j3_run.gd: desert + survival, START_S 170, 18000 physics frames, headless, stand-ins).
- base  = 8d973774 + MAIN_895bbfae diff (~/m895)
- stack = base + I5 v3 STACK_all_v3_on_8d973774.diff (sha 61f92b37) (~/v3)
Analyzer: j3_count.py (paths normalized, art/env errors bucketed). Full output: J3_v3_vs_m895.txt.

## Result (measured)
- Totals identical: 40643 lines each (SCRIPT ERROR 37242 / ERROR 831 / WARNING 145 / art-env 2425, same in both).
- NEW in v3: 1 kind, environment only: v3 ships bin/reach_sight (sightcast_v70 GDExtension); the cloud has no linux .so, so Godot logs "Can't open dynamic library" once. Same line count overall (the generic "no GDExtension library" line drops 2 -> 1). On Windows with the DLL this line does not appear. If the DLL is missing on a PC, that is the line to look for.
- 0 new script errors, 0 gone, 0 changed counts in game code.
- Earlier pass (~/main CRV17 stack vs 8d973774): 0 new non-art kinds, SCRIPT ERROR 37242 each.

## Existing noise (in both, not from v3; info only)
- rifle.gd:297 tick (18005) and rifle.gd:95 render_frame (16321): Nil base, headless boot with no player view. Cloud-only GUESS; worth a check on a PC log.
- fx_binding_reference.gd:9/16 (1368 each): placeholder glbs in the cloud.
- combat.gd:108 belongs (124).
