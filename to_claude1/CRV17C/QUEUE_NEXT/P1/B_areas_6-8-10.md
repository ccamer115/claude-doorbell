# Blind static review: areas 6 (Performance), 7 (Memory), 8 (Threading), 10 (Determinism)
Repo /root/w/m40 at HEAD 40c89b29 (static trace only, no Godot runs). Bar: Desert Firebase survival, PC host + 6 LAN clients + 200 live soldiers, AAA ship bar.

| Area | Score |
|---|---|
| 6 Performance engineering | 3/10 |
| 7 Memory | 4/10 |
| 8 Threading | 5/10 |
| 10 Determinism | 6/10 |

## 6 Performance engineering: 3/10
The 200-soldier target is not configured or shown. The live ceiling is 140, and moving it to 200 is listed as "waits on the PC survival host row". The sim is GDScript per node: each soldier is a CharacterBody3D with its own `tick` + `move_and_slide` + `_process`, and a wave of 6 added about 451 nodes (about 75 per soldier). The renderer is `gl_compatibility` with the shader cache turned off, which caps both GPU throughput and first-draw hitching on a PC host. There are real counter-measures: a team-grid brain scan, a ray budget per tick, crowd MultiMesh for far soldiers, half-rate far soldiers, a perfmon ring. But per-tick hygiene debt is baselined, not paid: 424 rows of per-tick `load("res://...")`.
- data/v70/survadmit.json:7 (`total_max: 140`) and the `_doc_total_max_200` note: 200 is unproven.
- project.godot:43 `renderer/rendering_method="gl_compatibility"`; project.godot:46 `shader_compiler/shader_cache/enabled=false`.
- fps/v66/spawnhitch/spawnhitch.gd:2-3: measured 656/443 ms frames on unpause, "a wave of 6 ... 48/59 ms frames, +451 nodes". At :105-112, `_process` calls `load()` on its own script four times.
- fps/merge02/director.gd:931-1035: the serial GDScript loop over every soldier (`s.tick`) at 60 Hz, with only the 30 Hz FLOORWALK halving. fps/merge02/soldier.gd:401-510 is the per-soldier tick (move_and_slide, slerp aim, weapon tick done twice at 30 Hz).
- tools/v70/ticklint/baseline.tsv (424 lines): per-tick `load()` sites kept as debt. Example: fps/merge02/brain_base.gd:319.
- Positives: native/reach_soldier/src/brain_core.cpp:175-218 (grid ring scan), fps/merge02/director.gd:934 (RayBudget per tick), fps/v70/perfmon/perfmon.gd:7-12.

### Cheapest 3 moves (each at least +1)
1. **Turn the shader cache on and warm it.** In project.godot:46, set `shader_cache/enabled=true`. Effort: 1 line, plus a re-run of the existing wfxwarm/soldierwarm warmups.
2. **Run and commit the 200 row.** Set `total_max` to 200 in data/v70/survadmit.json, run the existing perfmon (p50/p99/hitches) on the PC survival host with 6 joiners, and commit the numbers next to the setting. Without a measured row the bar is not met by construction. Effort: half a day of runs.
3. **Pay the per-tick load() debt on the hot path.** Replace the ticklint baseline rows in director/soldier/brain*/survival with `preload` consts or `PerfLoadV70.ld()`. Start with the 45 `tick` rows and spawnhitch.gd:105-112. Effort: about 1 day, mechanical, and ticklint already gates regressions.

## 7 Memory: 4/10
Memory control is reactive. The fix for unbounded growth is a cap module bolted on afterwards: GROWCAP lists 16 collections (kill logs, seen_dead maps, per-vehicle shadow lists) that grew with no erase on any path. These are pruned on wall-clock intervals and sit next to sharecap/tilecap/reapcap/netcap, which signals ownership problems rather than design. Soldiers are never pooled. Every death ends in `queue_free` after 14 s, and every wave builds new nodes (about 75 per soldier), so survival churns tens of thousands of nodes. Pooling exists only for tracers, bolts and fx records (HOTALLOC). The native store reuses slots with generation counters, which is good. The worker brains allocate hash maps and vectors on every think.
- fps/v70/growcap/growcap.gd:7-24: 16 collections listed as unbounded growers (for example "+1,518 in 8 min", "+253 in 8 min"). :17/:95 prune on wall clock.
- fps/merge02/director.gd:1019-1024: dead soldiers are `queue_free`d (no pool). The same pattern is at :234/:297/:330/:912.
- fps/v70/hotalloc/hotalloc.gd:9-15: pooling limited to bolt/tracer fallbacks and effect records.
- native/reach_soldier/src/brain_core.cpp:123-141: every worker rebuilds `unordered_map` squads and cells over all n soldiers on every snapshot. :232 builds a per-soldier `idx` map that is never used, and per-soldier `contacts`/`live`/`order`/`shooters` vectors.
- native/reach_soldier/src/soldier_store.h:40-75: flat SoA store with a free list and `gen_` (uint32) slot reuse (positive).
- tests/v70memx3/deepscan.gd:1-5: a count-only leak scan exists, but it makes no byte claims.

### Cheapest 3 moves (each at least +1)
1. **Pool soldier nodes.** At the reap site (director.gd:1019-1024), park dead soldiers instead of freeing them. Have `spawn()` reuse a parked node of the same type, reset through `setup()`, the same way HOTALLOC does for tracers. Effort: 1-2 days, with care around ids and RNG streams.
2. **Cut the worker allocations.** Hoist the squads/cells maps in brain_core.cpp out of the per-worker `think()`: build them once per publish, in `publish()` or by worker 0 before a barrier, or keep them as reusable members. Delete the unused `idx` at :232. Reserve the per-soldier vectors. Effort: about 2 hours.
3. **Bound collections at the source.** Turn the GROWCAP logs (G1-G5) into fixed-size ring buffers where they are declared, and erase the dead-key maps (G6-G11) on the owner's `tree_exiting`, not by wall-clock prune. Then retire growcap as a module. Effort: about 1 day.

## 8 Threading: 5/10
There is one real worker system. ReachBrainPool runs 3 std::threads, and the include list is limited to the standard library and gated (BRAINSAFE), so workers cannot touch the engine. Lock discipline is correct as far as I traced: `cur_` is immutable while `busy_`, each worker writes its own slice of `work_`, the swap happens under `m_`, and stop joins. Everything else is serial on the main thread: 200 soldier ticks, move_and_slide, pose, sight raycasts through `Variant::call`, and ENet. Threads are otherwise used only for `ResourceLoader.load_threaded_*`. The main thread can block in `wait_for` for up to `tick_fault_ms` (100 ms) on every publish tick when the pool stalls, which turns a worker fault into a 100 ms hitch every 3 ticks. Workers also duplicate O(n) setup work.
- native/reach_soldier/src/brain_core.cpp:42-60 (publish: swap under lock, newest wins), :78-113 (run loop; `threads_.size()` is read unlocked at :89, which is safe only because start/stop join first), :72-75 (`wait_for` blocks the caller).
- native/reach_soldier/src/brain_core.h:1-3: std-only include rule. data/v66/brains.json:13 `workers: 3` is fixed and not derived from the core count.
- fps/v66/brains/brains.gd:82-93: the main thread waits on `pool.wait_for(prev, 100 ms)`. :216 `_fixlag_take` comes before every publish.
- native/reach_sight/src/reach_sight.cpp:27-33: every sight ray runs on the main thread through `Variant::call("intersect_ray")`.
- native/reach_soldier/src/brain_core.cpp:123-141: each of the 3 workers rebuilds the full squad and grid maps (3x redundant serial work inside the parallel phase).

## 10 Determinism: 6/10
Determinism was engineered on purpose. Every gameplay RNG is a seeded RandomNumberGenerator derived from `seed_used`/ids. Brain answers are chosen by tick, not by wall clock (BRAINMISSTICK). Native code is built with `-ffp-contract=off -fno-fast-math`. Warm-up ghosts take no ids. A replay gauge compares per-tick state hashes across 3 loaded concurrent runs with a red control. Remaining holes:
- **Fault path:** a stuck pool (over 100 ms) makes later answer sets timing-dependent, because `publish` while busy replaces `next_`.
- **Fallback path:** the C++ friend-in-line check uses float maths and the comment says it is "not bit-exact with GDScript", so a machine without the DLL plays a different fight.
- **Name-based seed:** base guns seed from `hash(String(name))`.
- **Unseeded global RNG:** a few calls remain (fx only).
- **Physics:** GodotPhysics `move_and_slide` is not cross-machine deterministic. This is acceptable only because LAN is host-authoritative.

Evidence:
- fps/v66/brains/brains.gd:59-98: tick-decided answer set; miss only on fault. native/reach_soldier/src/brain_core.cpp:52-56: newest-wins drop when busy.
- native/reach_soldier/src/brain_core.cpp:278-280: friend_in_line "float maths, not bit-exact with GDScript's double locals".
- fps/merge02/soldier.gd:129, fps/merge02/director.gd:178, fps/merge02/squad.gd:61: seeded per-entity streams. fps/merge02/director.gd:887-891: ghosts keep ids and RNG streams the same.
- fps/v67/survival/baseguns.gd:75: seed from the node name. fps/v66/enginedmg/engines.gd:246 and fps/v66/vulghost/vulengines.gd:136: global `randf` (fx only).
- tests/v70replay/replay_gauge.py:1-20: same-seed loaded replay gauge with a red control. native/reach_soldier/SConstruct:9: fp flags.
