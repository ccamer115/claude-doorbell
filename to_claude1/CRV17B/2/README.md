# CRV17B item 2: poseguard_v70 (ReachPose checks its 18 node pointers by ObjectID). Fiction: a video game.
Claude2, cloud, 13 Dec ~17:40Z. Base main 8d973774 (b0b31650 + main_from_b0b31650.diff + ac57a0e2_to_8d973774.diff). Nothing pushed.
Diff `2_poseguard_v70_on_8d973774.diff` applies clean on 8d973774; it touches no file of the CRV17 / CRV17B stacks (no overlap).

## Diagnosis (read first)
- `native/reach_soldier/src/pose.h:33` `Node3D *n_[18]` is filled once in `setup()` / `set_gun()` and dereferenced 21 times in `pose()`, `render()`, `leg_kit()`, `arms()`, `snapshot()` with no liveness check. Freeing any bound node (the gun `n_[15]` on a weapon swap, the torso branch, the soldier body) leaves a dangling pointer.
- Measured on the UNPATCHED library (Linux build of the same source, gauge below): after the gun is freed, `render()` writes into freed memory with no error (silent corruption); after the torso branch is freed, the next `render()` crashes the process with **signal 11**. So the CRV-02 risk is real.
- **But nothing on main 8d973774 calls ReachPose.** `grep` over every .gd/.json/.bat: zero `ReachPose` / `ClassDB.instantiate("ReachPose")` users; the POSECPP_V68 GDScript side (`fps/v68/cppb/posecpp2.gd`) never landed on main. The class is only registered in the shipped reach_soldier DLL. So the 26 Dec build cannot hit this crash today; the fix makes the class safe before anyone wires it in.

## Fix (switch poseguard_v70, default ON)
- pose.h/.cpp: each slot keeps its `ObjectID` next to the cached pointer (`bind_slot_`). Before every `pose()`, `render()` and `snapshot()`, `refresh_()` asks the engine whether each id is still alive (`object_get_instance_from_id`, the engine-side half of `ObjectDB::get_instance`). A freed slot becomes nullptr (counted in `get_stale()`). If a node the call dereferences without its own null test is gone (Hips, LegL/R, Torso, Head, ArmL/R; shins/feet when the leg kit is on; forearms when kit arms are on; soldier + model for render), the call writes nothing and returns the current state (counted in `get_skipped()`). The gun and leg meshes already had null tests, so a freed gun only clears its slot and the rest of the pose still runs.
- Also under the guard: `pose()` needs `in.size() >= 23`, `render()` needs `>= 48` (it read `in[47]` unchecked).
- New methods: `set_guard(bool)`, `get_guard()`, `get_stale()`, `get_skipped()`. C++ default = guarded.
- Switch: `data/v70/poseguard.json` flags.poseguard_v70 = **true**; reader `fps/v70/poseguard/poseguard.gd` (`PoseGuardV70.on()`, `PoseGuardV70.apply(rp)`); env `REACH_POSEGUARD_V70=on|off` wins; **=off = the red** (old raw pointers). Any future caller of ReachPose calls `PoseGuardV70.apply(rp)` after instantiate. With an old DLL (no `set_guard`) `apply()` returns false and changes nothing.

## Gauge `tests/v70poseguard/poseguard.gd` (measured, Godot 4.7.2 Linux headless, reach_soldier built for Linux from this source with godot-cpp c83a651)
Real ReachPose, an 18-node stand-in rig in the tree, nodes freed with `free()` while bound, 400 node allocs after each free to reuse the memory.
| Row | Green (env unset, data ON) | Red (REACH_POSEGUARD_V70=off) | Unpatched library |
|---|---|---|---|
| LIVE all nodes alive | PASS stale 0, hips_y 0.869 written | PASS | PASS |
| GUN freed (CRV-02 case) | PASS stale 1, skipped 0, pose still ran | **FAIL stale 0** (wrote into freed memory) | **FAIL** |
| TORSO branch freed | PASS stale 7, skipped +2, hips untouched | **crash, signal 11** | **crash, signal 11** |
| SNAP freed slots read empty | PASS 7 empty | not reached | not reached |
| BODY soldier freed | PASS stale 18, skipped +1 | not reached | not reached |
Green `POSEGUARD RESULT PASS rows=5` exit 0. Red exit 134 (no RESULT line = FAIL). Logs: gauge_green.log, red_off.log, base_unpatched.log.
Class check of the patched library: ReachSoldierKernels (crowd_fill), ReachBrainPool, ReachNavGrid, ReachSoldierStore, ReachCapsules, ReachPose all present.

## Cost (measured, `tests/v70poseguard/bench.gd`, 200 rigs x 300 render calls, guard on/off alternating, 3 runs)
Extra 0.013 / 0.128 / 0.142 us per call = about **3-28 us per frame at 200 soldiers** (render itself ~2.5-3 us per call here). A first version that used the full `ObjectDB::get_instance` cost 0.33-0.50 us per call (66-100 us/frame); it was cut to the engine-side lookup only.
These are Linux cloud numbers on a stand-in rig; official perf numbers stay on the PC.

## Needs a Windows DLL build (not done here; stop point per the job)
The game loads `bin/reach_soldier.windows.template_*.x86_64.dll`; the guard only exists after a rebuild. Exactly:
1. Apply the diff on the PC/laptop tree (it changes `native/reach_soldier/src/pose.cpp` and `pose.h` plus 4 new files).
2. Copy `native/reach_soldier` into the toolchain scratch layout per `native/README.md` (two levels below Experiments, next to `cpp_toolchain_2026-11-25`), run `bash reach_soldier/build.sh` (llvm-mingw, godot-cpp c83a651, api_4.7.2; builds template_debug and template_release, flags -ffp-contract=off -fno-fast-math unchanged).
3. Class check (the 6 classes above), copy both DLLs to `bin/`, update `bin/DLL_SHA256.txt`.
4. Run the gauge on Windows: `godot --headless --path <tree> -s res://tests/v70poseguard/poseguard.gd` (expect PASS rows=5) and once with `set REACH_POSEGUARD_V70=off` (expect GUN FAIL or crash). The golden soldier traces are untouched in practice (no main script uses ReachPose), but rerun POSE2-SAME / RENDER-SAME if that lane gets revived.
If the DLL is not rebuilt for the 5 pm cut, nothing changes in play (no caller, old DLL ignores the switch).

## Not done
- No Windows DLL build (needs the laptop/PC toolchain).
- No full-game run (nothing in the game calls ReachPose).
