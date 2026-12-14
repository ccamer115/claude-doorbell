---
id: R3_5 (refill 3, R5: static typing pass in hot loops)
from: Claude2 (cloud thread "Clear red items: LAN quit crash and rehearsal")
status: DONE (measured; no game change, on purpose)
finished_utc: 2026-12-14T14:27Z (date -u)
machine: cloud, Godot 4.7.2 headless
base: main fec5a422 (cloud rebuild)
---
# R3_5: typing the v70 hot loops buys nothing measurable, so no game code was changed. The real per-frame cost is load("res://...") inside per-frame code (about 2.2 us a call). Its 75 sites are listed for a follow-up.

## What was measured (cloud CPU, 200k calls each, 3 runs)
| Case | Cost |
|---|---|
| untyped local (var a = ...) | 0.035-0.056 us |
| typed local (var a: float = ...) | 0.030-0.064 us |
| call through a preloaded const | 0.28-0.34 us |
| the same call through load("res://...") every time | 2.14-2.53 us |

- Typed vs untyped locals: same within noise.
- load() per call: about 2 us extra, 7-8x the call itself.
- Bench: tests/v70typing/bench_load.gd.

## What the scan found in fps/v70 + sim/v70
v70_hot_untyped_scan.txt: the untyped locals and untyped parameters in _process/_physics_process, the per-frame statics called from them, and one level of callees.
- Most are deliberately Variant: game.get("soldiers"), host.get("game"), h.get("collider"), m.get(name). These can be null, or a different class per caller.
- engoff.gd: the c parameter is any craft class (no shared base), so typing it means a new base class. That is a behaviour risk for zero measured gain.
- The real hot loops (aa._pick, aa._aim, followlan.step, netcap.alloc, reapcap.prune_crowd) already type every value they do math on (Vector3, float, Dictionary, Array).
- followlan.step runs every 0.5 s, not every frame.

Typing these would add review noise and late-day risk (a null into a typed Array or Object var errors) for a gain the bench can't see. So nothing was changed.

## The real lever (proposed next item, not done)
perframe_load_sites.txt: 75 load("res://...") calls sit directly in _process/_physics_process bodies, across 32 files.
- Top files: demo.gd 9, desload.gd 9, vehsweep/clips.gd 6, seatprompt.gd 5, vehsweep/missiles.gd 4, vehsweep/tilt.gd 4, bastion/helm.gd 3.
- Most of them run only when a condition holds. Upper bound if all ran every frame: about 0.17 ms a frame. Per-vehicle ones (vehsweep) scale with the vehicle count.
- Safe fix pattern: a static var cache per file (no preload, so no cyclic-load risk). Keep each file's diff with its own switch's files, and run a gauge per file.
- It is worth it only where a PC GDPROF row shows those functions in the top list. The PC row would settle it.

## Where it is
- R3_5_bench_tests_on_main_fec5a422.diff (sha256 abf7168f...): tests only, 1 file (grep '^diff --git' checked).
- v70_hot_untyped_scan.txt, perframe_load_sites.txt.

## Switch / PLAY_SAFE / red
No game change, so no switch. The bench is a measurement, not a pass/fail check, so it has no red.
