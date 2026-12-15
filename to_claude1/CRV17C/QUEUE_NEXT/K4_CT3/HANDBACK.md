# K4 CT3 FAULTW FAIL: diagnosed + fixed (cloud, 15 Dec ~10:45Z) — and the Windows-safe 0.7 set for S4 + hitnative

## Why FAULTW failed on the PC
- FAULTW faults on a **worker thread** (brain pool). The guard wrote the crash file (that is why "crash file present" showed), but the row
  also asked for Godot's "Program crashed" text in the console.
- Godot's Windows crash handler only covers the **main thread**: MSVC builds wrap `main` in `__try/__except(CrashHandlerException)`
  (platform/windows/godot_windows.cpp), MinGW builds use CRT `signal()`. A worker-thread fault never reaches it, so the console stays silent.
  On Linux Godot's signal handler is process-wide, which is why the row passed in the cloud.
- Reproduced with a stub console exe (pc/ct3_stub_fakegodot.sh, writes Windows-shaped crash files): the OLD gauge gives exactly the PC result
  (FAULTW "crash file present" FAIL, FAULTM PASS). Not a broken guard; a Linux-only expectation in the row + no console trace on Windows.

## Fix (guard + gauge)
- crash_guard_core.cpp (Windows filter): after the .txt/.dmp, print once on stderr
  `CRASHTRAIL native crash (worker thread; Godot's handler covers the main thread only on Windows): <txt path>` (main-thread variant too).
  WriteFile only, no CRT/allocation. Godot's text still follows for main-thread faults. Version string "crashguard 2".
- tests/v70crashtrail/run.sh: Windows FAULTW now needs code=0xc0000005 + main_thread=no + reach_soldier + **minidump** + the guard's console
  line; FAULTM and all Linux rows still need Godot's "Program crashed". FAIL lines now say which check failed.
- tests/v70crashtrail/win_guard.sh (CT2): K1 worker row also needs the console line.

## Checks
- Linux real crash gauge: CRASHTRAIL unit PASS, FAULTW PASS, FAULTM PASS (Godot's handler ran after).
- Stub Windows console: new guard -> FAULTW PASS; red = old guard (no line) -> FAULTW FAIL "no guard console line"; old gauge -> the PC symptom.
- Windows build compiles (mingw); DLL imports only KERNEL32 + msvcrt; the string is in the DLL and in pc/win_fault.exe.
- NOT run here: real Windows (Wine aborts in cloud). PC rows below.

## Same DLL set also fixes a Windows crash risk in S4 motionfuse + Z_SHOTS hitnative
- Both took C++ Object pointers (Object* params, Object::cast_to, get_validated_object, ObjectDB::get_instance). On the Windows DLL that hits
  "Cannot find instance binding callbacks" (the sightnative PC red). Rewritten to Variant::call/get/set only; validity via the engine's
  is_instance_valid utility. Bit-identical: MOTIONFUSE FUSE-SAME PASS (digest e9d0b111 both arms, 50,305 calls, counters same; drift red FAIL),
  HITNATIVE HIT-SAME PASS (fight e9d0b111 + rays 36f600b3; drift red FAIL). ABAB cloud: sim_step 2.55 -> 2.15 ms, _box_ray 0.73 -> 0.53 ms.
- Found on the way: v7e's systick split path never called MotionFuseV70.flush() (walk counters 0, fight unchanged). Added to _d70_store_end.
- The old S4 0.6 and Z_SHOTS 0.7 DLLs are superseded: do not land them.

## Files (stack on v7e, in order)
1. s4_motionfuse_u4_crashsym_on_v7e_WINSAFE.diff (replaces s4_motionfuse_u4_crashsym_on_v7e.diff c9e4ec29)
2. hitnative_v70_on_v7e_s4_u4_WINSAFE.diff (replaces hitnative_v70_on_v7e_s4_u4.diff 177bccb7)
3. ct3_guard_stamp_on_top.diff (guard + gauges + NATIVE_STAMP + DLL_SHA256 for the dll/ set)
   - ct3_guard_only_any_base.diff = the guard + gauge part alone (applies on 40c89b29/v7e without S4/hitnative; DLL then needs a rebuild)
- dll/: reach_soldier 0.7 windows-safe (Windows debug 63a55fb2, release 3e91077d, Linux 180d2e1d). NATIVE_STAMP src e00bad77, check GREEN.
- pc/win_fault.exe (rebuilt with the new guard) for CT2.
- PLAY_SAFE lines unchanged (REACH_MOTIONFUSE_V70=off, REACH_HITNATIVE_V70=off).

## PC rows
- CT1: copy dll/*.dll into bin\, `python -I tools/v70/nativestamp/native_stamp.py check .` -> GREEN.
- CT2: `WINFAULT_EXE=<path>\pc\win_fault.exe tests/v70crashtrail/win_guard.sh arm` -> K0 + K1 PASS (K1 shows the console line).
- CT3: `GODOT=<Godot console exe> tests/v70crashtrail/run.sh` -> FAULTW PASS "guard's console line", FAULTM PASS "Godot's handler ran after".
- WS1 (new): golden 6/6 with the dll/ set, and `grep -c "instance binding"` in the logs = 0.
- WS2: tests/v70motionfuse/run.sh and tests/v70hitnative/run.sh on the PC -> PASS (timing numbers = the real ms).
