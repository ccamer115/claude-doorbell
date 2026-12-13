# CRV17B item 1: reach_sight near_nodes cast bug (sightcast_v70)

Base: main 8d973774 (b0b31650 + STACK_CHECK/main/main_from_b0b31650.diff + MAIN_8d973774 diff). The patch `sightcast_v70_on_8d973774.diff` (git apply -p1) applies clean there. No CRV17 or CRV17B patch touches these files.
Switch: data/v70/sightcast.json `flags.sightcast_v70 = true` (ON in data). Env `REACH_SIGHTCAST_V70=off` = the red, and the PLAY_SAFE value. Reader: fps/v70/sightcast/sightcast.gd.
Status: C++ fix written, Linux .so built and gauged in the cloud. **The Windows DLLs are not built: that is laptop work (steps below).** Until the 1.1 DLL ships, the switch does nothing: an old 1.0 DLL is refused by a version check, and hearing stays on the 12 Dec GDScript stand-in (one SIGHTCAST WARNING line).

## Diagnosis (source read + Linux repro)
- reach_sight 1.0 `near_nodes` did `Object *ob = nodes[i]; Object::cast_to<Node3D>(ob)`. Turning a Variant into a C++ Object needs a godot-cpp instance binding for the object's engine class. On the PC (lane fps 12 Dec, fps_09/fps_11) that lookup failed for the player's CharacterBody3D. `ob` came back null, and `nd == nullptr` counted as **keep**, so every entry was kept, with one error and a backtrace per call.
- **The review's "false alerts map-wide" claim is wrong.** brain.gd:384 re-tests `distance < feet_m` on every entry feet() returns. Over-keeping only wastes the scan and floods the log; it never alerts anyone wrongly.
- **It is not live on main.** Since 12 Dec, sightnative.gd feet() runs a GDScript stand-in and never calls the C++ (hearnative_v68 is ON in data, but no Object reaches the DLL). So the risk today is the dormant C++ plus a native path that saves nothing.
- **Not reproduced on Linux.** The 1.0 source, built here with the pinned godot-cpp c83a6514 (which walks parent classes through the engine ClassDB), gives the right answer for CharacterBody3D with 0 errors. The PC failure is probably down to the Windows/llvm-mingw build, but that is a guess. 1.1 removes the wrapper altogether, so it can't hit that failure on any build.
- **Extra finding (measured):** 1.0 crashes (signal 11, then hangs) when a freed object is in the list. 1.1 keeps the freed entry and does not crash.

## Fix
- native/reach_sight 1.1: `near_nodes` reads each entry with `Variant::get_named("global_position")`. It never builds an Object wrapper, so no instance binding is looked up. The rule stays the same: keep an entry if it has no Vector3 global_position (not a Node3D, or freed) or if its distance is < r + 1 cm. Only engine Node3Ds have a Vector3 global_position. A script object that declares one would be dropped past r, and the caller's re-test drops it anyway, so the hearing result is identical. `counts()` gets an 8th value (kept as not-Node3D). `version()` = "reach_sight 1.1 ...". `see()` is untouched: sightnative_v68 is OFF, but it has the same `Object *space` cast pattern (note for later).
- fps/v68/sightnative/sightnative.gd feet(): if `SightCast.live(k)` (switch on and DLL 1.1+), it calls `k.near_nodes`. Otherwise it runs the 12 Dec GDScript stand-in unchanged. New stat `hear_cpp`. The hear_half red control (REACH_SIGHTNATIVE_CONTROL=hear_half) works again on the C++ path.
- bin/reach_sight.gdextension: linux.editor/debug lines added for cloud runs. The Windows lines are unchanged.

## Gauge: tests/v70sightcast/sightcast_gauge.gd (headless, about 2 s)
It puts one of each body type an enemy list can hold (CharacterBody3D x5, RigidBody3D, VehicleBody3D, Area3D, StaticBody3D, AnimatableBody3D, Node3D, Node, Node2D) at known distances, including +1 cm edge cases. It then runs feet() and near_nodes against the GDScript reference.
| Run (Godot 4.7.2 Linux) | LIVE | SAME | FILTER | FEET | NOERR | HALF | FREED | Verdict |
|---|---|---|---|---|---|---|---|---|
| 1.1, full tree 8d973774 + patch | P | P | P (13 scanned, 7 kept) | P | P (0 errors) | P | P | **PASS 7/7** |
| 1.1, mini project | P | P | P | P | P | P | P | PASS 7/7 |
| RED env REACH_SIGHTCAST_V70=off (full tree + mini) | F | P | F | F | P | P | F | **FAIL 3/7** |
| RED old 1.0 .so (same source as the shipped DLL) | F (version refused) | P | F | F | P | P | F (skipped) | **FAIL 3/7** |
| RED REACH_SIGHTCAST_CONTROL=fakeerr (planted binding error) | P | P | P | P | F | P | P | **FAIL 6/7** |
HALF is the planted failure for SAME: radius halved, the 5 m body is dropped, and the comparison sees it.
Also on the full tree: 0 parse errors after --import, and native_probe shows ReachSight loaded (the reach_soldier/reach_ai misses are expected: no Linux .so for them in the cloud).
Not run: a desert soldier run with hearing on. The cloud tree has no nav_soldier.bin, so des_skirmish fails DESWALK-MODE before any fight.

## Cost (measured in the cloud, Linux, 200 entries, 2,000 scans; logs/bench_near_nodes.gd; noisy runs)
GDScript stand-in 27-39 us/scan; C++ 1.1 11-15 us/scan (about 2.5x faster); 1.0 8.6 us/scan (but broken on the PC). Adding an `is_class("Node3D")` call per entry made it 48-51 us (slower than GDScript), so it was dropped (see the rule note above). PC numbers are not measured.

## Laptop / PC steps (Windows DLL)
1. Apply the diff on the laptop tree (main 8d973774 + CRV stack).
2. `bash native/reach_sight/build.sh` (llvm-mingw + godot-cpp c83a6514, api_4.7.2). It must print SIGHTBUILD: PASS and gives reach_sight.windows.template_debug/release.x86_64.dll. Copy both into bin/ and write their sha256 in bin/DLL_SHA256.txt / native/README.md.
3. `godot --headless --path . --script res://tests/v70sightcast/sightcast_gauge.gd` must give PASS 7/7. **The NOERR row on Windows is the real proof** (the CharacterBody3D error only ever showed there). The red is REACH_SIGHTCAST_V70=off, which must FAIL.
4. Optional: in the survival host run, check the log for 0 "Cannot find instance binding" lines with the switch ON.
5. PLAY_SAFE.bat: `set "REACH_SIGHTCAST_V70=off"`.

## Files
- sightcast_v70_on_8d973774.diff (7 files: native/reach_sight/src/reach_sight.{cpp,h}, fps/v68/sightnative/sightnative.gd, fps/v70/sightcast/sightcast.gd, data/v70/sightcast.json, tests/v70sightcast/sightcast_gauge.gd, bin/reach_sight.gdextension)
- reach_sight.linux.template_debug.x86_64.so (cloud build of 1.1; Linux only, for cloud gauges)
- logs/ (every gauge run above, plus the bench script)
