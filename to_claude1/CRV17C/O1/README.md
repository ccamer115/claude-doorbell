# O1 NO-DLL CORRECTNESS: sightcast_v70 + poseguard_v70 with no new native library (13 Dec ~19:10Z, cloud). Fiction: a video game.

**Result: safe to cut without new DLLs. With reach_sight absent, or with the old reach_sight 1.0, and both switches ON, the hearing scan gives exactly 8d973774's answers (500/500 calls). The library is looked up once, never again. The log gets at most one line. poseguard_v70 is never run by the game, so with the old reach_soldier DLL it does nothing. No patch is needed.**

## What v3 changes here (read in the diff)
- fps/v68/sightnative/sightnative.gd feet(): uses C++ near_nodes only when `SightCast.live(k)`. That needs the library loaded AND version 1.1+. Otherwise it runs the same 12 Dec GDScript lines as 8d973774.
- Library absent: SightNative.kern() decides once (_kstate 2) and returns null. feet() returns the whole list, exactly as 8d973774 does. brain.gd:383 then re-tests the distance itself.
- Old 1.0 present: one `SIGHTCAST WARNING ... needs 1.1+` line, then the GDScript stand-in (= 8d973774).
- poseguard_v70: no game script makes a ReachPose or calls PoseGuardV70 (grep in logs/summary.txt). The C++ change (pose.cpp/h) only exists in a rebuilt DLL. Old DLL = old code, switch inert.
- bin/reach_sight.gdextension: v3 only ADDS linux lines. The Windows lines are unchanged.

## Gauge tests/v70nodll/nodll.gd (headless, stand-ins: 200 enemies + the player's CharacterBody3D 25 m out + a non-3D entry, 500 calls of the real feet())
| Arm | SAME (vs 8d973774 feet) | ONCE | NOHITCH (worst call) | Sight/sightcast log lines |
|---|---|---|---|---|
| base 8d973774, library absent | 500/500 | 0 re-lookups | 0.003 ms | 1 SIGHTNATIVE ERROR (+ its push_error) |
| **v3, library absent** | **500/500** | **0** | **0.004 ms** | **same 1 line** |
| base, old reach_sight 1.0 | 500/500 | 0 | 0.109 ms | 0 |
| **v3, old reach_sight 1.0** | **500/500** | **0** | **0.088 ms** | **1 SIGHTCAST WARNING** |
| v3, reach_sight 1.1 | 500/500 (C++ path) | 0 | 0.045 ms | 0 |
| RED --control=retry (decision dropped every call) | 500/500 | **FAIL: 499 re-lookups** | - | **1000 lines + 503 library lines** |
| RED --control=drop (one entry lost) | **FAIL 0/500** | - | - | - |
POSE row: poseguard_v70 reads ON, apply(null) is false with no error, and ReachPose is absent, in every v3 arm.
Not shown red in the cloud: 1.0 with the version gate forced open (--control=nogate) answers right on Linux. Its per-entry "instance binding" error on the player's body was seen only on the PC (Windows, 12 Dec). That is what the gate guards against.

## K2's "Can't open dynamic library ... reach_sight" line is harmless
- It comes from Godot's extension loader at engine start, once per run. The 5-minute K2 survival logs have the same count of reach_sight lines in base and v3 (3 each, logs in CRV17C/K2/cloud_logs). Nothing re-opens the library later (ONCE row).
- It is new in the cloud only because v3 added linux lines to reach_sight.gdextension. On Windows the lines are unchanged. On the PC with no reach_sight DLL, base prints the same line. With the existing 1.0 DLL, neither prints it.
- After it the game takes the GDScript path (SAME row). The K2 smoke flags it only because it compares the cloud trees; on the PC it is identical to base.

## Run
`godot --headless --path . --script res://tests/v70nodll/nodll.gd [-- --control=retry|drop|nogate]` → `NODLL RESULT PASS|FAIL`. Arms: library absent = no reach_sight lib in bin/. The base arms ran on a copy of the two scripts with v3's hunks reversed.
Files: O1_nodll_gauge.diff (test-only, 1 new file on v3 + 895bbfae), logs/ (each arm's log + summary.txt).
