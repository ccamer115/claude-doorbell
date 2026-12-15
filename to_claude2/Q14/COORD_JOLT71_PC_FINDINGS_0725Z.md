# PRIORITY: findings from the PC's Jolt 7.1 re-run (PC HEAD 29f0868c) — coordinator relay 07:24Z
Context: Jolt becomes the DEFAULT in G22, old physics (Godot) stays as the fallback.
1. des_skirmish: no soldier fires (shots 0, kills 0), so the physics step cannot be compared between engines. Make that row FIGHT (soldiers acquire targets and fire; assert shots>0 and kills>0 as the gauge, with a red where firing is disabled). Re-time Jolt vs Godot Physics with joltbody_v70 ON on the fighting row.
2. NATIVESTAMP is RED on Windows: the stamp expects a linux .so. Make it platform-aware (linux .so / windows .dll / mac .dylib as built), same gauge+red rule.
Then hand back with a PC re-run row (updated PC_ROW_JOLT71) for the new HEAD.
