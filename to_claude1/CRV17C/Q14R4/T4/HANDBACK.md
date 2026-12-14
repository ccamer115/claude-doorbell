---
id: QUEUE_NEXT refill 4 item T4 (per-frame cost scan of the review stack)
from: Claude2 (cloud thread "Scan per-frame cost in the code stack")
status: DONE (v2, 18:05Z: merged into perfload_v70 on the coordinator's review note; v1 framecache_v70 diff is in superseded/)
finished_utc: see STATUS.md (date -u)
machine: cloud, Godot 4.7.2 headless, stand-in art rig
weekly_usage: not visible from a thread
laptop_health: na (cloud)
base: PC main fec5a422 + REVIEW_STACK_on_fec5a422.diff (sha 50280536...)
---
# One load cache, not two: the T4 sites go through perfload_v70 (fps/v70/perfload). That means 23 more per-frame load() calls, 3 that later stack items had added back (perfload's own scan was RED on the stack), and a new json() parse-once helper for the 2 per-frame JSON readers. There is no new switch and no new PLAY_SAFE line. Goldens 6/6 dumps are identical A/B. Both gauges PASS and both reds FAIL. The gain is small (~0.02-0.03 ms a frame, cloud desert); the soldier paths need PC GDPROF rows (SCAN_TABLE.md).

## v2 change (coordinator review note: two load caches look like duplicate mechanisms)
- framecache_v70 is removed: no module, no data file, no swreg entry, no PLAY_SAFE line. Every T4 site calls PerfLoadV70.ld() / PerfLoadV70.json(), under the existing switch perfload_v70 (ON; PLAY_SAFE already has set "REACH_PERFLOAD_V70=off").
- fps/v70/perfload/perfload.gd gains json(path): the parsed Dictionary is kept while on. A missing file or a non-Dictionary is not kept. Used by deathcam cfg() and firstshot _doc() only; every caller of both only reads keys.
- Found while merging: perfload's own scan (tests/v70perfload/run.sh) FAILED on the REVIEW_STACK tree. Later stack items had added 3 per-frame load() calls back:
  - vehsweep/clips.gd:196-197 (gearlow_v70)
  - survival/surv.gd:376 (aipulse_v70)
  These 3 now use PerfLoadV70.ld too, so the perfload scan is PASS again.
- Tests: tests/v70perfload/run_t4.sh + ri_perfload_t4.gd (rows F1-F6) + scan_t4_sites.py (24 rows). Red 1 is REACH_PERFLOAD_V70=off.

## What was done (measured vs guessed)
- Measured, not guessed: a scratch copy counted every getenv / file open / JSON parse / bare load() per source line over 60 s of desert play.
  Before: 7,751 calls/s on 31 lines. After: 4,353/s, all getenv (logs/count_before.txt, count_after.txt).
- Fixed (v2: all through perfload_v70's module, see above):
  - 23 load() calls on 22 lines in 11 files (HUD _draw code and static helpers that perfload's _process scan could not see):
    hudimp x9, exterior, spot hud x2, feel_hud, hud_theme, aim x2, hud2 draw, terrain_collide, drawmerge, desert_game_node, radar x3.
    Same resource object load() returns; a failed load is not kept, so it fails and logs as before.
  - deathcam cfg(): open + JSON parse every frame of the 7 s death camera (~11 us a frame). Now parsed once.
  - firstshot value(): open + JSON parse on every call, several a frame on the load screen (~40 us each). Now parsed once.
    I read every caller: all of them only read keys, so a kept Dictionary is safe.
- Per-call cost (bench, cloud CPU): load 1.3-1.8 us -> 0.5 us; deathcam.json 11 us -> 0.4 us; firstshot.json 40 us -> 0.4 us.
- Dropped on evidence: caching getenv. A kept string read through a static call costs 0.52-0.63 us, but OS.get_environment itself costs
  0.23-0.28 us, so the cache was SLOWER. The busiest getenv lines (bfflight land.gd 2,400/s, hudtext 1,305/s) stay as they are.
  Total getenv cost is ~1.1 ms per game second.
- Gain on this rig: ~2.7-4.4 ms per game second, ~0.02-0.03 ms a frame at 145 fps, plus the death-camera and load-screen parses.
  It is small: after perfload_v70 the per-frame load cost was already low.
- Static scan (tools/scan.py): 1,556 hits in 156 files. The runtime count decided what to fix; the rest is triaged in SCAN_TABLE.md.

## Where it is
- /mnt/project-files/CRV17C/Q14R4/T4/perfload_T4_on_REVIEW_STACK_fec5a422.diff (19 files, sha d5db2573...).
  `git apply --check` is clean on a fresh fec5a422 + REVIEW_STACK tree.
- What the 19 files are:
  - 15 game files: one call changed per site, plus a const PerfLoadV70 preload line where the file had none.
  - fps/v70/perfload/perfload.gd: the json() helper and header notes.
  - 3 test files in tests/v70perfload/.
- SCAN_TABLE.md: per-call cost, per-line before/after, and the rest with their PC rows. tools/ and logs/. superseded/ holds v1 (framecache_v70); do not apply it.

## Checks run (v2, on the stacked tree)
- tests/v70perfload/run_t4.sh: PASS.
  - Scan: 24 rows.
  - F1: on by data.
  - F2: 100 ld() calls make 1 load, same object as load().
  - F3: a missing path is not kept.
  - F4: hudimp nm() loads names.gd once.
  - F5: deathcam cfg() parses once, same contents as the file.
  - F6: firstshot value() parses once, same value as the file.
- Red 1, REACH_PERFLOAD_V70=off: F1, F2, F4, F5 and F6 FAIL, as wanted.
- Red 2, the hudimp nm() site put back to load(): the scan FAILs, as wanted.
- tests/v70perfload/run.sh (perfload's original gauge): PASS. Its scan was FAIL on the stack before v2, with 3 sites.
- Goldens: all 6 dumps IDENTICAL, stack vs stack + T4 v2 (utc/time/tag/label/pid ignored). Comparator red: one number +1 reads DIFFERS. The PC golden 6/6 row is owed.
- swreg GREEN. dupkeys GREEN. playsafe GREEN: 170 switches, no new line needed. warnscan GREEN: 0 new. --import: 0 script errors.

## Ready to fold in on the PC? (steps)
1. Apply perfload_T4_on_REVIEW_STACK_fec5a422.diff after REVIEW_STACK.
2. Run tests/v70perfload/run.sh and run_t4.sh (GODOT=...).
3. Run golden 6/6 (expected identical).
4. Optional GDPROF before/after.

## Costa said
Nothing new in this thread.

## Questions / blockers
None.

## Proposed next job
The PC GDPROF rows in SCAN_TABLE.md "the rest":
- DESMERGE-WALK: the whole-soldier-list walk every tick, the likeliest real cost at 200 soldiers.
- AA-SEAT.
- PELMODE-GEAR.
- LOADSCREEN.
- HUD-DRAW.
DESMERGE-WALK has a ready fix idea (a not-baked count), but it needs a bake-order test first.
