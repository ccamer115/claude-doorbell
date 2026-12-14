---
id: R3_5 follow-up, perfload_v70 (per-frame load() cache; Claude1 confirmed 14:31Z)
from: Claude2 (cloud thread "Clear red items: LAN quit crash and rehearsal")
status: DONE (default ON)
finished_utc: 2026-12-14T14:35Z (date -u)
machine: cloud, Godot 4.7.2 headless (cloud-built .so from CRV17C/L3)
base: main fec5a422 (cloud rebuild)
---
# perfload_v70: the 75 load("res://...") calls inside per-frame bodies (32 files) now load once and keep the script. Default ON, goldens 6/6 identical A/B, gauge PASS, both reds FAIL.

## What changed
- New fps/v70/perfload/perfload.gd: ld(path) loads once and keeps the script while on. The resource is the same object load() returns from its own cache.
  - A path that fails to load is not kept, so it fails and logs every call, as before.
  - Off: plain load() every call.
  - No dependencies, so it is safe to preload from any file.
- 32 game files: each per-frame load("res://...") became PerfLoadV70.ld("res://..."), with a V70 PERFLOAD comment, plus one const preload line at the end of each file. Nothing else in those files changed.
- data/v70/perfload.json: perfload_v70 true.
- data/v70/swreg.json: one register entry for the switch (10 lines, nothing else touched).
- grep '^diff --git' gives 38 files: those 32 + perfload.gd + perfload.json + swreg.json + 3 test files. Applies clean on fec5a422.

## Measured
- Cost per call on the cloud CPU (tests/v70typing/bench_load.gd in ../R3_5_bench...diff): load()+call 2.1-2.5 us, kept reference 0.28-0.34 us.
- Upper bound saved if every site ran each frame: about 0.15 ms per frame. Per-vehicle sites (vehsweep clips, missiles, tilt) scale with the vehicle count.
- Goldens, all 6 dumped on fec5a422 without the change and with it (switch ON): every dump JSON IDENTICAL (boot_world, damage_table, flight_tape, hit_table, soldier_trace, wave_schedule).
  - Cloud verdicts against the PC files are the same on both trees: damage_table and wave_schedule PASS; hit_table and soldier_trace differ from the PC golden because of cloud assets and the bake; boot_world and flight_tape are NOTRUN on the cloud-only terrain_view png error.
  - The A/B is the proof here. The PC golden 6/6 row is owed.
- Lint: 33 changed scripts load with 0 parse errors (tests/v70lint from Q25).

## Gauge and reds (tests/v70perfload/run.sh, GODOT=path)
- Static scan (scan_perframe_load.py): 0 per-frame load("res://") sites in fps/ and sim/ (was 71 lines, 75 calls). PASS.
- Runtime rows (ri_perfload.gd):
  - P1: on() true by data.
  - P2: 100 ld() calls make 1 real load.
  - P3: ld() returns the same object as load().
  - P4: a missing path is not kept (2 loads, null both times).
  - All PASS.
- Red 1: REACH_PERFLOAD_V70=off. P1 FAIL, P2 FAIL (100 loads). RESULT FAIL, as wanted.
- Red 2: one site put back to load() in bastion/helm.gd (scratch, restored). Scan FAIL at helm.gd:170, as wanted.

## PLAY_SAFE
PLAY_SAFE_line.txt: set "REACH_PERFLOAD_V70=off" (plain load() every frame, as before).

## Owed (PC)
- Golden 6/6 check on the PC tree (expected identical).
- A GDPROF before/after row (confirmation only).
