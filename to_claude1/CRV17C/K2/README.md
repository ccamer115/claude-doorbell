# CRV17C K2: cut-day smoke on 8d973774 + main 895bbfae + I5 v3 (cloud, 13 Dec ~19:30Z)
Fiction: a video game. Godot 4.7.2 headless, stand-in heights, no art, no native libraries. Nothing pushed.

## Result: v3 adds NO new SCRIPT ERROR, parse error or missing-resource line on any stage, with PLAY env or PLAY_SAFE env. Only one line is new: the expected reach_sight library line (see below).
Every stage ran to its end on both trees, with exit 0:
| Stage | PLAY env (sync PLAY.bat) | PLAY_SAFE env (PLAY_SAFE_K2.bat) |
|---|---|---|
| boot + menu (120 frames, paused under the menu) | DONE, 1.5 s | DONE |
| desert, 60 s of game time | DONE, ~20 s wall | DONE |
| survival from 0:00, 5 min of game time (clock 300) | DONE, ~105 s wall | DONE |
- **Compared with the same runs on 8d973774 + main 895bbfae (no v3), the only new bad line is** `Can't open dynamic library ... reach_sight.<platform>` (x1 per run).
  - Why: v3 (CRV17B item 1) gives reach_sight.gdextension a library entry for every platform. Without the library, base said "No GDExtension library found"; v3 says the file is missing.
  - **On the PC this line goes away only if the reach_sight Windows DLL from K1/CRV17B-1 is in bin/.** Ship that DLL with the cut, or this smoke flags it.
- Lines that went away in PLAY_SAFE: "BRAINTHREADS ... library did not load" x2. That is A6 brainsafe_v70 working: PLAY_SAFE's REACH_BRAINTHREADS_V66=off now really keeps the pool off.
- The cloud's own background noise is the same on both trees: about 36,000 SCRIPT ERROR lines in 5 min of survival, almost all rifle.gd muzzle light/flash nodes that are Nil because there is no art, plus Parse Errors from .tscn files that point at missing art. On the PC, with art, the absolute count should be near 0. If it is not, compare with a base run (see below).

## PLAY_SAFE gap found: 4 switches had no off line. Use PLAY_SAFE_K2.bat.
I2's PLAY_SAFE_fixed.bat was made before these 4 landed, so they ran ON in safe mode:
- REACH_SHELLAIR_V70 (main 895bbfae)
- REACH_JETKEEP_V70 (F11)
- REACH_DBSTALL50_V70 (B5)
- REACH_CRV17C_F6_SWEEPFAST (F6)

`PLAY_SAFE_K2.bat` = PLAY_SAFE_fixed.bat + those 4 `set "...=off"` lines after the last set line (CRLF kept).
- Read-back in Godot: all 4 switches read true with no env, and false with PLAY_SAFE_K2.bat.
- brainsafe_v70 stays without an off line on purpose (I2 exemption).
- Every other data/v70 bool flag has its line.

## Files
- `k2smoke_gauge_on_v3.diff`: adds tests/k2smoke/smoke.gd (test only; it applies clean on v3). Stages: menu, desert, survival.
- `smoke_run.py`: the runner (Windows or Linux, Python 3, no packages). It reads the .bat's set lines, runs each stage, and counts bad lines.
  - With `--base-out` it lists only the bad lines that the base run lacks.
  - The tree's folder is stripped from each line, so base and stack trees can sit in different folders.
- `PLAY_SAFE_K2.bat`.
- `cloud_logs/` (runner output + smoke_logs.tgz).
- Red seen failing: the runner FAILs every cloud run in absolute mode (no art lines), and flags the reach_sight line in compare mode.

## PC command list (copy, in this order; about 3 min per tree per env on the cloud, likely less on the PC)
```
rem 0) the trees: STACK = 8d973774 + main 895bbfae + v3 (+ k2smoke_gauge_on_v3.diff), BASE = 8d973774 + main 895bbfae + the same k2smoke diff
rem    copy bin\reach_sight*.dll (K1 / CRV17B-1) and bin\reach_soldier*.dll into STACK\bin before step 2
rem 1) base, both envs
python -I smoke_run.py --godot "<GODOT.exe>" --tree "<BASE>" --bat "<bats>\PLAY.bat" --out "<OUT>\base_play"
python -I smoke_run.py --godot "<GODOT.exe>" --tree "<BASE>" --bat "PLAY_SAFE_K2.bat" --out "<OUT>\base_safe"
rem 2) stack: absolute first (want 0 bad lines with art and DLLs), then only what is new against base
python -I smoke_run.py --godot "<GODOT.exe>" --tree "<STACK>" --bat "<bats>\PLAY.bat" --out "<OUT>\v3_play_abs"
python -I smoke_run.py --godot "<GODOT.exe>" --tree "<STACK>" --bat "<bats>\PLAY.bat" --out "<OUT>\v3_play" --base-out "<OUT>\base_play"
python -I smoke_run.py --godot "<GODOT.exe>" --tree "<STACK>" --bat "PLAY_SAFE_K2.bat" --out "<OUT>\v3_safe" --base-out "<OUT>\base_safe"
```
Expected on the PC:
- Each line `K2-SMOKE <stage> PASS ... SMOKE-<STAGE>: DONE`, then `K2-SMOKE RESULT PASS`.
- If the absolute run fails only on lines that base also has, that is old noise, not a v3 regression; the --base-out runs decide.
- A FAIL that names reach_sight or reach_soldier means the DLL is missing from bin\.
- Use the PC's own PLAY_SAFE.bat if it differs from the sync copy. Check it first with I2's `playsafe_gate.py`, which now must also see the 4 lines above.
