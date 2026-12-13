# O2: PC DLL build review pack, reach_sight 1.1 + reach_soldier poseguard (cloud read, 13 Dec ~19:10Z)
Fiction: a video game. Source: 8d973774 + main 895bbfae + I5 v3 (main changes no native/ or .gdextension file). No binaries here.

## 1. What changed in native code (v3 vs 8d973774)
| File | +/- | Item |
|---|---|---|
| native/reach_sight/src/reach_sight.cpp | +27/-4 | CRV17B 1 sightcast: `near_nodes` reads `global_position` through the Variant API; a new counter; version string "reach_sight 1.1" |
| native/reach_sight/src/reach_sight.h | +6/-1 | `hear_nonnode_`, `sn_gpos_` (StringName made once in the constructor) |
| native/reach_soldier/src/pose.cpp | +72/-2 | CRV17B 2 poseguard: ObjectID per slot; `refresh_()` + `nodes_ok_()` before `pose()` / `render()` / `snapshot()`; 4 new bindings |
| native/reach_soldier/src/pose.h | +13 | `id_[18]`, `guard_` (default true), `stale_`, `skipped_`, the getters/setters |
| bin/reach_sight.gdextension | +3 | adds linux.* lines only (cloud). **Windows lines unchanged**, file names unchanged |
| bin/reach_ai.gdextension | +1/-1 | CRV17 item 10: linux.release points at the release .so. **Windows lines unchanged** |
native/reach_ai: no source change. Nothing in SConstruct or build.sh changed.

## 2. Build on the PC (its own toolchain, from native/*/build.sh)
Toolchain: `cpp_toolchain_2026-11-25` (llvm-mingw + godot-cpp + api_4.7.2/extension_api.json), the same as every earlier DLL.
```
rem Git Bash in <tree>\native\reach_sight   (set REACH_TOOLCHAIN=<...>\cpp_toolchain_2026-11-25 if the folder is not 3 levels up)
bash build.sh            -> last line "SIGHTBUILD: PASS"   (logs: build_template_debug.log, build_template_release.log)
rem Git Bash in <tree>\native\reach_soldier  (expects ..\..\cpp_toolchain_2026-11-25 next to the tree)
bash build.sh            -> last line "CPPBUILD: PASS (built: template_debug template_release)"
```
- Both run `python -m SCons platform=windows use_mingw=yes use_llvm=yes target=<t> api_version=4.7 custom_api_file=<api> -j4`.
- Output: `bin\reach_sight.windows.template_{debug,release}.x86_64.dll` and the same for reach_soldier.
- **Check the godot-cpp pin first:** `git -C <toolchain>\godot-cpp rev-parse --short HEAD` should be **c83a6514** (25 Nov). The cloud and K1 built from that pin.
  - poseguard calls `::godot::gdextension_interface::object_get_instance_from_id` (pose.cpp:66). That name exists at c83a6514 and on godot-cpp master today (object.hpp:111).
  - An older godot-cpp named it `internal::gdextension_interface_object_get_instance_from_id`. On another pin the build stops with a compile error. It fails safe, not at runtime.

## 3. Expected exports and the PE checks
- Exports: one each.
  - reach_sight: `reach_sight_init`
  - reach_soldier: `reach_soldier_init`
  - These are the `entry_symbol` lines of the .gdextension files (compatibility_minimum 4.7).
- What to check per DLL (as /mnt/project-files/CRV17B/DLL/check_pe.sh does):
  - PE32+ (Magic 020b), x86-64, DLL flag;
  - the file name is the one named in the .gdextension windows lines;
  - the entry symbol is exported;
  - no import from a non-system DLL.
- **On the PC use llvm-readobj, not check_pe.sh as is.** check_pe.sh was written for the cloud's GCC build and only allows KERNEL32/msvcrt.
  - An llvm-mingw build links the UCRT, so it imports `api-ms-win-crt-*.dll` and KERNEL32.
  - Those are system DLLs and are fine. check_pe.sh would wrongly call them "non-system".
  - The PC equivalent (llvm-mingw ships llvm-readobj):
```
llvm-readobj --file-headers --coff-exports --coff-imports bin\reach_sight.windows.template_debug.x86_64.dll
```
  Want:
  - Machine IMAGE_FILE_MACHINE_AMD64;
  - Characteristics with IMAGE_FILE_DLL;
  - exactly one export, the entry symbol;
  - imports only from KERNEL32.dll / api-ms-win-crt-*.dll / (msvcrt.dll).
  - **Any libc++.dll, libunwind.dll or libwinpthread-1.dll import is a FAIL.** The friend's PC would not have them; godot-cpp's windows tools link these statically by default (`use_static_cpp=yes`). Do not turn that off.
- Content checks:
  - `strings` on the sight DLL must show "reach_sight 1.1". The sightcast version gate refuses 1.0.
  - The soldier DLL must show `set_guard`, `get_stale` and `get_skipped`.
- Load proof (the real test): run the CRV17B/1 Windows NOERR row and the CRV17B/2 poseguard gauge with the switches ON, then each with env =off (red).

## 4. Review of the native diff (fresh read, line numbers in v3)
**reach_sight.cpp near_nodes (lines 92-124): nothing unsafe found.**
- It reads `const Variant &v = nodes[i]` for i < `nodes.size()`, so it is in range. A non-object entry is kept and counted.
- `v.get_named(sn_gpos_, valid)` goes through the engine. For a freed object the engine's validated lookup returns not valid, so the entry is kept, as the old contract says. This was measured: the CRV17B/1 FREED row passes on 1.1, while 1.0 crashed with signal 11.
- The `(Vector3)p` cast only happens after the type check.
- Minor, not a bug: `counts()` (lines 128-137) narrows the int64 counters to int32. At the hearing scan's rate, `hear_scanned_` can pass 2^31 in a long session without `reset_counts()`, and then reads negative. This is diagnostic only; nothing in play reads it. The narrowing already existed in 1.0; 1.1 adds one more counter the same way.

**pose.cpp poseguard (lines 50-96, 427-433, 868-874, 993-995): nothing unsafe found in the guarded path.**
- `nodes_ok_()` checks every slot that `pose_core` / `render` dereference without their own null test. I traced each use:
  - 0/1/2/7/8/9/10 always;
  - 3-6 when that leg kit is on (lines 336-337, 977);
  - 11/12 with kit arms (391-399);
  - 16/17 in render (885-886);
  - 13/14 and 15 already have their own null tests (796-797, 403).
- `refresh_()` uses the engine's ObjectID lookup. An ObjectID carries a validator, so a reused address can never pass as the old node. The pointer is only used after a live id.
- The input-size checks (`in.size() < 23` / `< 48`) cover the highest index each function reads (pose_core in[22], render in[47]).
- Three notes, none blocking:
  1. **The guard-off path after a stale slot.** `refresh_()` sets a freed slot's pointer to nullptr. If the guard is then switched OFF at runtime (`set_guard(false)`), the old unguarded path dereferences that nullptr where it used to dereference a dangling pointer. A crash either way. The switch is read at start (env/data), so this does not happen in play; do not add a runtime toggle.
  2. **snapshot() is const but writes** `stale_` / `n_` / `id_` through `const_cast` (line 994). That is legal here because the object is never const. But `snapshot()` must stay on the same thread as `pose()` / `render()`. Today all three are called from the main thread (posecpp2.gd), so there is no race. If the brain worker pool ever calls `snapshot()`, it becomes a data race.
  3. **Cost:** up to 18 engine lookups per call per soldier. They are cheap hash lookups; the CRV17B/2 bench measured them. Re-check on the PC only if the 200-soldier AIBUDGET row moves.
- `bind_slot_` (lines 51-55): `Object::cast_to<Node3D>` on a non-null Object can still return null for a non-Node3D; that is handled (id 0, slot empty).
  - This is the same instance-binding path that failed for CharacterBody3D in reach_sight 1.0 on the PC.
  - Here it runs once per `setup()`, on Node3D-derived bones, so it is not on the hot path. But **if `setup()` gets a CharacterBody3D (slot 16, the soldier body) and the binding lookup fails the same way on the PC, slot 16 is empty and every `render()` with the guard on is skipped** (`skipped_` climbs and soldiers stop animating).
  - It is not a crash, and it was not seen on Linux. **The PC gauge row must check `get_skipped() == 0` in a normal fight.** This is the one concrete PC-only risk in the diff.

## 5. PC order (short)
1. Check the pin (c83a6514).
2. Run `bash build.sh` in both folders: SIGHTBUILD: PASS and CPPBUILD: PASS.
3. Run llvm-readobj on the 4 DLLs with the wants above.
4. Do the strings checks.
5. Run the NOERR row and the poseguard gauge, plus a 60 s desert fight. The log must show `get_skipped()` 0 and no "Cannot find instance binding callbacks".
6. Then the reds (env off).
