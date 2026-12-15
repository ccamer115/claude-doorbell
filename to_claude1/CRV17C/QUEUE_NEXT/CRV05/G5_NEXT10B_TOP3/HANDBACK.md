---
id: REFILL17_G5_NEXT10B_TOP3
from: Claude2 (cloud thread "Harden LAN against join spam and replays")
status: DONE
finished_utc: 2026-12-15 ~01:50Z
machine: cloud
base: 11273cdc + REVIEW_STACK v6 (cloud tree /home/user/w/c5, tag v6)
---
# CRV-05 NEXT10B written; top 3 built ON with reds, gauges and PLAY_SAFE lines (one diff, 20 files, applies clean on v6)

## What was done
List: `CRV17C/QUEUE_NEXT/CRV05/NEXT10B.md` (10 items for Dead code, Craft, Full game, Correctness, Determinism; skips DEDUP.md, NEXT10.md
and its Later list, and surv._cycle because DEDUP #7/#8 own it). Points per item are a guess (no re-score).

1. **contacttick_v70 (Determinism, tacmap3d.gd:849)**: the tactical map's contacts book (last-seen ages, heat map, flyers) stepped on summed
   render-frame time in _process, so 30 fps and 144 fps gave different step times. ON: the contacts clock is summed physics ticks and the step
   runs in _physics_process; drawing stays in _process. The old inline block moved verbatim into `_contact_step()`.
   Measured: 600 physics ticks at 30/60/144 fps give 20/20/20 steps at identical times, clock 10.000 s. Red (env off): CT2 FAILS
   (30 fps first step 0.0333 s vs 144 fps 0.0069 s).
2. **Vehicle tick split (Craft, vehicle_v58.gd:546)**: tick() now calls `_tick_crew` / `_guard` / `_tick_drive` / `_tick_guns` in the same
   order; the lines are verbatim (a python reconstruction of the new body equals v6's tick line for line; no `return` moved). Refactor, so no
   switch (U5 rule). Guard: u5scan SPLIT_MAX rows (tick 10, _tick_crew 25, _tick_drive 40, _tick_guns 30) and u5scan now scans SPLIT_MAX files
   outside fps/v70. Red: the v6 (unsplit) vehicle file -> U5SCAN RED, 4 problems. NOT measured: goldens and test_vehcrew (cloud rig: goldens
   NOTRUN from art, vehcrew fails SETUP); a PC golden run 6/6 SAME is owed.
3. **brainscan_v70 (Full game, native brain_core.cpp think())**: every worker measured every living enemy for every soldier (800 soldiers =
   320k distances a tick). ON: each worker files living soldiers into a (team, 64 m cell) grid once per tick and walks rings until the 9th
   nearest found is closer than any unscanned cell can be; falls back to the full scan when rings would cost more than the enemies.
   Same answers: gauge compares every Answer field grid on vs off on the real Pool: 200, 800, 800 in 3 knots, 800 x 3 teams, 8 over 4 km
   (fallback), 340 on a lattice with dead soldiers and 272 tie rows: 0 differ. On tie rows near_ids are not compared (brain_pool answers -1
   there and GDScript scans itself). Timing (whole think tick incl. friend_in_line/squad_think, 1 worker, cloud): 800 soldiers full 5.1-8.1 ms
   vs grid 4.4-4.5 ms (1.1-1.7x, noisy cloud CPU); 200 soldiers 0.5-0.8 ms both ways (no win at 200). Reds: `-DBRAINSCAN_RED_BOUND` (ring
   bound too far out) -> 5 rows FAIL; REACH_BRAINSCAN_V70=off -> game arm RED. Game arm (Godot 4.7.2 + rebuilt Linux .so): pool has
   set_grid/grid_stats, switch reaches it on, env off reaches it off. brains.gd guards with has_method: an OLD library keeps the full scan
   (counted "nolib").

## Where it is (CRV17C/QUEUE_NEXT/CRV05/G5_NEXT10B_TOP3/)
- `G5_NEXT10B_TOP3_on_11273cdc_v6.diff` (20 files, .uid excluded; `git apply --check` clean on a fresh v6 worktree).
- `PLAY_SAFE_11273cdc_v6_g5.bat` = v6 bat + 2 lines; `PLAY_SAFE_lines.txt`: `REACH_CONTACTTICK_V70=off`, `REACH_BRAINSCAN_V70=off`.
- `bin_linux/reach_soldier.linux.template_debug.x86_64.so` (cloud rebuild, godot-cpp c83a6514, api 4.7.2). `bin_windows/reach_soldier.windows.template_debug.x86_64.dll`
  = mingw-w64 13.2 posix cross-build (imports only KERNEL32 + msvcrt), NOT loaded on Windows yet. The release DLL is not built: owed (laptop/PC).
- Gauges: `tests/v70contacttick/run.sh`, `tests/v70brainscan/run.sh` (native part needs only g++; game part needs GODOT=). logs/ has every run.

## Checks run
swreg GREEN, playsafe GREEN 219 (both new switches OK), batenv readers GREEN 476, hdr GREEN 190, swdoc GREEN, gaugecov PASS 205,
covmap GREEN 225, u5scan GREEN (red RED 4), growscan GREEN, deadcode PASS. Both gauges GREEN with their reds failing.

## Ready to fold in on the PC?
Apply the diff after v6; rebuild reach_soldier DLLs (debug + release) from native/reach_soldier (or use the cloud cross-build after a Windows
load check); add the 2 PLAY_SAFE lines. PC rows owed: goldens 6/6 SAME (vehicle split), AIBUDGET 100/200 soldier frame row with brainscan on/off.

## Questions / blockers
None. NEXT10B #9 (brains.gd double gate) is handed to the NEXT10 #2 owner, as listed.
