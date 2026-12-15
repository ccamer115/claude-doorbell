---
id: JOLT71-PC (PC findings 07:25Z, PC HEAD 29f0868c / main 40c89b29)
from: Claude2
status: DONE
finished_utc: 2026-12-15 08:35Z
machine: cloud (tree /home/user/w/p40 = 11273cdc + MAIN_11273cdc_to_40c89b29, native libs rebuilt for linux)
---
# The desert row now fights, Jolt + joltbody ON is 3 % faster than Godot Physics on it, and NATIVESTAMP is platform-aware

## Diff
`jolt71pc_on_40c89b29.diff` (sha b105bcabfaf3, 4 files, applies clean on 40c89b29). Tests/tools only, no game code.
- `tests/v66desert/des_skirmish.gd`: `--fight` (sides start 120 m apart, unless `--close=` is given) prints
  `DESKIRMISH-FIGHT: PASS|FAIL (shots N, kills K ...)` and fails the run unless shots > 0 and kills > 0. Red: `--control=nofire`
  (every soldier's weapon is held in reload). In fight mode DESWALK-PROGRESS is info only, because squads stop to fight.
- `tools/v70/nativestamp/native_stamp.py` (switch NATIVEPLAT, `REACH_NATIVEPLAT_V70=off` = old rule = the red): `check` wants only the
  stamped binaries of the platform it runs on (.dll windows, .so linux, .dylib macos; `--platform=<p>` to check another machine's cut).
  Another platform's binary that is absent is skipped and counted ("N other-platform builds not checked"). If it is present it is still checked.
  No binary at all for this platform is RED. The selftest adds 5 cases.
- `tests/v70joltbody/PC_ROW_JOLT71.bat` and `.sh` v2: new C0 (fight gauge + red), C timing now uses `--fight`, and new E (nativestamp check, red, selftest).

## Why the PC saw shots 0, kills 0
The old row started the squads 2.5 km apart on the kilo route. In 120 s they walked about 150 m, so nobody ever saw an enemy.

## Measured (cloud, headless, --fixed-fps 60, n=100, 120 s, seed 1, ABAB)
| arm | frame mean A / B | p95 A / B | shots | kills |
|---|---|---|---|---|
| Godot Physics | 8.17 / 8.19 ms | 16.03 / 16.35 | 2455 | 76 |
| Jolt + joltbody ON | 7.91 / 8.01 ms (0.97x) | 15.75 / 15.70 | 2455 | 76 |
| Jolt, joltbody OFF (red) | 8.59 / 8.56 ms (1.05x) | 16.58 / 17.48 | 2455 | 76 |

All six runs printed DESKIRMISH-FIGHT: PASS. The fight is identical on both engines (same shots and kills), so the timing compares like with like.
- C0 gauge 60 s: PASS (shots 1844, kills 64), rc 0. Red `--control=nofire`: FAIL (shots 0, kills 7 from non-gun damage), rc 1. 0 script errors.
- NATIVESTAMP (cloud scratch copy, where the cloud's own .so builds were added with `stamp --add --builder cloud`): GREEN, "2 other-platform
  builds not checked". Red `REACH_NATIVEPLAT_V70=off`: RED (windows DLLs missing). Selftest: GREEN.
  The cloud build stamps are NOT in the diff, because the PC's DLLs are the ones that ship.

## PC re-run (on the new HEAD with this diff applied)
`set GODOT=...` then `tests\v70joltbody\PC_ROW_JOLT71.bat` (about 30 min, quiet PC). Expect:
- A/B: as before (JOLTBODY PASS, red FAIL JB-STATIC; GOLDENENGINE PASS, red FAIL).
- C0: DESKIRMISH-FIGHT: PASS with shots in the thousands and kills > 0; the nofire red is FAIL with shots 0.
- C: Jolt ON frame mean <= 1.05x Godot (cloud 0.97x; a guess for the PC is Godot ~3-4 ms, Jolt ON within +-5 %). Jolt OFF should be a few % slower (cloud 1.05x).
- D: goldens as before.
- E: NATIVESTAMP GREEN on Windows ("... other-platform builds not checked"); red RED; selftest GREEN.
  If E is RED with "not a recorded build", the PC's DLLs were rebuilt: `stamp . <lib> --add --builder pc bin\<lib>.windows.*.dll`, then check again.

## Logs
`logs/`: ABAB runs (`godot_A.txt` ... `jolt_off_B.txt`, `out.txt`, `run.sh`), C0 on/red, E check/red/selftest.

## Rebased on v7d (added 09:20Z)
v7d's N16 nativepin also edits native_stamp.py, so the 40c89b29 diff does not apply on v7d. **Use `jolt71pc_on_v7d.diff` (sha 01b3c4127df2)**
on 40c89b29 + REVIEW_STACK_v7d (76c7ad88). It is the same change hand-merged: N16's unstamped-library and DLL_SHA256 checks are kept, and the
NATIVEPLAT selftest cases run before N16's. Selftest: GREEN. Cloud scratch check: GREEN for all 3 libs (reach_ai too), with "2 other-platform
builds not checked" (logs/E_nativestamp_v7d_cloud_scratch.txt). Red REACH_NATIVEPLAT_V70=off: RED.
