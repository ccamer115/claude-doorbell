# Delta re-score, areas 1-8 and 10: 40c89b29 -> v7d (caf657d8)
Repo /root/w/v7dt (HEAD = v7d, HEAD~1 = 40c89b29). This is a read-only static trace with no Godot runs. Line refs are one-based at HEAD. The bar is unchanged: Desert Firebase survival, PC host + 6 LAN clients + 200 live soldiers, AAA ship bar.
Baselines are the earlier panel's files A_areas_1-5.md and B_areas_6-8-10.md. Each earlier finding is checked against v7d. Scores move only when v7d itself changes something material.

## v7d in numbers (git diff HEAD~1)
- 259 files changed. fps/ and client/ account for 91 files (+3,120 / -387). **No file is deleted.** The only rename is play_env.json, which moved from tools/ to data/.
- The switch count goes up. swreg went from 1,059 to 1,086 switches (default-on 1,016 to 1,043). fps/v70 went from 240 to 267 folders (27 new). data/v70 went from 245 to 277 files. **No switch is retired or folded.**
- tools/v70/swcopy/baseline.tsv went from 135 to 159 rows (+24 copied `on()` readers). tools/v70/ticklint/baseline.tsv is unchanged at 424, and tools/v70/deadfiles/baseline.tsv is unchanged at 123.
- data/v70/survadmit.json:7 still says `total_max: 140`. The `_doc_total_max_200` note at :9 still says it waits on the PC row.
- project.godot:44 still uses gl_compatibility, and :47 still has `shader_cache/enabled=false`. The only change to project.godot is a new autoload, `EnvGateV70`, at :19.
- native/: only NATIVE_STAMP.json was added. brain_core.cpp, soldier_store.h and reach_sight.cpp are untouched.

## Score table

| # | Area | 40c89b29 | v7d | Why (one line) | Key evidence at HEAD |
|---|------|---|---|---|---|
| 1 | Architecture | 3 | 3 | Same pattern, larger: +27 switch folders and switches, +1 autoload, nothing retired. The owner gate and the env gate are process work and leave the runtime structure as it was. | data/v70/swreg.json (1,086); fps/merge02/director.gd:944 step() still has about 29 version-hook lines; fps/systems/demo.gd:95-103 has the same 8 overlays; project.godot:19 |
| 2 | Code craft | 3 | 3 | The long net and survival functions are split up (positive). But v7d adds 24 copied switch readers next to the shared SwRead, and all the cited cruft remains. | tools/v70/swcopy/baseline.tsv (+24); fps/v67/survival/surv.gd `_cycle_plan` returns an 11-key Dictionary; fps/v67/survival/poolpark.gd.uid; fps/systems/demo.gd:193-194 |
| 3 | Calls | 4 | 4 | Real hot-path cuts: AIHOT, FXBUF, and PerfLoad in cpp.walk_in and world. Every cited site is unchanged and ticklint is unchanged. v7d adds new per-call env reads and raw loads. Not enough to move the score. | fps/v66/desert/desfar.gd:33; fps/v67/net/world.gd:853; fps/v70/snapchunk/snapchunk.gd:85; tools/v70/ticklint/baseline.tsv (424) |
| 4 | Tuning in data | 5 | 5 | SURVCAPDATA removes one duplicate between code and data. TUNEDUP lists 18 conflicting duplicate tuning definitions and grandfathers all of them. The literals remain, and v7d adds 32 more data/v70 files. | data/v70/tunedup.json `ruled` (18); fps/merge02/soldier.gd:468,472; fps/systems/demo.gd:650-651; fps/merge02/director.gd:560 |
| 5 | Built for the full game | 4 | 4 | NETINTEREST, PLAYERID and PUMPBUDGET are real work for 6 joiners. But the cap is still 140, and the hist dictionary, the per-node `_process` and the vehnet pop_front are all unchanged. | data/v70/survadmit.json:7,9; fps/v67/net/world.gd:839; fps/merge02/soldier.gd:507-516; fps/v67/vehnet/vehnet.gd:459 |
| 6 | Performance engineering | 3 | 3 | There are cuts on the hot path, all measured only in the cloud. None of the three named moves landed: the shader cache, the 200 row and the ticklint debt. | project.godot:44,47; data/v70/survadmit.json:7; docs/v70_pc_rows.tsv (aihot, fxbuf, netinterest: "cloud gauge only") |
| 7 | Memory | 4 | 4 | GROWCAP2 cuts in place and caps two more logs, and RINGS fixes one copy per push. That is more capping after the fact. There is still no soldier pooling and the native allocations are unchanged. | fps/merge02/director.gd:1037 `s.queue_free()`; fps/v70/growcap2/growcap2.gd; native/reach_soldier/src/brain_core.cpp (untouched) |
| 8 | Threading | 5 | 5 | SKINJOB adds one WorkerThreadPool user, for the crowd's capture-time CPU skin with a main-thread join. The brain pool, the 100 ms wait and sight on the main thread are unchanged. | fps/v70/skinjob/skinjob.gd (add_group_task + wait); fps/v66/brains/brains.gd:92; native untouched |
| 10 | Determinism | 6 | 6 | GROWCAP2 moves pruning from the wall clock to physics ticks (small plus). SIMDRIFT only measures. PUMPBUDGET adds a pump budget in wall time. Every named hole is unchanged. | fps/v70/growcap/growcap.gd:102-110; fps/v70/pumpbudget/pumpbudget.gd `pump_full`; fps/v67/survival/baseguns.gd:75; fps/v66/vulghost/vulengines.gd:136 |

## Per area: earlier findings vs v7d

### 1 Architecture: 3 -> 3
- **8 tuning overlays.** Still true: demo.gd:95-103 has the same 8 `load().apply/add_rows`.
- **_physics_process gates and hand-ticked vehicles.** Still true: demo.gd:613, and spacetick still exists.
- **director.step hooks.** Still true: step() is at director.gd:944. v7d adds AiHotV70 (director.gd:11) as a module that wraps allies_of, los and fire_shot. It is not a phase list.
- **1,059 switches, each keeping an off branch.** Worse: now 1,086 (+27), 1,043 of them default-on, and v7d retires none. Every new module again keeps its "off = as before" branch, for example director.gd:496-498 and :532-535 and growcap.gd:88-93.
- **New in v7d:**
  - envgate_v70 is a boot autoload (project.godot:19). It unsets stray REACH_* variables in exported builds, using a 4,124-line name list (data/v70/envgate_names.json). That is a sensible ship-safety guard, but it exists because the env-lever surface is now too large to audit.
  - swreg.py now turns RED on a default owner. A 818-line debt list (data/v70/swreg_owner_debt.json) grandfathers the current entries.
  - Both are process controls and do not change the runtime structure.

### 2 Code craft: 3 -> 3
- **Stringly state and idle-rule meta.** Still true: demo.gd:794-797 `set_meta("desert_still_v66")`, and the ON_FOOT strings at demo.gd:420,455.
- **`if merged: pass`.** Still true: demo.gd:193-194.
- **Copied `on()` readers (135).** Worse: now 159. Of the new modules, skinjob, netinterest, pumpbudget, rings, simdrift, ghoststep, ghostshake, growcap2, survcapdata, playerid, shellfeel and others hand-roll the env→json reader. Only aihot, fxbuf and envgate use SwReadV70. The baseline header lines record "+12" and "+10 reader copies" by the v7d stacker.
- **Deadfiles 123 and the orphan uid.** Still true: the baseline is unchanged and fps/v67/survival/poolpark.gd.uid is still there.
- **world.gd `_rec_soldier` `get()` reads.** Still true, now at world.gd:829-832.
- **Positive (N30 SPLIT):**
  - In world.gd, `_host_tick` (98 lines) is split into `_host_tick_body`, `_host_frozen`, `_host_apply_orders` and `_host_send`.
  - `_capture` (60 lines) is split into `_capture_soldiers`, `_capture_vehicles` and `_capture_gone`, and the copied net-id allocator becomes one `_new_nid`.
  - `_on_packet` input and view handling move to `_host_input` and `_host_view`.
  - surv.gd `_cycle` is split.
  - soldier.gd:452-457 now passes the slide scale as an argument instead of mutating `Motion.slide_scale_v59` around the call. That removes a hidden static.
- **New in v7d:**
  - The surv.gd `_cycle_plan` → `_cycle_launch` and `_cycle_report` hand-off passes state through an untyped 11-key Dictionary (`c.ms`, `c.room`, ...). This adds stringly-typed state.
  - demo.gd:585,716,724,744-745 add four more raw `load("res://fps/v70/savehard/savehard.gd")` calls. These are not per tick.
  - The net effect is roughly neutral.

### 3 Calls: 4 -> 4
- **demo.gd PerfLoad string lookups per tick.** Still true: demo.gd:613 onward is unchanged in kind.
- **desfar `"%d:%d"` key per soldier per tick.** Still true: desfar.gd:33.
- **world.gd raw crv `load()` at 20 Hz.** Still true, now at world.gd:853.
- **snapchunk history in node meta with formatted keys.** Still true: snapchunk.gd:85. v7d adds NETINTEREST's `ni_last` and `ni_sent_at` dicts, also kept in node meta (netinterest.gd `view`).
- **cpp `legs_in` packs a new PackedFloat64Array per soldier.** Still true: cpp.gd:110.
- **soldier `_process` does two `get_node_or_null("CrowdV66")` calls.** Still true: soldier.gd:509,516.
- **ticklint 424 rows.** Unchanged. Some sites are converted with no baseline drop: cpp.gd:167-168 `walk_in` (3 loads → PerfLoad), world.gd `_host_tick_body` and `_host_frozen`, and surv.gd `_cycle_plan` and stormrun.
- **Positive:**
  - AIHOT (director.gd:496,508,532,562,714): the per-tick team list, the per-shooter exclusion cache, and one reused PhysicsRayQueryParameters3D per call site.
  - FXBUF (effects.gd:533,552): one `multimesh_set_buffer` per batch instead of 2 RS calls per particle, which is up to 2x1,100 a batch.
  - b8rest's manifest `file_exists` calls are cached.
- **New in v7d (per-call costs):**
  - The `on()` reader in simdrift, ghoststep, ghostshake, growcap2 and survcapdata calls `OS.get_environment` on **every call**, with no cache. Examples: simdrift.tick runs every physics tick (fps3drec.gd:91), and ghoststep.steps runs per paused vehicle per frame (vehnet.gd:327).
  - growcap.gd:102 does a raw `load("res://fps/v70/growcap2/growcap2.gd")` on every `_due` call, and growcap.gd:88-89 does it on every trim.
  - aihot `_tick` allocates a fresh `[clock, size]` Array on every allies() and excl() call to compare the key.
  - NETINTEREST compares PackedInt32Array records (`had != rec`) and does `pk.duplicate()` per bucket on the host send path.
- **Conditional:** if a soldier is reaped and another of the same team spawns within one director tick, the `[clock, size]` key does not change. allies() then misses the new soldier until the next tick, which breaks the "same answers" claim. Both arms stay deterministic.

### 4 Tuning in data: 5 -> 5
- **Literals in feel code.** Still true:
  - soldier.gd:468 (`accel := 60.0`) and :472 (`18.0`)
  - demo.gd:650-651 (11 and 5)
  - director.gd:560 (`* 1.6`)
  - brain_act.gd is untouched
- **Split over many JSONs and flag files with long prose.** Worse in count: data/v70 grows from 245 to 277 files, and most new ones are the same flag-plus-`_comment` shape (data/v70/aihot.json, rings.json, ...).
- **Positive:**
  - SURVCAPDATA (surv.gd `cap` and survcapdata.gd) removes the code fallback of 60 that contradicted the data value of 80.
  - New values live in data: netinterest.json (near_m, bands, holds), pumpbudget.json, skinjob.json, shellfeel.json and claimtime.json.
  - TUNEDUP (tools/v70/tunedup/tunedup.py with data/v70/tunedup.json) is a gate that finds the same quantity defined in several files.
- **The catch:** TUNEDUP shows the problem is real and leaves it in place. It finds 18 conflicting definitions, such as banshee top speed 110 vs 500, falcon 75 vs 250 and gigas 95 vs 370, and pins all of them as `ruled` for a human to pick. The shipped value for those crafts still depends on which system reads which file.

### 5 Built for the full game: 4 -> 4
- **Ceiling 140, not 200.** Still true: survadmit.json:7,9, and no PC row in v7d.
- **`_capture` builds a fresh Dictionary per entity 20 times a second, and `hist` keeps 64.** Still true. The split did not change the data shape: world.gd:732-760, :839.
- **Per-node `_process` for 200 soldiers.** Still true: soldier.gd:507.
- **vehnet history `pop_front` loop.** Still true: vehnet.gd:459.
- **Positive for the 6-joiner target:**
  - NETINTEREST is a dead-band hold for soldiers more than 450 m from every player. Its own cloud bench (7 joiners, 200 soldiers) measured 27-32% fewer snapshot bytes for +0.45-0.8 ms host send. This is cloud-only, with no PC row.
  - PLAYERID keeps player ids under 100, reuses freed ids, and refuses cleanly when they run out (world.gd:403-406).
  - PUMPBUDGET stops a hitch backlog from spiralling (session.gd:244).
- These are real improvements, but they do not touch the 200-soldier gap that drives this score.

### 6 Performance engineering: 3 -> 3
- **200 unproven (140).** Still true.
- **gl_compatibility and shader cache off.** Still true: project.godot:44,47. Cheapest move 1 was not taken.
- **spawnhitch `load()` x4 in `_process`.** Unchanged, since the file is not in the diff.
- **Serial GDScript soldier loop.** Still true: director.gd:944 onward.
- **ticklint 424.** Unchanged. Cheapest move 3 was not taken; only a handful of sites moved to PerfLoad, and the baseline was not reduced.
- **Positive in v7d:** AIHOT, FXBUF, SKINJOB, the cpp.walk_in load fix, NETINTEREST, PUMPBUDGET, and SAVEHARD (one settings write 0.5 s after the last slider move instead of one per move, demo.gd:716).
- **Not proven on the target:** docs/v70_pc_rows.tsv marks aihot, fxbuf and netinterest as "cloud gauge only". There is no PC p50/p99 row for any of them, and no 200-soldier row.
- These are sound micro-cuts but below the +1 threshold for this bar.

### 7 Memory: 4 -> 4
- **GROWCAP reactive caps on a wall-clock prune.** Partly addressed. GROWCAP2 now paces the prune by physics ticks (growcap.gd:102-110). It also cuts the head in place (growcap.gd:88-89, growcap2 `cut_head`, which is still O(n) with reverse/resize/reverse). It caps two more uncapped logs, strike events and flyin log_lines. This is the same "cap it afterwards" approach, extended. The logs were not turned into rings where they are declared.
- **Soldiers not pooled.** Still true: director.gd:1037 `s.queue_free()`, plus :237,300,333,910,925.
- **HOTALLOC limited to fx.** Still true.
- **brain_core allocations per think, and the unused idx map.** Still true, since native is untouched.
- **Positive:** RINGS replaces the recorder's copy-per-push slice with a fixed ring (client/diagnostics/recorder.gd). The rings module admits it deliberately left the three other "rings" as shifting arrays.
- **New in v7d:** small per-tick dictionaries (director `_aihot70`), NETINTEREST meta dicts pruned once a second, and the SKINJOB per-chunk arrays. All are bounded.

### 8 Threading: 5 -> 5
- **Brain pool design, the main thread blocking in `wait_for` up to 100 ms, sight rays on the main thread, and the 3x redundant setup per worker.** All unchanged: brains.gd:92, and native is untouched.
- **New in v7d:** SKINJOB (skinjob.gd; crowd.gd:297-303) moves the crowd's CPU skin of a captured body onto `WorkerThreadPool.add_group_task`, followed by `wait_for_group_task_completion` on the main thread.
  - Each chunk writes its own `out_v[c]` and `out_n[c]` slot and reads COW packed arrays, so I found no race.
  - It runs at crowd capture time, not on the per-tick sim. So it is a load-hitch win, not sim parallelism.
  - Each chunk calls `mats.duplicate()`, which is a minor cost.
- This does not move the score.

### 10 Determinism: 6 -> 6
- **Fault path (stuck pool, newest-wins).** Unchanged.
- **C++ friend_in_line float vs GDScript.** Unchanged.
- **Name-based gun seed.** Still true: baseguns.gd:75.
- **Global randf in fx.** Still true: vulengines.gd:136, and engines.gd:246 still uses `randf_range`.
- **Physics host-authoritative.** Unchanged.
- **Positive:**
  - GROWCAP2 removes one wall-clock dependency, the prune pacing.
  - SIMDRIFT records the sim time dropped by the step caps (fps3drec heartbeat and crash JSON). This is diagnosis, not a fix.
  - SKINJOB claims bit-identical output; the loop is term-for-term the same.
- **New in v7d:** PUMPBUDGET `pump_full` stops reading packets after `budget_ms` 4.0 of **wall time** (pumpbudget.gd; session.gd:244). Under load, the frame in which a joiner input is handled now depends on host timing as well as network timing. This is acceptable under host authority, but it is one more timing input. The order cap (`max_orders` per tick) is deterministic.
- There is no net change.

## Bottom line
v7d is a broad stack of small, gauged fixes:
- an allocation and RS-call cut on the hot path (AIHOT, FXBUF)
- net bandwidth (NETINTEREST)
- backlog caps (PUMPBUDGET)
- a capture-time worker job (SKINJOB)
- function splits in world.gd and surv.gd

It adds to the switch architecture (+27 switches and folders, +24 copied readers, +32 data files) and retires nothing. None of the earlier panel's "cheapest moves" landed:
- tuning bake
- switch retirement
- phase list
- shared reader
- preload consts and a ticklint drop
- 200 row
- shader cache
- soldier pooling
- native allocation hoist

All nine area scores stay where they were.
