# Blind static review: areas 6, 7, 8, 10 (repo /root/w/v7r @ HEAD b41d8750 "v7b")

Bar: Desert Firebase survival, 26 Dec 2026; AAA shipping bar, PC host + 6 LAN clients, 200 live soldiers.
Method: static source trace only, no Godot runs. Every failure case below is a conditional deduction. Refs are path:line (one-based) at HEAD.

| Area | Score |
|---|---|
| 6. Performance engineering | **5 / 10** |
| 7. Memory | **6 / 10** |
| 8. Threading | **7 / 10** |
| 10. Determinism | **6 / 10** |

---

## 6. Performance engineering: 5/10

**Finding.** There is real budget work here. Sight rays have a count budget (`RayBudgetV70`), path searches have a count budget, far soldiers step less often on the desert (`desfar`), particles are batched in MultiMesh, the effects have caps, and PerfLoad caches `load()` calls in the frame loop. But the simulation of up to 200 soldiers is still mostly GDScript at 60 Hz, called from the main thread, with per-call allocation patterns in the hot path. Effect nodes are created and freed for every shot and are not pooled. The project ships on the `gl_compatibility` renderer with the shader cache disabled. About 1,830 runtime `load("res://…")` calls remain, and only 95 go through the PerfLoad cache. Nothing in the tree shows that 200 live soldiers fit a frame budget. The survival cap is 80 Amalgam (+20 "stale" uncounted + troops aboard + Marines), and the 200-soldier figures appear only in comments.

**Evidence.**
- `project.godot:43` `renderer/rendering_method="gl_compatibility"`, `project.godot:46` `shader_compiler/shader_cache/enabled=false`. Every launch recompiles shaders, and the hand-made warm-ups in `fps/merge02/director.gd:857-892` and `fps/systems/effects.gd:503-512` work around that.
- `fps/merge02/director.gd:460` `enemies_of()` builds a cache key with `"%s|%d|%d|%d" % [...]` on **every call**, so each caller allocates a string each tick just to hit the cache. `director.gd:486-491` `allies_of()` allocates a new Array on every call (`fps/merge02/brain.gd:325`).
- `fps/merge02/director.gd:686-709` `_update_bolts`: per bolt per tick it builds a new `Array[RID]` (`_shot_exclusions`, `:519-526`), a new `PhysicsRayQueryParameters3D`, and a `game.fx.stamp()`. `fps/systems/effects.gd:229-232` `stamp()` allocates a 13-key Dictionary per particle and calls `pop_front()` (O(n) over 1,100) when full.
- `fps/merge02/director.gd:657-678` `_bolt_node` fallback: a new `SphereMesh` + new `StandardMaterial3D` per bolt (unique material, no batching). `:641-655` `_tracer` fallback: a new `BoxMesh` per tracer. `fps/v58/b8rest_v58.gd:57` does `FileAccess.file_exists(manifest)` (a disk stat) on every effect `_make`. `:139-142` makes a new holder node per NPC bolt. `:70-75` `_live_count` is a linear scan called on every effect request.
- `fps/systems/effects.gd:476-505` `render_frame()`: up to 1,100 GDScript iterations per frame, each with two RenderingServer calls (`set_instance_transform`, `set_instance_color`) instead of one `multimesh.buffer` upload.
- `fps/systems/demo.gd:784,798` `_desert_idle_v66` runs per vehicle per physics tick with 2-3 uncached `load()` calls each. `fps/v67/vehnet/vehnet.gd:506,524` runs `load()` per vehicle row per peer per snapshot (6 peers × 20 Hz).
- `fps/v61/perf/soldier_cost.gd:57` the frustum and camera-distance test runs for every soldier every tick, and `fps/merge02/soldier.gd:442-446` then throws the result away under the 30 Hz soldier clock (`hm_v59 = 0`), so the work is wasted on the desert.
- `data/v67/survival_waves.json:97` `cap_alive: 80`. The "200 soldiers" sizing exists only as comments (`fps/v70/poseskip/poseskip.gd:10`, `fps/v70/brainscan/brainscan.gd:8`).
- Positive: `fps/merge02/director.gd:923` (ray budget), `fps/merge02/nav.gd:807-819` (count-based path budget), `fps/v66/desert/desfar.gd:63-75`, `fps/v70/perfload/perfload.gd:29-40`, `fps/systems/effects.gd:4-6` (caps).

## 7. Memory: 6/10

**Finding.** The authors ran an unbounded-growth sweep (GROWCAP: 16 collections, plus REAPCAP for the survival log). The native soldier store reuses slots through a free list and trims its event ring. Tracers are capped at 64, particles at 1,100 and marks at 28. What remains is churn and arbitrary caps rather than true leaks. Every NPC shot and impact creates and frees nodes (meshes and materials too) instead of drawing from a pool, which fragments memory and drives allocator and RenderingServer churn over a long night. The GROWCAP limits are guesses set very high (20,000 Dict/Array rows), and `trim` copies the array when it fires. Pruning runs on the wall clock. About 674 `static var` containers hold state on script classes, outside any scene's lifetime, and each needs its own reset discipline. Some event logs are still uncapped.

**Evidence.**
- `fps/v70/growcap/growcap.gd:40-53` `trim()` waits for `keep*1.25`, then `slice()` copies the array. `data/v70/growcap.json` sets `kills_keep 20000`, `squadlog_keep 20000`, `tracks_keep 20000`, `plans_keep 20000`, with the comment "keep values GUESS". Applied at `fps/merge02/director.gd:757-758`.
- `fps/v70/growcap/growcap.gd:56-64` `_due()` paces pruning by `Time.get_ticks_msec()`.
- `fps/merge02/director.gd:657-678,1004-1008` and `fps/v58/b8rest_v58.gd:130-145,264-280`: node alloc/free for every bolt, tracer and impact. No pool.
- `fps/v69/strike/node.gd:41` `events: Array` appends at `:84,126,140,147,186,353,571,737,750` with no cap. `fps/v69/flyin/flyin.gd:91-92` `log_lines.append` with no cap (both small per use but unbounded).
- Positive: `native/reach_soldier/src/soldier_store.cpp:67-106` (free-list slot reuse), `:176` (event ring trimmed). `fps/merge02/director.gd:648-650` (tracers ≤ 64). `fps/merge02/director.gd:1010-1018` (dead reaped after 14 s). `fps/v66/brains/brains.gd:385-405` (pools released on PREDELETE). `fps/merge02/director.gd:1029-1032`. `fps/systems/demo.gd:694-698` (frame_times ring buffer).

## 8. Threading: 7/10

**Finding.** The one real threading system is small and mostly correct. `brain::Pool` runs a fixed set of std::threads over a double-buffered snapshot. One mutex guards the swaps, workers write disjoint slices, a `has_next_` slot means the newest snapshot wins, and `stop()` joins every thread. `shutdown`/`release` are wired to root `tree_exiting` and director PREDELETE. The GDScript side never touches the scene tree from a thread, and native sight raycasts run on the main thread. The risks are second-order:
- **Per-publish heap work on the workers.** Each worker builds its own `unordered_map` of squads and grid cells for the whole snapshot, so the work is duplicated N-workers times and heap-allocated on every publish.
- **Copies under the mutex.** `take()` copies the whole answer vector while holding the lock, which contends with the workers' completion path.
- **Fixed worker count.** Three workers are hard-coded in data, not derived from the core count, and the host's render, physics and audio threads compete with them.
- **Main thread waits on workers.** The main thread blocks on a condition variable for up to 3 ms on every publish tick (`brainmiss`).
- **Two loading paths.** Several subsystems mix `ResourceLoader.load_threaded_request` with plain main-thread `load()` of possibly the same paths. That is the crash class the repo documents itself (D-V58-LEAD-W15-28), and it is handled by convention, not by structure.

**Evidence.**
- `native/reach_soldier/src/brain_core.cpp:42-60` publish/swap under `m_`. `:77-111` worker loop with the `pending_` countdown and `done_.swap(work_)`. `:30-40` stop + join. `:89` `think(cur_, idx, (int)threads_.size(), work_)` reads `threads_.size()` without the lock (safe today only because `start()` holds `m_` and calls `stop()` first).
- `native/reach_soldier/src/brain_core.cpp:121-141`: per worker, per publish, it allocates `std::unordered_map squads`, `cells`, `team_alive` and a `d` vector covering all n soldiers, so every worker repeats the same full-snapshot build.
- `native/reach_soldier/src/brain_core.cpp:67-71` `take()` does `out = done_` (a full vector copy) under `m_`. `native/reach_soldier/src/brain_pool.cpp:72-76` then rebuilds a `by_id_` hash map every take.
- `fps/v66/brains/brains.gd:118` `p.start(int(value("workers", 3)))`. `data/v66/brains.json` `"workers": 3` (no core-count scaling).
- `fps/v66/brains/brains.gd:74-96` `_fixlag_take` → `rec.pool.wait_for(prev, 3 ms)` blocks the main thread. `:385-414` shutdown/release/_hook_exit.
- `fps/v59/instantdrop/bgload.gd:3` (the documented threaded-load crash), `fps/v66/preload/preload.gd:185,247-249`, `fps/v67/firstshot/firstshot.gd:239-265`, `fps/v70/loadgate2/loadgate2.gd:54,72`. These sit alongside `fps/v70/perfload/perfload.gd:33-38`, which calls plain `load()` on first use from the frame loop.

## 10. Determinism: 6/10

**Finding.** Determinism has had deliberate work. All AI RNG is per-entity, seeded from `seed_used` and the id (no global `randf` in gameplay). The path and ray budgets count work instead of microseconds (`countbudget_v63`). The warm-up dummies became invisible ghosts so headless and windowed runs match. The endless wave is now sized by a fixed budget instead of host frame time (`wavebudget_v70`). The worker-brain answers are pinned to the previous publish (`brainfixlag_v70`). Gameplay runs in `_physics_process` with a fixed dt.

The guarantee still breaks in four ways:
- **Wall-clock brain misses.** `brainmiss_v70` uses a 3 ms wall-clock timeout, and a miss keeps the old answer set. On a loaded host, which tick's decisions soldiers act on depends on CPU contention, which is the same failure brainfixlag was meant to fix, now rarer.
- **Wave size depends on hardware.** It is chosen by the CPU name string (`is_laptop`), so the same seed gives different waves on different hardware.
- **Seeds are not per-run.** The AI seed is a data constant (`soldiers.json` `seed: 20261104`). The per-run seed `fps3drec` logs covers only the global RNG, and the many module RNGs use hard-coded constants, so "seed → waves" is not a per-run knob. No input record/replay path exists; `replayctl` is test tooling.
- **Step caps.** These (`spawnhitch`, `warmsweep`, `perf_v61`) drop simulation time on slow frames. Per-tick results stay the same, but sim time stops matching wall time on a slow host (survival clock, storm and wave timing all follow sim time).

**Evidence.**
- `fps/v66/brains/brains.gd:79-92` wall-clock `wait_for(prev, fixlag_cap_ms=3)`. On timeout with `brainmiss` it `return true` without a take (soldiers act on older answers). `data/v66/brains.json` `brainfixlag_v70: true`, `brainmiss_v70: true`, `brainlockstep_v66: false`.
- `fps/v67/survival/surv.gd:944-952` `is_laptop()` from `OS.get_processor_name()`. `fps/v70/wavebudget/wavebudget.gd:46-50` budget 20 vs 5 by that flag. `surv.gd:342-349,617-620` the frame-time governor is still computed and is live when `REACH_WAVEBUDGET_V70=off` (the PLAY_SAFE line).
- `fps/merge02/director.gd:173-174` `seed_used = int(doc.get("seed", 1))`. `fps/merge02/soldier.gd:128`, `fps/merge02/squad.gd:61` (good derivation). `fps/v58/vehicle_v58.gd:176`, `fps/v67/dropin/dropin.gd:114`, `fps/v66/desert/groundstep.gd:37` are constant seeds. `fps/v70/fps3drec/fps3drec.gd:15-17,74` covers the global RNG only, falling back to `randi()`.
- `fps/v66/spawnhitch/spawnhitch.gd:110`, `fps/v61/perf/soldier_cost.gd:113-127`, `fps/v66/desert/desert_game_node.gd:123-124` change `Engine.max_physics_steps_per_frame` / `physics_ticks_per_second` at runtime.
- `fps/v61/perf/soldier_cost.gd:57` the hangar mode's half-rate legs depend on camera frustum, so the sim depends on the view (neutralised on the desert by `soldier.gd:444-445` and on a net host by `soldier_cost.gd:50-51`).
- Positive: `fps/merge02/nav.gd:807-827` (count-based budget), `fps/merge02/director.gd:880-909` (ghost warm-up keeps ids and RNG streams), `fps/merge02/director.gd:920-1022` (fixed spawn-order iteration), `fps/v59/squadmind/mind.gd:290-300` (wall clock used only for the `clock_ratio` stat).

---

## Candidate fixes (ranked)

1. **Make brain misses deterministic** (Area 10, 8; effort M). In `fps/v66/brains/brains.gd:74-96`, replace the 3 ms wall-clock miss with a tick-count rule. Always wait for the `prev` publish's answers, with a long safety timeout that logs loudly. Alternatively, publish N ticks ahead and consume exactly tick-N answers, blocking only if the workers are more than N ticks behind. Decisions become a pure function of the seed and inputs; a stall then shows up as a frame hitch you can measure, not silent divergence.
2. **Pool NPC bolts, tracers and impacts** (Area 6, 7; effort M). In `fps/merge02/director.gd:637-678` and `fps/v58/b8rest_v58.gd:56-145`, use pre-sized node or MultiMesh pools with one shared material per colour class, and cache the manifest `file_exists` lookups in a Dictionary. This removes per-shot node, mesh and material churn, the disk stats, and the unique-material draw calls, so 200-soldier firefights hold frame time and memory stays flat over a long night.
3. **Cut allocations on the AI hot path** (Area 6; effort S). In `director.gd:460` key the enemy cache on an int tuple or a per-tick dirty flag instead of a formatted string. Cache `_shot_exclusions` per shooter per tick and reuse one `PhysicsRayQueryParameters3D` (`:519-526,688-689`). Make `allies_of` a per-tick per-team cached list (`:486`). Skip `motion_mode` entirely when `clock30()` is on (`soldier.gd:442`). This removes thousands of small allocations a second at 200 soldiers.
4. **Cache runtime `load()` calls** (Area 6; effort S-M). Route the remaining `load()` calls in per-tick functions through `PerfLoadV70.ld`, or turn them into `const` preloads: `fps/systems/demo.gd:784,798`, `fps/v67/vehnet/vehnet.gd:506,524` and the per-tick paths in `fps/v66/desert/desert_game_node.gd`. Add an upkeep lint that fails on `load("res://` inside `_physics_process`/`tick` bodies. This removes ResourceCache mutex and hash cost from per-entity-per-tick code.
5. **Fix renderer and shader-cache settings, and prove the budget** (Area 6; effort M-L). Enable `shader_compiler/shader_cache` (`project.godot:46`) and judge Forward+ for the PC host, or justify Compatibility. Add a scripted 200-soldier desert soak with a hard frame-budget assertion (p99 ms, draw calls, static memory), and set `cap_alive` from its result. This turns the "200 live soldiers" claim from comments into a gate.
6. **Make the native brain pool scale and stop duplicating work** (Area 8; effort M). In `brain_core.cpp:121-141`, build the squad and grid maps once per publish (on the main thread during `publish`, or by worker 0 behind a barrier) and share them read-only. Reuse `thread_local` buffers instead of a fresh `unordered_map` each time. Swap the `done_` buffer in `take()` instead of copying it (`:67-71`). Size workers from `OS.get_processor_count()` minus the engine threads (`brains.gd:118`). Together these reduce lock hold time and heap churn and scale on 8-16-core PCs.

Also worth doing: (a) make the wave preset an explicit host setting sent to joiners, not `OS.get_processor_name()` (`surv.gd:944-952`). (b) Derive one per-run master seed, log it, and feed it into `director.seed_used` and every module RNG that is currently a constant. (c) Cap `fps/v69/strike/node.gd:41` `events`. (d) Pace GROWCAP pruning by director ticks, not `Time.get_ticks_msec()`.
