# Blind static review: areas 1-5 (m40 HEAD 40c89b29)

Bar: Desert Firebase survival, PC host + 6 LAN joiners + 200 live soldiers, AAA shipping. Read-only static trace, no Godot runs. Every line ref is one-based at HEAD. Failure cases are conditional.

| # | Area | Score |
|---|------|-------|
| 1 | Architecture | 3/10 |
| 2 | Code craft | 3/10 |
| 3 | Calls | 4/10 |
| 4 | Tuning in data | 5/10 |
| 5 | Built for the full game | 4/10 |

## 1 Architecture: 3/10
The game is built by adding patches on top of patches. There are 240 `fps/v70/*` switch folders on top of v58-v69, and `data/v70/swreg.json` registers 1,059 switches. 1,016 of them default on, and each one keeps its "off = as before" branch in the code. The frame loop and the director step are built in the same layered way. `demo.gd._ready` builds the tuning table by running it through 8 version overlays one after another. `director.step` calls about 20 version-named hooks in a fixed order, and `soldier.tick` repeats the 30 Hz clock checks and LOD checks inside itself. Nothing owns the frame. Ordering and correctness depend on comments.
- fps/systems/demo.gd:99-106: the tuning table goes through 8 load().apply/add_rows overlays (v572, v59, v66 x4, v61).
- fps/systems/demo.gd:611-676: `_physics_process` has 7 separate gates that clear `cmd`, and the vehicle loop is filtered by v70/v66/vehnet rules.
- fps/merge02/director.gd:931-1035: `step()` with FloorWalkV66/DesFarV66/PerfHooksV61/Cpp/Brains/SquadMindV59/ObjV58/MapbObjV59/NPC60 hooks.
- data/v70/swreg.json: 1,059 switches (1,016 default True), each one carrying an `expires` version.
- fps/v70/spacetick/spacetick.gd:1-17: a v70 switch that exists because demo.gd ticks vehicles by hand (demo.gd:651-664) instead of through the node lifecycle.

Cheapest moves (+1 or more):
1. Collapse the 8 tuning overlays (demo.gd:99-106) into one baked `tuning_final.json` that the tool step emits. Effort: S.
2. Retire the v70 switches that are default-on and past their `expires`: delete the off branch and the reader, keep the on code inline. Start with the hot loop files demo.gd, director.gd and soldier.gd. Effort: M.
3. Give director.step an explicit ordered phase list (an array of Callables built once) so the version hooks are not inlined in the body. Effort: M.

## 2 Code craft: 3/10
Comments are thorough, but the code relies on stringly-typed state. Examples are `possession.mode` strings, meta keys like `"desert_still_v66"`, and `get("x")` duck-typed property reads. The tools' own baselines accept a lot of debt instead of fixing it: 135 copies of the switch-reader boilerplate (swcopy), 502 per-tick load() calls (ticklink), and 123 dead, test-only or unreached files (deadfiles). There is leftover cruft too: an orphan `.uid`, a `if merged: pass` branch, and lines of dense nested ternaries that run past 300 characters.
- fps/systems/demo.gd:786-810: idle rule state held in `set_meta` strings, plus a 600-char condition at :803.
- fps/systems/demo.gd:193-194: `if merged: pass`. demo.gd:645-646: `match` on a "ON_FOOT" string with a guard that loads a script by path.
- fps/v70/spacetick/spacetick.gd:19-31 and fps/v70/perfload/perfload.gd:27-41: the same env→json `on()` reader copied again (tools/v70/swcopy/baseline.tsv lists 135 copies).
- tools/v70/deadfiles/baseline.tsv: 123 entries (8 DEAD, 48 TESTONLY, 66 UNREACHED) are grandfathered in.
- fps/v67/survival/poolpark.gd.uid: an orphan uid with no script.
- fps/v67/net/world.gd:776-779: `_rec_soldier` does 7 `s.get()` reads with inline null-ternaries on a typed soldier.

Cheapest moves:
1. Delete the 8 DEAD files and the orphan uid, and empty the DEAD rows from the deadfiles baseline. Effort: S.
2. Replace the 135 copied `on()` readers with one shared `Switch.on("name")` helper (perfload already shows the shape). Effort: M.
3. Turn `possession.mode` and the brain states into enums, and type the soldier record reads (`s.alive`, `s.crouch`) in world.gd:770-779. Effort: S-M.

## 3 Calls: 4/10
There is real work on cost. Brains run on a native thread pool (fps/v66/brains/brains.gd:1-5). The soldier store syncs in bulk with one native call (cpp.gd:269-276). Snapshot bodies are encoded once per base and shared across peers (snapchunk.gd:88-112), and VROWSONCE does the same for vehicles. Still, the hot paths are full of avoidable per-call costs. Per-frame scripts are found by string-path dictionary lookups (`PerfLoadV70.ld("res://...")`, about 10 per physics tick in demo.gd). 502 per-tick load() calls are left in the ticklint baseline, including 16 in combat.gd. There is a `"%d:%d"` string format per soldier per tick just to test a cache key. Snapshot history is stored as node metadata under formatted string keys, and native kernels are fed by packing 19 node properties into a fresh PackedFloat64Array for each soldier.
- fps/systems/demo.gd:617,632-641,646,657,668: PerfLoad string-path lookups every physics tick (they are not preload consts).
- fps/v66/desert/desfar.gd:33-36: `var key := "%d:%d" % [...]` for every soldier, every tick (200 string allocations a tick).
- fps/v67/net/world.gd:800: a raw `load("res://fps/v70/crv/crv.gd")` on every host snapshot (20 Hz).
- fps/v70/snapchunk/snapchunk.gd:82-85,106-110: history in `set_meta("sc_hist_%d")`, with string formats per bucket per peer.
- fps/v66/cpp/cpp.gd:104-110: `legs_in` packs 19 property reads into a new PackedFloat64Array for each soldier for each native call.
- fps/merge02/soldier.gd:513,520: `get_node_or_null("CrowdV66")` twice in each soldier's `_process` (riders or the dying).
- tools/v70/ticklint/baseline.tsv: 502 per-tick load() calls (combat.gd 16, demo.gd 11 in apply_input, surv.gd 14).

Cheapest moves:
1. Make demo.gd's hot PerfLoad paths preload consts or cached members set in `_ready`. Do the same for world.gd:800. Effort: S.
2. Change the desfar cache key to an int tick plus instance-id compare. Hold snapshot history in a typed Array ring instead of node meta. Effort: S.
3. Clear the combat.gd and surv.gd entries from the ticklint baseline (convert them to consts). Batch the legs kernel per tick through the store, which already holds the bodies, instead of once per soldier. Effort: S (first part), M (batching).

## 4 Tuning in data: 5/10
Net, survival and budget numbers do live in data (data/v67/net.json:3-28, data/v70/survadmit.json values, data/v70/raybudget.json), and readers fall back to defaults. But the data is split over 1,963 JSON files. Most of data/v70's 245 files are on/off flag files whose `_comment` is longer than their payload. Effective values are assembled by overlay chains, so no single file holds the shipped value. Core feel constants are still literals in code.
- fps/merge02/soldier.gd:472,476: accel 60.0 and gravity 18.0 are hard-coded in the no-motion soldier path.
- fps/systems/demo.gd:648-649: the hard-landing threshold 11 and multiplier 5 are hard-coded.
- fps/merge02/director.gd:547: shot range is `range_m() * 1.6`, a literal.
- fps/merge02/brain_act.gd:12,195,276-324: timing and distance thresholds (5.0, 0.3/0.35/0.7, 1.5, 0.3) are inline.
- data/v70/spacetick.json:1-6: a typical v70 data file is one bool plus a paragraph of prose.

## 5 Built for the full game: 4/10
The net layer is sized for the target. SEATCAP makes 6 friends plus the host (session.gd:97-101, data/v70/seatcap.json), far-soldier LOD takes every joiner into account (desfar.gd:53-55, DESFARALL/NEARBUDGET), and the snapshot encode is shared per base. However, the shipped survival population ceiling is 140, not 200. The data file itself says 200 waits on an unrun PC row. Every soldier is still a full Node with its own `_process`, and host-side per-snapshot work is GDScript over Dictionaries for every entity.
- data/v70/survadmit.json values: `total_max: 140`, and `_doc_total_max_200` says 200 waits on the PC host row (OFF_BACKLOG row 119).
- fps/v67/net/world.gd:699-759: `_capture()` builds a fresh Dictionary of PackedInt32Array per entity 20 times a second and keeps 64 of them (`hist`, :786-790).
- fps/merge02/soldier.gd:511-530: a per-node `_process` for each of 200 soldiers (crowd/LOD skip decided inside each one).
- fps/v67/vehnet/vehnet.gd:449-456: per-vehicle history grows with `append` and is trimmed with an O(n) `pop_front` loop every tick (cap 400).
- fps/v67/net/session.gd:117: `create_server(max_players_cap()+2, 3)`, so the 6-joiner cap itself is fine.

Cheapest moves:
1. Run and record the PC survival host row at total_max 200 with 6 joiners (p50/p99 frame time, peak live). Then change the one number in data/v70/survadmit.json. Effort: S (one run) to M.
2. Replace the `hist` Dictionary-of-Dictionaries with a fixed ring of PackedInt32Array per snapshot keyed by slot (the soldier store already gives slots). Effort: M.
3. Turn off per-soldier `_process` (`set_process(false)`) and drive the pose and crowd from one director/crowd loop. CrowdV66 already runs after all soldiers (crowd.gd:38-44). Effort: M.
