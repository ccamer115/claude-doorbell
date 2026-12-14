# PC red item 4: sightnative_v68 turns the PC golden red (SIGHTGATE fix)

Base: the review stack (fec5a422 + REVIEW_STACK_on_fec5a422.diff). The diff also applies clean on plain fec5a422. Applying it on cdd5b0f4 is checked once the cdd5b0f4 diff lands (see STATUS.md).
Diff: `sightgate_on_stack.diff` (5 files: fps/v68/sightnative/sightnative.gd, native/reach_sight/src/reach_sight.{cpp,h}, tests/v70sightgate/{sightgate_gauge.gd,run.sh}).
PLAY_SAFE: `set "REACH_SIGHTNATIVE_V68=off"` (the line is already in PLAY_SAFE_fec5a422_full.bat; no new switch).

## Diagnosis (source read + cloud runs; the PC log was asked for and has not arrived yet, so the cause on the PC is the best fit, not yet seen)
- With sightnative_v68 ON, brain._perceive calls `ReachSight.see(direct_space_state, ...)`. In reach_sight 1.0 and 1.1, see() takes the space as `Object *` and does `Object::cast_to<PhysicsDirectSpaceState3D>`. Turning the Variant into a C++ Object makes godot-cpp look up an instance binding for the space's real class. That class is an internal engine subclass that ClassDB doesn't expose.
- That lookup is the one that failed on the PC's Windows DLL for the player's CharacterBody3D (lane fps 12 Dec: "Cannot find instance binding callbacks", 185-240 times a run). CRV17B 1 removed it from near_nodes (1.1) but left see() as it was ("same Object* pattern, note for later").
- `tests/golden/run_golden.py` NATIVE_FAIL treats any "instance binding callbacks" line as a native-library CRASH (RV-1b). If the lookup also fails on a direct_space_state, one line per think is enough to turn every golden with soldiers red, even though see() then returns -1 and the GDScript path gives the same answers.
- If the PC crash is a real hard crash inside see() instead (0xC0000005), the fix below covers that too: a 1.0/1.1 DLL never reaches see() again.
- The cloud can't reproduce the Windows binding failure: on Linux the same lookup succeeds (as in CRV17B 1).

## Fix
1. **Gate (GDScript, works on the PC today with the DLL it has):** sightnative.gd `see_ok(k)` lets native sight run only when the loaded reach_sight reports version 1.2 or newer. With an older DLL, it prints one `SIGHTGATE WARNING` line (a print, not an error, so it doesn't match NATIVE_FAIL) and sight stays on the GDScript `_can_see` path, which gives the same answers. Shadow mode is gated the same way. Hearing is unchanged (sightcast_v70 already gates near_nodes on 1.1).
2. **reach_sight 1.2 (C++):** see() takes `const Variant &space` and casts its rays with `Variant::call("intersect_ray", query)`. That goes through the engine's own dispatch, so it builds no Object wrapper and does no binding lookup. It uses the same 1.1 approach that fixed near_nodes. The rays, their order, the budget and the answers are all unchanged. version() is "reach_sight 1.2 (...)".
3. Test-only env `REACH_SIGHTGATE_MIN_MINOR=0` removes the gate (this is the red).

## Checks (cloud, Godot 4.7.2 Linux, godot-cpp c83a6514)
| Run | Result |
|---|---|
| Gauge `tests/v70sightgate/run.sh`, reach_sight 1.2 .so | **PASS 5/5** (LIVE, SAME at budget 40 and 6, GATE, NOERR, HEADRED) + NATIVEFAIL PASS (0 golden-pattern lines in the whole log): logs/green_1.2_so.log |
| RED: the old 1.1 .so in bin/ | FAIL 2/5 (LIVE refused, so SAME/HEADRED can't run); 0 NATIVE_FAIL lines, so the old DLL is now quiet: logs/red_old_1.1_so.log |
| RED: `REACH_SIGHTGATE_MIN_MINOR=0` (no gate) | GATE FAIL (the 1.1 kernel is accepted): logs/red_nogate.log |
| RED: `REACH_SIGHTNATIVE_CONTROL=nohead` | SAME FAIL (C++ 9 rays vs GDScript 15): logs/red_nohead_same.log |
| Fight harness (R23 hangar, seed 1, 40 s, 22 soldiers), 1.2 .so, sight ON | native_calls 5,186, gd_calls 0, rays 2,051, 0 NATIVE_FAIL lines: logs/fight_on_report.log |
| Same, sight OFF | gd_calls 33,092, rays 2,051. **AI log byte-identical to ON** (md5 94bc6d53...) |
| Same, SHADOW (GDScript plays, 1.2 C++ beside it) | 33,086 answers 0 diffs; 5,185 budget checks 0 diffs; hearing 0 diffs: logs/fight_shadow_report.log |
| Same, sight ON with the OLD 1.1 .so (gated) | native_calls 0, gd_calls 33,092, one SIGHTGATE WARNING, 0 NATIVE_FAIL lines (logs/fight_old11_gated_report.log). The rerun AI log is **byte-identical to OFF**. The first run drifted at tick 1532 (one state change 8 ticks early), with the Windows DLL build loading the CPU; the same code path rerun matched OFF, so that was run noise, not the gate |
The 4,971 SCRIPT ERROR lines in every fight arm (ON and OFF alike) come from the cloud stand-in bodies. They aren't sight errors.

## Windows DLL (built in the cloud, like CRV17B K1: Ubuntu mingw-w64 GCC posix, platform=windows use_mingw=yes)
`dll/` holds reach_sight.windows.template_debug/release.x86_64.dll (1.2) plus the Linux .so used for the cloud runs; hashes are in dll/SHA256.txt. Both DLLs are PE32+ with one export (reach_sight_init) and import only KERNEL32.dll and msvcrt.dll. Their 111 imports are exactly the set of the CRV17B K1 1.1 DLLs, which passed the Wine export-table check (logs/pe_imports_vs_k1.log). The full Wine-table check could not run here because Wine is not installed in this container (logs/pe_check.log). Copy both DLLs into bin\, replacing the 1.1 ones; no .gdextension edit is needed. These DLLs have not been loaded by Windows Godot (Wine can't run here). Until the PC copies a 1.2 DLL into bin\, the gate keeps sight on GDScript: the golden goes green and the answers stay the same. The DLL only brings back the native speed-up.

## PC rows owed
1. With the CURRENT PC DLL and the diff applied: `python tests/golden/run_golden.py check` with no env must have no CRASH row (sightnative ON in data), and the log should show one `SIGHTGATE WARNING`.
2. After copying dll/reach_sight.windows.template_*.dll into bin\: `godot --headless --path . --script res://tests/v70sightgate/sightgate_gauge.gd` with `REACH_SIGHTNATIVE_V68=on` must PASS 5/5. **The NOERR row on Windows is the real proof**, along with the golden check again (0 "instance binding" lines).
3. Red on the PC: `REACH_SIGHTGATE_MIN_MINOR=0` with the OLD DLL. The golden should go red the way it did before (only if you want to see the cause itself).
