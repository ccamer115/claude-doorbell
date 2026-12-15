---
id: CRV05-GEMINI item 10 (no native crash handler; relaunch wipes heartbeat.log)
from: Claude2 (cloud thread "Clear red items")
status: DONE (cloud); Windows crash row and DLL swap are PC rows
finished_utc: 2026-12-15 ~03:45Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# crashtrail_v70 ON: a native crash now leaves a file (minidump on Windows), a died run's log is never lost, and the C++ bound bugs Gemini named are fixed
Fiction: a video game. Base 11273cdc + v6 + v7a (cloud tree /tmp/wt_g10). Also applies on v7b (second diff). DEDUP.md: PARTLY (logkeep_v70 keeps one .prev only).

## What was done (measured in the cloud unless marked PC)
1. **Native crash guard** in reach_soldier 0.5 (`native/reach_soldier/src/crash_guard_core.cpp`, class ReachCrashGuard). The recorder arms it at boot.
   - Windows: SetUnhandledExceptionFilter writes `user://logs/crash/native_crash_<pid>.dmp` (minidump) + `.txt` (code, address, module + offset, thread, main thread yes/no, build id), then hands the crash to the filter that was there before (Godot's). dbghelp is loaded at arm time, never inside the handler.
   - Linux: sigaction (SEGV/BUS/FPE/ILL/ABRT) writes the `.txt` with a backtrace, then calls Godot's own handler, so Godot's crash print and NOTIFICATION_CRASH still happen.
   - This closes the real gap: a fault on a worker thread (brain pool, sight) never reached NOTIFICATION_CRASH, so no crash JSON was written at all.
2. **Died-run logs kept:** a run that died (no clean-exit flag) gets a dated copy `user://logs/crash/heartbeat_died_<UTC>.log` before the log is reopened. The newest 5 are kept (data `keep_died`). logkeep's single `.prev` alone loses the first crash after two relaunches.
3. **CRASHTRAIL heartbeat line** at open: `native=armed|nolib|failed`, the build id, and the newest crash files from earlier runs.
4. **C++ bound fixes (Gemini's named UB):**
   - `ReachSoldierStore.end_tick` with a negative tick wrote past the ring; it is now refused. `masks_since` starts at tick 0.
   - `nearest_k` with k < 0 is clamped.
   - `deswalk_step` with sub_m 0 or NaN gave an int64 cast of inf; it now returns ok = 0, so the GDScript step runs.
   - reach_ai `cell_key()` shifts the unsigned bits (was `cx << 32` on negative cx, which is UB before C++20). Same keys.
   - reach_ai version 2. Not stamped: NATIVE_STAMP.json never listed reach_ai (Gemini item 17).
5. **"nosha":** `tools/v70/crashtrail/stamp_build.py <tree>` writes `build_sha.txt` (git HEAD, +dirty) before a cut. It is gitignored, and export_presets already packs *.txt. `--check` exits 1 when it is missing or stale.
6. NATIVE_STAMP.json is restamped for reach_soldier 0.5 (cloud mingw builds), and bin/DLL_SHA256.txt has lines for the new DLLs.

## Where it is
- `crashtrail_v70_on_11273cdc_v6_v7a.diff` (ab42ef46, 25 files): applies cleanly on v7a.
- `crashtrail_v70_on_11273cdc_v6_v7a_v7b.diff` (0b0c5d89): the same change with docs/v70_switches.md regenerated on v7b. It applies cleanly on v7b, where the v7a diff's only conflict was the docs file.
- `PLAY_SAFE_11273cdc_v7b_crashtrail.bat` (5b0c3e54) = the v7 bat 36214d2c + `set "REACH_CRASHTRAIL_V70=off"` after LOGKEEP. The line alone is in PLAY_SAFE_line.txt.
- `dll/`: reach_soldier 0.5 (Windows debug 3e4ef7c5, release aab5c714, Linux dd14d623) and reach_ai 2 (Windows debug acf170a3, release ebb86291, Linux 9bde5abf). The Windows DLLs import only KERNEL32 and msvcrt.
- `pc/win_fault.exe` (2e06d089): the same crash_guard_core.cpp in a small exe, for the Windows row.
- `logs/`: gauge ON and the reds, both gate logs, store_unit, brain_pool_unit.

## Checks run
- `tests/v70crashtrail/run.sh` ON: **PASS 8/8**.
  - DIED: run one's log survives 3 relaunches.
  - KEEP5.
  - ARM.
  - TICK / NEARK: no crash.
  - PAIRS: C++ = GDScript west of x = 0.
  - FAULTW: worker thread, signal 11, main_thread=no, backtrace into reach_soldier, then Godot's handle_crash.
  - FAULTM: main thread, the same checks, and Godot's handler still runs.
- **Red 1** `REACH_CRASHTRAIL_V70=off`: DIED, KEEP5, ARM, FAULTW and FAULTM FAIL. Exit 1.
- **Red 2** (old reach_soldier 0.4 / reach_ai 1 libraries): ARM FAIL, then TICK kills the process with signal 11 and leaves no crash file. That is the bug as it stands today. Exit 1.
- `cellkey_ubsan.sh`: the fixed key PASSES under UBSan. Red `old`: "left shift of negative value", FAIL.
- `stamp_build.py --check`: missing file FAIL, after a write PASS.
- Gates GREEN, on v7a and again on v7b:
  - swreg, hdr, swdoc, nativestamp, dupkeys, growscan, u5scan, deadcode, perspath, gaugecov, comdrift, rmflag, flagdoc, exledger, covmap, warnscan (0 new).
  - playsafe_gate on v7b: 254 switches, 0 missing.
- Neighbours on the new .so: STORE-UNIT PASS, BRAINLAG PASS. cpp_door_unit and nav_same FAIL in the cloud on the OLD library too (no nav .bin here), so they are not caused by this change.
- Not run in the cloud: the Windows minidump. Wine 9.0 aborts at start in this container ("free(): invalid pointer"), so that is a PC row.

## PC rows owed (Tue 15 Dec)
- **CT1, DLL swap (before any native row):** copy `dll/*.dll` into `bin\`, then `python -I tools/v70/nativestamp/native_stamp.py check .`, which should be GREEN. If the PC builds its own DLLs instead (native/reach_soldier/build.sh), run `native_stamp.py stamp . reach_soldier <the 2 dlls>`.
- **CT2, Windows guard (Git Bash, 1 min):** `WINFAULT_EXE=<path>\pc\win_fault.exe tests/v70crashtrail/win_guard.sh arm`.
  - Pass: K0 + K1 each leave a .dmp starting with "MDMP" and code=0xc0000005. Exit 0.
  - Red: `... win_guard.sh noarm` FAILs.
- **CT3, in-game guard (console exe, Git Bash, 2 min):** `GODOT=<Godot console exe> tests/v70crashtrail/run.sh`.
  - Pass: 8/8, and FAULTW/FAULTM name code=0xc0000005 + a minidump. FAULTW is the brain-pool case.
  - Red: the same command with `REACH_CRASHTRAIL_V70=off` FAILs.
  - Open the .dmp once in Visual Studio or WinDbg if you have time.
- **CT4, cut:** run `python -I tools/v70/crashtrail/stamp_build.py .` before the export. Then the first boot's heartbeat shows `CRASHTRAIL native=armed build=<12 hex>/...`, not nosha.
- Goldens: no sim code changed (the C++ changes only refuse negative or NaN inputs, and the PAIRS row shows the same pairs). The existing golden 6/6 row covers it with the new DLLs.

## Not done / notes
- reach_ai is still not in NATIVE_STAMP.json (Gemini item 17). It can be added with `native_stamp.py stamp . reach_ai <bins>` once the PC holds the DLLs.
- The build loop that runs stamp_build.py automatically lives outside git (PC). Until it does, CT4 is a manual step.

## Item 6 (joinerai, FF3 thread) also edits reach_soldier: one DLL set for both (added 03:55Z)
- I6_JOINERAI changes native/reach_soldier/src/brain_pool.cpp/.h. Its native part applies cleanly on top of crashtrail (checked on v7b + crashtrail).
- `dll_with_I6_joinerai/`: reach_soldier built from crashtrail + I6 together. Windows debug 9715a2c8, release e3287448, Linux c6b76ad4. `NATIVE_STAMP_crashtrail_plus_I6.json` records those builds; use it as native/NATIVE_STAMP.json when both land.
- On that .so: crashtrail gauge PASS 8/8 (logs/gauge_on_combined_i6.txt) and BRAINLAG PASS (logs/brain_pool_unit_combined_i6.txt).
- I6's own pair gauge did not run here. This cloud tree has no soldier stand-ins (2,102 soldier.gd:157 errors before "host loaded"), so it needs FF3's rig.
- Order rule for the stack: if both land, ship the dll_with_I6_joinerai set and that stamp. If only crashtrail lands, use dll/.
