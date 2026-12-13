# CRV-02 · Project Reach Code Rescore at `main ed0cec89` (13 Dec 2026)

**Model: Gemini 4 Carbon (High)**  
**Build:** `main ed0cec89` (13 Dec 2026) · **Sealed UTC:** `2026-12-13T15:35:28Z`  
**Bar:** AAA studio shipping a **7-player (Costa + 6 friends, LAN, host = PC) combined-arms demo with 200 live soldiers** (Desert Firebase survival, 26 Dec 2026; base 3D game; 2D space game & old prototypes count only under Areas 16 & 17).  
**Headline Score:** **`85 / 190` (`44.7 / 100`)** — up **`+2 / 190` (`+1.0 / 100`)** vs. 11 Dec `V68_2` (`83 / 190`, `43.7 / 100`).

> **Method & labels:** Blind-scored from `ed0cec89` and sealed to `CRV-02_SCORES.json` before opening comparison inputs. Every finding is **`source trace`** (static trace of `ed0cec89` code and bundled `build/` logs; no live Godot binary executed). Redactions (`<HOME>`, `CloudFolder`, `Owner`, `Friend`, `<email>`) and out-of-git `tools/buildloop/` packaging are not defects.

## 1. Master 19-Area Scorecard (`85 / 190` · `44.7 / 100` · `source trace`)

| # | Area | Score | Evidence (`path:line`) | AAA Assessment (`source trace`) |
|---:|---|---:|---|---|
| 1 | **Architecture** | **4/10** | `project.godot:14`, `fps/v66/desert/desert_game_node.gd:315-316`, `fps/vehicles/flight_plane.gd:167-174` | `HitRigV63`, `Motion`, `FlightModel`, and `native/` add seams, but `project.godot` boots 2D `app.tscn`, Desert builds/buries the Spirit hangar 6 km down, riders & Lance rounds run in `_process()`, and 12 `v58`-`v69` flight layers overwrite velocity. |
| 2 | **Code craft** | **4/10** | `fps/merge021/motion.gd:1097-1488`, `fps/v68/freefall/freefall.gd:19-46`, `fps/ui/hud.gd:171-173` | `SafeBuf`/`safe_cfg` are clean and typed, but 1,400-1,688L untyped monoliths (`vehicle_v58`, `survnet`, 391L `motion._pose`), non-reentrant static globals (`FF._cid`), 20+ meta bags, and 5 copy-pasted splash loops dominate. |
| 3 | **Calls (how code is called, hot paths)** | **4/10** | `fps/v66/cpp/cpp.gd:103-196`, `native/reach_soldier/src/soldier_store.cpp:230-247`, `fps/actors/dropship/controller.gd:539-555` | `ReachBrainPool.publish` batches floats, yet `cpp.gd` crosses C++ per soldier, `sync_nodes` runs 1,000 `Variant` reflections/tick at 200 units, hot loops call `load()`/`get_environment()`, and aircraft sweep `pose_clear` every `0.25 deg`. |
| 4 | **Tuning in data** | **5/10** | `data/v67/survival_waves.json:1-40`, `fps/merge021/motion.gd:1064`, `fps/v58/vehicle_v58.gd:1082-1086` | Combat/AI/wave/net numbers live in JSON, but single-source fails across 30+ layered vehicle JSONs, live `c.tuning` mutation, ignored `motion.json` keys (`CADENCE`), and `.gd` overrides (`100.0` shell speed, `300.0` beetle aggro). |
| 5 | **Built for the full game (scale)** | **3/10** | `data/v67/net.json:7`, `fps/v67/net/session.gd:91-95`, `fps/v66/brains/brains.gd:137-146` | Hard 6-player cap rejects #7 (`fps/v67/net/session.gd:396-401`), C++ `ReachBrainPool` & Survival Beetles/Bombers ignore all 6 joiners across 12 km, survival caps at 80 alive (40 laptop), and boot RAM hits 2.9 GB. |
| 6 | **Performance engineering** | **5/10** | `project.godot:43-46`, `fps/v66/crowd/crowd.gd:41-42`, `fps/v66/vehsweep/missiles.gd:49-61` | C++ soldier/nav kernels, GPU `rounds.gd` MultiMeshes, and `SkinLook` sharing help, offset by `gl_compatibility` (`shader_cache=false`), zero SIMD, per-missile `Shader.new()` compiles, GDScript `_skin_cpu`, `unhook_on=false`, 2-pass bones, and broken `perf68_node`. |
| 7 | **Memory** | **3/10** | `build/golden_lane_g16/golden_boot_world_check_8432.txt:1`, `fps/v67/net/world.gd:102-111`, `fps/v66/crowd/crowd.gd:83-85` | Peaks at 2.9 GB at boot (over 2 GB gate with 4 units), churns ~4k `net_state` Dicts/s + per-frame `PackedFloat32Array`/`Shape3D` objects, and leaks forever over 3h in `world.gd` (`shots_sent`, `shots_rx`, `ids`, `order_log`), `log_rows`, and `CrowdV66`. |
| 8 | **Threading** | **5/10** | `native/reach_soldier/src/brain_pool.cpp:64-120`, `fps/v66/brains/brains.gd:149-153`, `fps/systems/camera_director.gd:108-136` | `ReachBrainPool` runs up to 8 guarded C++ threads over immutable `shared_ptr<const Snapshot>`, but >90% of cost (capsules, `HitRigV63`, `_skin_cpu`, walker IK, ENet) stays on 1 core and `_process()` queries `direct_space_state`. |
| 9 | **Correctness and robustness** | **4/10** | `native/reach_sight/src/reach_sight.cpp:99-102`, `native/reach_soldier/src/pose.cpp:906-912`, `build/_logs/smoke_PLAY.txt:761` | `SafeBuf` stops wire crashes, but `SURVIVAL_HOST.bat` runs unpatched `reach_sight.near_nodes` (`nd==nullptr`=hit), `ReachPose` dereferences 18 raw `Node3D*` pointers, 522/532 Anvil edge-caps fail, player #7 is refused, and bosses/Marines mishandle joiners. |
| 10 | **Determinism** | **5/10** | `fps/v66/brains/brains.gd:149-153`, `fps/v66/lance/guns.gd:257-271`, `fps/merge02/soldier.gd:512-513` | Seeded `lowbias32` RNG and 3-seed lockstep golden traces pass, but live play runs `ReachBrainPool` unlocked (diverging under load), steps Lance damage & rider hitboxes in `_process(dt)`, and gates endless waves on host FPS/draw calls. |
| 11 | **Networking** | **4/10** | `fps/v67/net/session.gd:396-401`, `fps/v67/survival/beetle_drive.gd:169-180`, `fps/v68/survnet/survnet.gd:1588-1602` | Binary ENet codec, LAN beacon, soldier sync, and `lanveh` buys work, but `max_players=6` blocks 7p LAN, C++ squad/LOD & bosses ignore joiners, joiner AA missiles don't home, Elephant/Cobra/Walker/Engine states don't sync, and load stalls starve ENet. |
| 12 | **Save safety** | **5/10** | `fps/systems/safe_cfg.gd:9-22`, `sim/save/save_file.gd:16-17`, `fps/v59/escmenu/body_settings.gd:122` | `safe_cfg.gd` and `save_file.gd` use `.tmp`-then-rename writes and `allow_objects=false`, but `save_file.gd` has zero migration (`no migration, ever`) and no hash, Survival has no state save, and 8+ `.cfg` writers bypass `safe_cfg.gd`. |
| 13 | **Measuring** | **6/10** | `fps/v69/loadledger/ledger.gd:15-37`, `fps/v67/survival/surv.gd:59-63`, `netwatch_pkg/net_core.gd:672` | `LOADLEDGER` boot/hitch trap, `MemTrace` CSVs, and subsystem `stats` help, held back by lacking a unified 3D frame-breakdown HUD, unbounded telemetry arrays (`surv.log_rows`, `mgr.log_rows`), and `powershell` spawns in `netwatch`. |
| 14 | **Logging and crash trail** | **4/10** | `client/diagnostics/recorder.gd:341-380`, `build/SURVIVAL_HOST.bat:264`, `build/_logs/smoke_PLAY.txt:96-120` | `FlightRecorder` writes 1 Hz heartbeats and `NOTIFICATION_CRASH` JSON, but ignores 3D FPS/Survival (no build SHA, no seed, `tick=0`), `SURVIVAL_HOST.bat` deletes `survival_host.log` on restart, and 60+ `EDGECAPS` warnings drown real errors. |
| 15 | **Testing** | **6/10** | `tools/realinput/ri.gd:21-106`, `tests/v69lan/six_hold.gd:66`, `build/BUILD_RESULT.json:4157-4178` | `ri.gd` real-input events, `*_CONTROL` red defects, 6 golden checks, and 10k ENet fuzzers are strong, but LAN tests stop at 6 players & 12 grunts (missing the 7-player cap & boss blindness), `lan_missile` missed homing, and `G16` shipped RED. |
| 16 | **Dead code** | **2/10** | `tools/buildloop/switch_count.json:2`, `fps/v68/survnet/survnet.gd:189-191`, `fps/merge02/soldier.gd:603-637` | 811 `REACH_*` switches, ~230 `.bat` env vars, 224,810 LOC of 2D `sim/`+`client/` (`main_scene`), buried Spirit hangar, 71.6% (194/271) of `fps/v572`-`v65` scripts orphaned, dead `SurvBaseGuns` net code, and 12 deleted paths stale in `.pck`. |
| 17 | **Build and upkeep** | **3/10** | `tools/buildloop/manifests/G16.json:3`, `native/README.md:3-7`, `bin/reach_ai.gdextension:13` | Binary-patches a 4.12 GB `.pck` out-of-git (12 stale deleted files, can't update `project.godot`), `tools/buildloop/` outside git, gitignored DLLs with broken `SConstruct` & unapplied `reach_sight` diff, `reach_ai` linux.release -> debug `.so`, RED `BUILD_RESULT.json`. |
| 18 | **Net/cheat safety** | **6/10** | `fps/v67/net/safe_buf.gd:1-75`, `fps/v67/net/session.gd:106`, `fps/v68/survnet/survnet.gd:1208-1244` | `SafeBuf` bounds-checks V67-V69 packets (10k fuzz green) and `world.gd` checks rifle LOS/range/rate, but ENet/UDP bind `*` (`0.0.0.0`, not LAN-only), `vehnet` allows client vehicle noclip, and `_host_airhit` trusts client `raw<=200` damage. |
| 19 | **Files and secrets** | **7/10** | `data/v58/roles.json:5`, `fps/v67/navbake/navbake.gd:120`, `native/README.md:3-5` | Zero runtime `str_to_var`/`GDScript.new`, `res://`-only `ResourceLoader`, `allow_objects=false` on `bytes_to_var`, and clean secret sweep, minus plaintext `'gm_password': 'reach-dev'` in `roles.json`, unhashed `navbake` `get_var()`, and prose-only `godot-cpp` pin. |
| | **Master Total** | **`85/190`** | **`44.7/100`** | **Blind-sealed `2026-12-13T15:35:28Z`** |

## 2. System Scores (`0–10` · `source trace`)

| System | Score | Evidence (`path:line`) | Findings (`source trace`) |
|---|---:|---|---|
| **Soldier sim** | **5/10** | `native/reach_soldier/src/brain_pool.cpp:64-120`, `fps/v66/brains/brains.gd:137-146`, `native/reach_sight/src/reach_sight.cpp:99-102` | Threaded C++ `ReachBrainPool`, A* navgrid, and capsules work solo, but omit all 6 joiners from squad orders, Marine FF, and 300 m LOD, run unlocked live, fire 1,000 C++ `Variant` calls/tick at 200 units, and call unpatched `reach_sight`. |
| **Soldier drawing and hits** | **5/10** | `fps/v63/determ/hitrig.gd:112-171`, `fps/v66/crowd/crowd.gd:41-42`, `native/reach_soldier/src/pose.cpp:906-912` | Plain-node `HitRigV63` OBBs, 1-draw `SkinLook`, and `CrowdV66` MultiMeshes work, offset by 2-pass near bones, `unhook_on=false`, GDScript `_skin_cpu`, host-only 250 m hit LOD, `_process` rider hits, raw `Node3D*` in `ReachPose`, and O(N) >48 m rays. |
| **Flight and vehicles** | **4/10** | `fps/vehicles/flight_plane.gd:167-174`, `fps/actors/dropship/controller.gd:539-555`, `fps/v66/lance/guns.gd:257-298` | Broad roster and `FlightModel` split, hurt by 12 `v58`-`v69` velocity overwrites, static `FF._cid` globals, `0.25 deg` collision loops, `_process` Lance hits, per-missile `Shader.new()` compiles, overwritten shell speed, and unsynced Elephant/Cobra/Walker/Engine states. |
| **Combat and waves** | **4/10** | `fps/v67/survival/beetle_drive.gd:169-180`, `fps/v67/survival/bomberruns.gd:56-63`, `fps/v68/fortturret/fortturret.gd:520` | Pooled waves, fortress guns, and GPU `rounds.gd` tracers work solo, but Beetles/Bombers/Cicadas ignore all 6 joiners, joiner AA missiles don't home, `FortTurrets` shoot corpses, 5 splash loops run O(N) ray storms, and endless waves couple to host FPS. |
| **Networking** | **4/10** | `data/v67/net.json:7`, `fps/v67/net/world.gd:102-111`, `fps/v67/vehnet/vehnet.gd:665-724` | `SafeBuf` binary ENet codec, LAN beacon, rifle LOS checks, survival mirror, and `lanveh` buys work, but `max_players=6` blocks #7, `world.gd` leaks `shots_sent`/`shots_rx`/`ids`/`order_log`, ENet/UDP bind `*`, `vehnet` allows noclip, and `_host_airhit` trusts `raw<=200`. |
| **Boot** | **3/10** | `project.godot:14`, `build/golden_lane_g16/golden_boot_world_check_8432.txt:1`, `build/BUILD_RESULT.json:4157-4178` | Boots 2D `app.tscn`, runs `gl_compatibility` (`shader_cache=false`, 15-45 s stalls), builds/buries Spirit hangar 6 km down, peaks at 2.9 GB RAM (over 2 GB gate with 4 units), ships over RED `boot`/`watchdog` gates, and misses 522/532 Anvil edge-caps. |
| **World and UI** | **4/10** | `fps/v68/perf68/perf68_node.gd:121`, `fps/ui/hud.gd:171-173`, `build/_logs/smoke_PLAY.txt:761` | 12 km terrain tiles, 3D tacmap/hexgrid, and `Perf68` ranges work, but merged Anvil misses 522/532 edge-caps, `Perf68` reads missing `possession.get('current')`, `hud.gd` duplicates `heli2`, 8+ `.cfg` writers bypass `safe_cfg`, and `FlightRecorder` ignores 3D play. |

## 3. Six Section 19-Area Scorecards (`source trace` · full multi-ref arrays in `CRV-02_SCORES.json`)

### 3.1 Soldier brain and C++ (`83/170` · `48.8%`)

| # | Area | Score | Evidence (`path:line`) | Notes (`source trace`) |
|---:|---|---:|---|---|
| 1 | Architecture | 5 | `native/reach_soldier/src/brain_pool.cpp:36-78` | C++ kernels isolated; C++ snapshot omits `net_enemies`. |
| 2 | Code craft | 5 | `native/reach_soldier/src/nav_grid.cpp:1-60` | Clean C++17 vs. 900+L untyped `director`/`brain.gd` & reflection. |
| 3 | Calls / hot paths | 4 | `fps/v66/cpp/cpp.gd:103-196` | Per-soldier `cpp.gd` calls & 1,000 `sync_nodes` reflections/tick. |
| 4 | Tuning in data | 6 | `data/merge02/soldiers.json:437-520` | `soldiers.json`/`brains.json`; some C++ squad weights hardcoded. |
| 5 | Full-game scale | 4 | `fps/v66/brains/brains.gd:137-146` | 1 `player_proxy` breaks 7p squad orders, FF, & 300 m LOD. |
| 6 | Perf engineering | 6 | `native/reach_soldier/src/capsules.cpp:1-80` | C++ A*, capsules, brain pool & `SpreadPairs`; no SIMD. |
| 7 | Memory | 5 | `native/reach_soldier/src/brain_pool.cpp:121-163` | Flat C++ vectors; per-tick `PackedFloat64Array` allocs in `cpp.gd`. |
| 8 | Threading | 6 | `native/reach_soldier/src/brain_pool.cpp:64-120` | 8 guarded C++ threads (`shared_ptr<Snapshot>`); unlocked live reads. |
| 9 | Correctness | 4 | `native/reach_sight/src/reach_sight.cpp:99-102` | Active unpatched `reach_sight` (`nullptr`=hit); Marines FF joiners. |
| 10 | Determinism | 5 | `build/golden_lane_g16/golden_soldier_trace_check_8432.txt:1-15` | 3-seed lockstep golden passes; live play runs unlocked pool. |
| 11 | Networking | 3 | `fps/merge02/brain.gd:264-277` | `brain.gd` sees `net_enemies`; `ReachBrainPool` drops `-2002..-2007`. |
| 12 | Save safety | n/a | — | n/a |
| 13 | Measuring | 6 | `fps/merge02/soldier.gd:410-414` | `SMProfV59` (`brain_us`), `SpreadPairs`, `FloorWalkV66` timers. |
| 14 | Logging / crash | 4 | `native/reach_sight/src/reach_sight.cpp:99-102` | `reach_sight` cast bug yields silent false hits; no crash trail. |
| 15 | Testing | 7 | `tests/golden/run_golden.py:1-70` | 3-seed golden traces, `squad_warm_unit`, C++ fuzz; no 7p brain test. |
| 16 | Dead code | 4 | `fps/v66/cpp/cpp.gd:15-24` | Keeps GDScript `_legs_gd` fallbacks & legacy `REACH_*` AI flags. |
| 17 | Build & upkeep | 3 | `native/README.md:3-7` | Gitignored DLLs, stale `SConstruct`, unapplied diff, debug `.so`. |
| 18 | Net/cheat safety | n/a | — | n/a |
| 19 | Files & secrets | 6 | `native/README.md:5` | Prose-only `godot-cpp` pin; unhashed `navbake` `get_var()`. |
| | **Total** | **83/170** | **48.8%** | |

### 3.2 Soldier bodies, animation and hits (`81/170` · `47.6%`)

| # | Area | Score | Evidence (`path:line`) | Notes (`source trace`) |
|---:|---|---:|---|---|
| 1 | Architecture | 5 | `fps/v63/determ/hitrig.gd:49-70` | Plain-node `HitRigV63` & `Motion` split; riders pose hits in `_process`. |
| 2 | Code craft | 4 | `fps/merge021/motion.gd:1097-1488` | 1,640L `motion.gd` (391L `_pose`), untyped `s`, copied IK/arms. |
| 3 | Calls / hot paths | 4 | `fps/v66/skinsoldier/pose_from_parts.gd:34-56` | 2-pass near bones; ~2,000 GDScript `HitRigV63` `Node3D` poses/tick. |
| 4 | Tuning in data | 5 | `data/merge02/soldiers.json:4-60` | JSON tables used, but `motion.gd` hardcodes `CADENCE`. |
| 5 | Full-game scale | 4 | `fps/v61/perf/soldier_cost.gd:45-46` | `CrowdV66` scales draws; `PerfCostV61` off on host, O(N) rays >48 m. |
| 6 | Perf engineering | 5 | `fps/v66/skin/skin_look.gd:51-67` | 1-draw skin shader + C++ `crowd_fill`; `unhook_on=false` & `_skin_cpu`. |
| 7 | Memory | 4 | `fps/v66/crowd/crowd.gd:83-85` | `CrowdV66` reallocs float32 buffers & leaks IDs; ~4k `net_state` Dicts/s. |
| 8 | Threading | 3 | `fps/v66/crowd/crowd.gd:112-128` | Main-thread `HitRigV63`/`Motion`/`_skin_cpu`; async `pose_due` read. |
| 9 | Correctness | 4 | `native/reach_soldier/src/pose.cpp:906-912` | `ReachPose` holds 18 raw `Node3D*`; >250 m from host skips 9/10 poses. |
| 10 | Determinism | 5 | `fps/merge02/soldier.gd:126-134` | Seeded `lowbias32` & tick hit-lerp; `_process` rider hits & async LOD. |
| 11 | Networking | 5 | `fps/merge02/soldier.gd:183` | Compact `net_state`; `net_proxy` skips `hitrig_v63` (freezes hidden). |
| 12 | Save safety | n/a | — | n/a |
| 13 | Measuring | 6 | `fps/merge021/motion.gd:385-389` | `Motion` `prof_us`, `CrowdV66.stats`, `SoldierHits.stats`. |
| 14 | Logging / crash | 5 | `fps/v66/skinfold/skinfold.gd:83-96` | `SkinFold`/`SkinSoldier` census prints & `HITS-SHADOW` diagnostics. |
| 15 | Testing | 7 | `fps/merge021/motion.gd:29-31` | 37.5k-ray `SoldierHits` parity, `crowd_handoff`, red controls. |
| 16 | Dead code | 3 | `fps/merge021/motion.gd:44-45` | `Motion.enabled()=true` leaves `_animate()` & unhook code dead. |
| 17 | Build & upkeep | 4 | `fps/v66/skinsoldier/skinsoldier.gd:50-97` | 20+ `REACH_*` body/skin/crowd switches across `v58..v66`. |
| 18 | Net/cheat safety | n/a | — | n/a |
| 19 | Files & secrets | 8 | `fps/v66/skinfold/skinfold.gd:274-330` | Internal `res://` `.glb`/JSON loads only; zero secrets. |
| | **Total** | **81/170** | **47.6%** | |

### 3.3 Networking, sessions and saves (`85/190` · `44.7%`)

| # | Area | Score | Evidence (`path:line`) | Notes (`source trace`) |
|---:|---|---:|---|---|
| 1 | Architecture | 5 | `fps/v67/net/session.gd:1-90` | Host-auth `v67/net` bolted to client-driven `vehnet` & 1,610L `survnet`. |
| 2 | Code craft | 4 | `fps/v67/net/safe_buf.gd:1-75` | `SafeBuf`/`safe_cfg` clean; `survnet`/`vehnet` untyped monoliths. |
| 3 | Calls / hot paths | 4 | `fps/v67/vehnet/vehnet.gd:386-403` | Binary ENet avoids RPCs; `world.gd` churns Dicts & hot `load()`. |
| 4 | Tuning in data | 6 | `data/v67/net.json:1-25` | `net`/`vehnet`/`survnet.json`; `vehnet` hardcodes `falcon`/`hawk`. |
| 5 | Full-game scale | 3 | `data/v67/net.json:7` | `max_players: 6` refuses 7th player (`6/6 players`). |
| 6 | Perf engineering | 5 | `fps/v67/net/codec.gd:1-90` | Type-38 shot batching (-26% B/shot); O(n) `hist.pop_front()` & churn. |
| 7 | Memory | 2 | `fps/v67/net/world.gd:102-111` | `world.gd` leaks `shots_sent`, `shots_rx`, `ids`, & `order_log`. |
| 8 | Threading | 3 | `fps/v67/net/session.gd:325` | Main-thread ENet `poll()` stalls 15-45 s on loads (120 s timeout hack). |
| 9 | Correctness | 4 | `fps/v67/net/session.gd:396-401` | `SafeBuf` solid, but player #7 refused, seats race, joiner AA no `tgt`. |
| 10 | Determinism | 4 | `fps/v68/survnet/survnet.gd:615-642` | Joiners integrate bombs by local `dt`; AA lacks `tgt`; `now_ms()` extrap. |
| 11 | Networking | 4 | `fps/v67/net/session.gd:91-95` | Beacon, soldier/turret sync, `lanveh` work; 6-cap, split-brain, leaks. |
| 12 | Save safety | 5 | `fps/systems/safe_cfg.gd:9-22` | `.tmp` swaps in `safe_cfg`/`save_file`; zero migration & 8+ raw saves. |
| 13 | Measuring | 6 | `fps/v68/survnet/survnet.gd:83-99` | Byte/rate counters in `session`/`survnet`; `net_core` runs PowerShell. |
| 14 | Logging / crash | 4 | `fps/v67/vehnet/vehnet.gd:713` | `SURVIVAL_HOST.bat` deletes `.log`; hot `print()`; no crash net dump. |
| 15 | Testing | 6 | `tests/v69lan/fuzz_host.gd:27-77` | 10k `fuzz_host`/`fuzz_client`, `safe_cfg_unit`; `six_hold` stopped at 6p. |
| 16 | Dead code | 3 | `fps/v68/survnet/survnet.gd:189-191` | `survnet` keeps deleted `SurvBaseGuns` chairs; dead `m02_replica.gd`. |
| 17 | Build & upkeep | 4 | `build/SURVIVAL_HOST.bat:202-207` | `SURVIVAL_HOST.bat` scrapes stdout via PowerShell to OneDrive `J-125`. |
| 18 | Net/cheat safety | 6 | `fps/v67/net/session.gd:106` | `SafeBuf` + rifle LOS, but `*` (`0.0.0.0`) bind, noclip, `raw<=200` trust. |
| 19 | Files & secrets | 7 | `sim/save/save_file.gd:240` | No wire `bytes_to_var`; `save_file` unhashed; `net_core` runs PowerShell. |
| | **Total** | **85/190** | **44.7%** | |

### 3.4 Combat and waves (`78/180` · `43.3%`)

| # | Area | Score | Evidence (`path:line`) | Notes (`source trace`) |
|---:|---|---:|---|---|
| 1 | Architecture | 4 | `fps/systems/combat.gd:341-355` | No unified damage bus; `load()` hook chain, 6 WFX layers, 1p `surv.gd`. |
| 2 | Code craft | 4 | `fps/v67/survival/baseguns.gd:209-223` | 5 copy-pasted splash loops with conflicting LOS/falloff; dual `rifle.gd`. |
| 3 | Calls / hot paths | 4 | `fps/systems/effects.gd:53-71` | Hot `load()` in `effects`/`surv`; per-call `get_environment()` in WFX. |
| 4 | Tuning in data | 6 | `data/v67/survival_waves.json:1-40` | Waves/turrets in JSON; magic numbers in `combat.gd` & `beetle_drive.gd`. |
| 5 | Full-game scale | 3 | `data/v67/survival_waves.json:5` | `cap_alive: 80` (`40` laptop), O(N) blast rays, bosses ignore 6 joiners. |
| 6 | Perf engineering | 5 | `fps/v66/gunlook/rounds.gd:264-268` | GPU `rounds.gd` MultiMeshes, offset by O(N) blast rays & 527 pinned mats. |
| 7 | Memory | 4 | `fps/v67/survival/surv.gd:60` | Craft pooled; `surv.log_rows`/`ride.rides`/`strike.events` grow forever. |
| 8 | Threading | 2 | `fps/v67/survival/surv.gd:766-773` | Zero worker threads; waves, turret LOS, & blast rays on main thread. |
| 9 | Correctness | 4 | `fps/v67/survival/bomberruns.gd:56-63` | Bosses/Cicadas ignore joiners; `FortTurrets` shoot corpses; `R22` error. |
| 10 | Determinism | 4 | `fps/v67/survival/surv.gd:329-336` | Seeded RNG, broken by FPS/draw-call endless governor & `get_ticks_msec()`. |
| 11 | Networking | 3 | `fps/v67/survdrop/survdrop.gd:735-739` | Bosses ignore joiners, joiner AA doesn't home, `StrikeV69` unsynced (OFF). |
| 12 | Save safety | n/a | — | n/a |
| 13 | Measuring | 6 | `fps/v67/survival/surv.gd:61-63` | 20+ `surv.stats` + 1 Hz `surv.trace`; `log_rows`/`trace` uncapped. |
| 14 | Logging / crash | 4 | `fps/systems/combat.gd:155` | `R22` hull error every boot; zero wave/seed crash trail. |
| 15 | Testing | 6 | `tests/v69turrets/lan_missile.gd:38-49` | Strong `*_CONTROL` red checks; zero multi-player boss/AA-homing checks. |
| 16 | Dead code | 3 | `fps/weapons/rifle.gd:239` | Space capital/nuke code, legacy `rifle.fire()`, `feedback.gd`, 40+ flags. |
| 17 | Build & upkeep | 4 | `build/SURVIVAL_HOST.bat:261` | Banned-click gate in `rule_checks.py`; relies on `.bat` env curation. |
| 18 | Net/cheat safety | 4 | `fps/v68/survnet/survnet.gd:1208-1244` | Rifle checks LOS, but `_host_airhit` trusts `raw<=200` & `_host_claim` 45 m. |
| 19 | Files & secrets | 8 | `data/v69/fortweap.json:1-30` | JSON data and `res://` loads only; zero secrets. |
| | **Total** | **78/180** | **43.3%** | |

### 3.5 Vehicles and flight (`72/180` · `40.0%`)

| # | Area | Score | Evidence (`path:line`) | Notes (`source trace`) |
|---:|---|---:|---|---|
| 1 | Architecture | 3 | `fps/v58/vehicle_v58.gd:552-622` | 12 `v58`-`v69` layers + 20+ meta bags; `StallV69` undoes `BFJetStallV66`. |
| 2 | Code craft | 3 | `fps/v68/freefall/freefall.gd:19-46` | 1,420-1,688L untyped monoliths, 20+ `actor_id` hacks, static `FF._cid`. |
| 3 | Calls / hot paths | 3 | `fps/actors/dropship/controller.gd:539-555` | `0.25 deg` `pose_clear` loop, dup `SettleV66` rays, fade `find_children`. |
| 4 | Tuning in data | 4 | `fps/v69/mothp3/mothp3.gd:95-120` | 30+ cascading vehicle JSONs, live `c.tuning` mutation, `100.0` shell speed. |
| 5 | Full-game scale | 4 | `fps/systems/demo.gd:778-801` | `_desert_idle_v66` sleeps far craft; Elephant/Cobra/Engine/Walker unsynced. |
| 6 | Perf engineering | 4 | `fps/v66/vehsweep/missiles.gd:49-61` | `cp66` proxy & `vehsmoke` vs. 2 `Shader.new()`/missile & GDScript IK. |
| 7 | Memory | 3 | `fps/v61/veh/climb.gd:36-45` | Per-tick `BoxShape3D` allocs, per-missile `Shader.new()`, unbounded logs. |
| 8 | Threading | 2 | `fps/v66/vulghost/vulengines.gd:261-267` | 1-thread vehicle/walker sim; `vulengines.gd` raycasts in `_process()`. |
| 9 | Correctness | 4 | `fps/v58/vehicle_v58.gd:1082-1086` | `custom_integrator` stops NaNs; `_launch_shell` overwrites `sol.speed`. |
| 10 | Determinism | 4 | `build/golden_lane_g16/golden_flight_tape_check_8432.txt:1-15` | 3-seed `golden_flight_tape` passes; `LanceGunsRunner` hits in `_process`. |
| 11 | Networking | 4 | `fps/v67/vehnet/vehnet.gd:690-698` | Client `T_VDRIVE` skips sweeps; speed cap checks only `falcon`/`hawk`. |
| 12 | Save safety | n/a | — | n/a |
| 13 | Measuring | 5 | `fps/v65/walker/rig.gd:1088-1092` | `walker`/`airdmg` `usec` stats; `imp_us` Dict alloc/hit & `mgr.log_rows`. |
| 14 | Logging / crash | 4 | `fps/v66/enginedmg/engines.gd:103` | Hot `print()` in `engines`/`gearnet`/`vehnet`; missing `cobra`/`grizzly.png`. |
| 15 | Testing | 7 | `build/golden_lane_g16/golden_flight_tape_check_8432.txt:1-15` | `ri_*` flight gauges, 3-seed `golden_flight_tape`, red controls; light LAN. |
| 16 | Dead code | 3 | `fps/v68/freefall/freefall.gd:58` | 22 flight flags folded via `FOLDED`, leaving dead branches & `BFJetStall`. |
| 17 | Build & upkeep | 4 | `fps/v66/vehsweep/pelican.gd:28-75` | 5 MB+ `pelican77_skin.tscn` & 15-file trace depth per aircraft tick. |
| 18 | Net/cheat safety | 3 | `fps/v67/vehnet/vehnet.gd:403` | Client `T_VDRIVE` (`1.5x max + 5`) has zero server wall/terrain check. |
| 19 | Files & secrets | 8 | `data/v68/freefall.json:1-25` | Internal `res://` JSONs and scenes only; zero secrets. |
| | **Total** | **72/180** | **40.0%** | |

### 3.6 World, loading and interface (`72/180` · `40.0%`)

| # | Area | Score | Evidence (`path:line`) | Notes (`source trace`) |
|---:|---|---:|---|---|
| 1 | Architecture | 3 | `project.godot:14` | Boots 2D `app.tscn`; Desert builds & buries Spirit hangar 6 km down. |
| 2 | Code craft | 4 | `fps/v68/perf68/perf68_node.gd:121` | Clean `LOADLEDGER`/`safe_cfg` vs. dup `hud.gd` `heli2` & `perf68_node` bug. |
| 3 | Calls / hot paths | 4 | `fps/systems/camera_director.gd:108-155` | `Perf68` slices shadows; `camera_director` runs 5 `cast_motion` in `_process`. |
| 4 | Tuning in data | 5 | `build/SURVIVAL_HOST.bat:195-201` | Desert/UI JSONs overlaid by ~30 `REACH_DES*` env lines in `.bat`. |
| 5 | Full-game scale | 4 | `build/golden_lane_g16/golden_boot_world_check_8432.txt:1` | 12 km terrain tiles & `Perf68` ranges; `2.9 GB` boot RAM with hangar. |
| 6 | Perf engineering | 4 | `project.godot:43-46` | Shared rock mats & `LOADLEDGER`; `gl_compatibility` (`shader_cache=false`). |
| 7 | Memory | 3 | `build/golden_lane_g16/golden_boot_world_check_8432.txt:1` | Fails `MEMGATE` at `2.9 GB` vs `2.0 GB`, keeps hangar, allocs `SphereShape3D`. |
| 8 | Threading | 3 | `fps/v67/firstshot/firstshot.gd:237` | `firstshot` disables threaded load (GLTF SIGSEGV); `_process` casts. |
| 9 | Correctness | 3 | `build/_logs/smoke_PLAY.txt:761` | 522/532 Anvil `EDGECAPS_V68` fail (`10 caps added`); `possession` bug. |
| 10 | Determinism | 5 | `build/golden_lane_g16/golden_boot_world_check_8432.txt:1-15` | Seeded world (`golden_boot_world`); `camera_director` uses render `dt`. |
| 11 | Networking | 4 | `fps/v69/flyin/flyin.gd:120-145` | `FlyIn` & `hexgrid` work; 15-45 s load/shader stalls starve ENet. |
| 12 | Save safety | 4 | `fps/systems/demo.gd:733` | `demo.gd` uses `safe_cfg`; `body_settings`/`feel`/`hud2`/`vehicle_tuning` don't. |
| 13 | Measuring | 6 | `fps/v69/loadledger/ledger.gd:15-37` | `LOADLEDGER` stage/hitch logs, `MemTrace`, `Perf68.stats`; 2D perf HUDs. |
| 14 | Logging / crash | 3 | `client/diagnostics/recorder.gd:341-380` | `FlightRecorder` unwired from 3D, `.bat` deletes `.log`, 60+ `EDGECAPS` warns. |
| 15 | Testing | 6 | `tests/v68labelfix/ri_labelfix.gd:27-35` | `ri_labelfix`/`golden_boot_world` exist; `BUILD_RESULT.json` shipped RED. |
| 16 | Dead code | 2 | `tools/buildloop/switch_count.json:2` | 225k LOC 2D code, buried hangar, 811 switches, 194 orphaned `v572..v65`. |
| 17 | Build & upkeep | 3 | `tools/buildloop/manifests/G16.json:3` | `G16.json` binary-patches 4.12 GB `.pck` out-of-git (12 stale files); V58 cfg. |
| 18 | Net/cheat safety | n/a | — | n/a |
| 19 | Files & secrets | 6 | `data/v58/roles.json:5` | Plaintext `'gm_password': 'reach-dev'` in `roles.json`; `where bash` exec. |
| | **Total** | **72/180** | **40.0%** | |

## 4. Top 10 Risks to the 26 Dec Demo (Worst First · all `source trace`)

**1. Hardcoded 6-player cap rejects the 7th player out of the box** (`source trace`) — `data/v67/net.json:7`, `fps/v67/net/session.gd:91-95`, `fps/v67/net/session.gd:396-401`  
*What goes wrong:* `max_players` is `6` (host + 5 joiners), `SURVIVAL_HOST.bat` omits `REACH_NET_MAX_PLAYERS`, and `six_hold.gd` tests 6. *Failing case:* Costa hosts `SURVIVAL_HOST.bat` + 6 friends join; friend #6 is kicked at `HELLO` with `"game is full (6/6 players)"`.

**2. C++ `ReachBrainPool` omits all 6 remote LAN joiners (AI LOD, hitbox LOD, squad sharing, Marine FF)** (`source trace`) — `fps/v66/brains/brains.gd:137-146`, `fps/v66/brains/brains.gd:247-255`, `fps/v66/brains/brains.gd:278-306`  
*What goes wrong:* `Brains.tick` publishes only host `d.player_proxy` (`-1000`), omitting `world.remotes` (`-2002..-2007`): >300 m from host throttles AI to 1 Hz, >250 m skips 9/10 hit poses, squads drop joiners, and `friend_in_line` ignores joiners. *Failing case:* Costa flies 400 m north while 6 friends defend Anvil walls: enemies 5 m from joiners drop to 1 Hz thinking / 3 Hz hitboxes, and UNSC Marines shoot straight through the 6 friends.

**3. Survival Titan Beetles, Dragonfly Bombers, and Cicada gunners ignore all 6 remote LAN joiners** (`source trace`) — `fps/v67/survival/beetle_drive.gd:169-180`, `fps/v67/survival/bomberruns.gd:56-63`, `fps/v67/survdrop/survdrop.gd:735-739`  
*What goes wrong:* Beetle aggro, Bomber dive targeting, and Cicada gunner priority read only host `game.player`, ignoring `world.remotes`. *Failing case:* While Costa respawns or flies away, 6 friends intercepting a Beetle + Bomber wave in the desert are ignored by every boss and bomber run.

**4. 2.9 GB boot baseline + unbounded shot/ID/log growth risk swap thrash over a 3-hour night** (`source trace`) — `build/golden_lane_g16/golden_boot_world_check_8432.txt:1`, `fps/v67/net/world.gd:102-111`, `fps/v67/net/world.gd:1185-1251`  
*What goes wrong:* Boot peaks at `2.9 GB` (over 2 GB gate with 4 units, buried hangar, 527 pinned mats), `world.gd` grows `shots_sent`/`shots_rx`/`ids` forever, and `log_rows` never prune. *Failing case:* 2h into endless 200-unit waves (500k+ NPC shots, ~4k `net_state` Dicts/s), leaks push 16 GB friend laptops into swap stalls and ENet drops.

**5. Multi-second GLSL compile & GDScript CPU-skinning freezes (`shader_cache=false`) stall ENet** (`source trace`) — `project.godot:43-46`, `fps/v67/net/session.gd:325`, `fps/v66/vehsweep/missiles.gd:49-61`  
*What goes wrong:* `shader_cache=false` forces cold compiles; `missiles.gd` compiles 2 `Shader.new()` strings/missile, `CrowdV66._learn_walk` runs uncapped GDScript `_skin_cpu` loops, and stalls block `session.poll()`. *Failing case:* Firing Elephant AA / OOB missiles as new Covenant pools enter 60 m freezes the main thread for seconds, rubberbanding vehicles or dropping peers.

**6. Unpatched `reach_sight` C++ cast bug active in `SURVIVAL_HOST.bat` + raw `Node3D*` in `ReachPose`** (`source trace`) — `native/README.md:33`, `native/reach_sight/src/reach_sight.cpp:99-102`, `native/reach_soldier/src/pose.cpp:906-912`  
*What goes wrong:* `REACH_HEARNATIVE_V68=on` hits unpatched `reach_sight.near_nodes` (`cast_to<Node3D>` lacks `CharacterBody3D` registration and `nd==nullptr` evaluates true); `ReachPose` dereferences 18 raw `Node3D*` pointers without `ObjectID` checks. *Failing case:* Gunshot hearing queries falsely alert soldiers map-wide, and freeing/swapping a soldier weapon (`n_[15]`) while `ReachPose` is bound risks a host segfault.

**7. 522 of 532 Anvil Firebase collision edge-caps fail to place in merged mode** (`source trace`) — `build/_logs/smoke_PLAY.txt:96-115`, `build/_logs/smoke_PLAY.txt:761`, `tests/golden/README.md:120`  
*What goes wrong:* In merged Anvil (`"mode": "merged"`), `EDGECAPS_V68` fails lookup 60+ times and adds only 10 of 532 expected edge-caps. *Failing case:* Players and AI defending Anvil stairs, ramps, and walkways snag or pop on uncapped collision seams.

**8. Split-brain LAN vehicles & turrets: unsynced Elephant/Cobra/Walker states, non-homing joiner AA, seat races** (`source trace`) — `fps/v68/survnet/survnet.gd:1588-1602`, `fps/v67/vehnet/vehnet.gd:690-698`, `fps/v67/vehnet/vehnet.gd:764-808`  
*What goes wrong:* `ElephantDeploy`/`ElephantAA`, `CobraLock`, `EngV66`, & `WalkerV65` lack `vehnet` sync; `_join_autoshot` omits `tgt` so joiner AA missiles fly straight; `_host_drive` checks `dropmode` only for `falcon`/`hawk`; seats race. *Failing case:* Friends using Elephant roof AA, boosting a Vulture, or watching base AA pods see desynced vehicles, straight missiles missing Cicadas, and 1-RTT seat ejections.

**9. 200-soldier main-thread physics/hitbox/blast cliff (or 80-cap wave-governor starvation)** (`source trace`) — `fps/v61/perf/soldier_cost.gd:45-46`, `fps/v63/determ/hitrig.gd:112-171`, `fps/v67/survival/surv.gd:540-563`  
*What goes wrong:* `PerfCostV61` is off on hosts; within 250 m, 200 units run 1,000 C++ reflections/tick + ~2,000 GDScript `HitRigV63` poses/tick + O(200) blast ray loops, while `survival_waves.json` caps at 80 and throttles >14 ms / 950 draws. *Failing case:* Default config starves waves <=80 units; raising `cap_alive` to 200 pushes heavy bomber/beetle ticks past 16.7 ms.

**10. Blind LAN-night crash trail (`FlightRecorder` unwired + `.bat` deletes log) & promoted RED build gate** (`source trace`) — `build/BUILD_RESULT.json:4157-4178`, `client/diagnostics/recorder.gd:341-380`, `build/SURVIVAL_HOST.bat:264`  
*What goes wrong:* `G16` shipped with `rules.verdict: RED` (`boot`/`watchdog`) via out-of-git `.pck` patching; `FlightRecorder` logs no build SHA, seed, or 3D trail; `SURVIVAL_HOST.bat` runs `del "%LOG%"`. *Failing case:* Restarting `SURVIVAL_HOST.bat` after a 26 Dec crash wipes `survival_host.log` while `crash_*.json` lacks build SHA, seed, wave clock, and 3D events.

## 5. Comparison & Delta Table vs. 11 Dec (`V68_2` -> `main ed0cec89`)

| Metric | 11 Dec (`V68_2`) | 13 Dec (`main ed0cec89`) | Delta | Notes |
|---|---:|---:|---:|---|
| **Master Total (`/ 190`)** | **83 / 190** | **85 / 190** | **+2** | Blind-sealed `2026-12-13T15:35:28Z` (318 verified citations). |
| **Normalized (`/ 100`)** | **43.7 / 100** | **44.7 / 100** | **+1.0** | 138 commits since `V69` (`1,488` files, `+28,521 / -13,957` lines). |

> **Baseline note (`QUESTIONS/01_missing_v68_2_review_md.md`):** `GEMINI_CODE_REVIEW_V68_2_2026-12-11.md` (`83 / 190`, listed in `WEEKEND_REBUILD_REPORT_2026-12-12.zip` `INDEX.md` lines 15, 18 under cloud `reviews/`, findings `F1`–`F25` in `REBUILD_PLAN_2026-12-11.md` lines 53–80) is absent on `INSTALLATION-00`. Individual `V68_2` row integers are left `unverified*` rather than guessed (on-disk `CRV-01` `V69` peers `Claude 87` / `Astra 85` / `Sol 76` shown for reference), with `ed0cec89` `file:line` refs for every move/offset.

| # | Area | `V68_2` | `V69` (C/A/S) | `ed0cec89` | Move | `ed0cec89` `file:line` Behind Move / Offset (`source trace`) |
|---:|---|---:|---:|---:|---|---|
| 1 | Architecture | unverified* | 3/4/4 | **4** | **Flat** | `fps/vehicles/flight_model.gd:23-61` & `fps/systems/demo.gd:43-45` split flight + `veh58` (`F17/F19`), offset by buried hangar (`fps/v66/desert/desert_game_node.gd:315-316`, `F4`). |
| 2 | Code craft | unverified* | 5/5/5 | **4** | **Flat** | `fps/v67/net/safe_buf.gd:1-75` & `fps/systems/safe_cfg.gd:9-22` offset by 1,610L `fps/v68/survnet/survnet.gd:1-120`, dup `fps/ui/hud.gd:171-173`, & `fps/v68/perf68/perf68_node.gd:121`. |
| 3 | Calls / hot paths | unverified* | 4/3/4 | **4** | **Flat** | `fps/soldier_draw/soldier_hits.gd:35-56` (`F14`) & `fps/v66/crowd/crowd.gd:12` `preload`s, offset by 1,000 C++ reflections/tick (`native/reach_soldier/src/soldier_store.cpp:230-247`, `F15`). |
| 4 | Tuning in data | unverified* | 7/7/6 | **5** | **Flat** | `data/v69/fortweap.json:1-30` & 170 data syncs (`Step 6e`), offset by 30+ vehicle JSONs (`F17`), `fps/merge021/motion.gd:1064`, & `fps/v58/vehicle_v58.gd:1086`. |
| 5 | Full-game scale | unverified* | 3/3/3 | **3** | **Blocked** | Cap `4->6` (`data/v67/net.json:7`, `F12`) still rejects #7 (`fps/v67/net/session.gd:396-401`); `fps/v66/brains/brains.gd:137-146` & bosses ignore joiners. |
| 6 | Perf engineering | unverified* | 5/5/5 | **5** | **Offset** | `CrowdV66` ON (`fps/v66/crowd/crowd.gd:28-29`, `F6`), `SoldierHits` (`F14`), & rock mats (`F5`), offset by `project.godot:46` (`shader_cache=false`) + `fps/v66/vehsweep/missiles.gd:49-61`. |
| 7 | Memory | unverified* | 5/4/4 | **3** | **Down (-)** | `fps/systems/demo.gd:66-68` capped `frame_times` (`F3`), **but** `build/golden_lane_g16/golden_boot_world_check_8432.txt:1` hits **2.9 GB** & `fps/v67/net/world.gd:102-111` leaks forever. |
| 8 | Threading | unverified* | 2/6/4 | **5** | **Up (+)** | `ReachBrainPool` worker pool ON by default (`fps/v66/brains/brains.gd:52-53`, `native/reach_soldier/src/brain_pool.cpp:64-120`) with quit teardown (`F1`). |
| 9 | Correctness | unverified* | 5/4/4 | **4** | **Offset** | Fixed `0xC0000005` quit crash (`fps/systems/quit_clear.gd:11-59`, `F1`), C++ bounds (`F16`), & Warthog NaNs (`fps/v67/vehnet/vehnet.gd:281-287`), **offset** by unpatched `native/reach_sight/src/reach_sight.cpp:99-102`, raw `Node3D*` (`native/reach_soldier/src/pose.cpp:906-912`), & 10/532 `EDGECAPS_V68` (`build/_logs/smoke_PLAY.txt:761`). |
| 10 | Determinism | unverified* | 6/5/3 | **5** | **Up (+)** | Seeded RNG (`fps/v67/survival/baseguns.gd:71-76`, `F25`) & lockstep golden (`build/golden_lane_g16/golden_soldier_trace_check_8432.txt:1-15`), capped at 5 by unlocked `fps/v66/brains/brains.gd:149-153` & `_process` Lance (`fps/v66/lance/guns.gd:257-271`). |
| 11 | Networking | unverified* | 4/4/3 | **4** | **Offset** | Added `fps/v67/net/beacon.gd:1-90`, PC names, type-38 shots, turret sync, & `fps/v69/lanveh/lanveh.gd:1-90` (`F13`), **offset** by 6-cap (`fps/v67/net/session.gd:396-401`), boss blindness (`fps/v67/survival/beetle_drive.gd:169-180`), & non-homing AA (`fps/v68/survnet/survnet.gd:1588-1602`). |
| 12 | Save safety | unverified* | 6/4/4 | **5** | **Up (+)** | Added `.tmp` swap `fps/systems/safe_cfg.gd:9-22` & motion clamp (`fps/systems/demo.gd:696`, `F2`), capped at 5 by 8+ bypassing writers (`fps/v59/escmenu/body_settings.gd:122`) & `sim/save/save_file.gd:16`. |
| 13 | Measuring | unverified* | 5/7/6 | **6** | **Up (+)** | Added always-on boot stage & >100 ms hitch ledger `fps/v69/loadledger/ledger.gd:15-37` (`LOADLEDGER`, `Step 2`). |
| 14 | Logging / crash | unverified* | 5/4/4 | **4** | **Flat** | Added `tests/rules/native_probe.gd:1-30` (Error 126), while `client/diagnostics/recorder.gd:341-380` ignores 3D play & `build/SURVIVAL_HOST.bat:264` deletes `.log`. |
| 15 | Testing | unverified* | 4/6/5 | **6** | **Up (+)** | Added 6 golden checks + exit/sample guards (`tests/golden/run_golden.py:1-70`, `RV-1/7/10`) & 10k ENet fuzzers (`tests/v69lan/fuzz_host.gd:27-77`), capped at 6 by 6p `tests/v69lan/six_hold.gd:66` & RED `build/BUILD_RESULT.json:4157-4178`. |
| 16 | Dead code | unverified* | 3/4/3 | **2** | **Low** | Folded ~400 switches (`1,249->811` in `tools/buildloop/switch_count.json:2`, `F23`), leaving dead branches, dead `'SurvBaseGuns'` (`fps/v68/survnet/survnet.gd:189-191`), 225k LOC 2D code, & 194 orphaned `v572..v65` files. |
| 17 | Build & upkeep | unverified* | 3/3/3 | **3** | **Low** | Added git + `native/` (`F20`, `RV-2`), **offset** by out-of-git `.pck` patching (`tools/buildloop/manifests/G16.json:3`), unapplied `reach_sight` diff (`native/README.md:33`), `bin/reach_ai.gdextension:13`, & RED `build/BUILD_RESULT.json:4157-4178`. |
| 18 | Net/cheat safety | unverified* | 6/3/2 | **6** | **Up (++)** | `fps/v67/net/safe_buf.gd:1-75` closed unchecked wire reads (`F11`, 10k fuzz green) + protocol bump; capped at 6 by `*` bind (`fps/v67/net/session.gd:106`), noclip (`fps/v67/vehnet/vehnet.gd:665-724`), & `raw<=200` `airhit` (`fps/v68/survnet/survnet.gd:1208-1244`). |
| 19 | Files & secrets | unverified* | 6/4/4 | **7** | **Solid** | Added `native/` (`RV-2`) & redaction, capped at 7 by `'gm_password': 'reach-dev'` (`data/v58/roles.json:5`) & unhashed `fps/v67/navbake/navbake.gd:120` `get_var()`. |
| | **Total** | **83/190** | **87/85/76** | **85/190** | **+2 (+1.0/100)** | *Per-area `V68_2` rows unverified on PC (`QUESTIONS/01_missing_v68_2_review_md.md`); `83 -> 85` (`+2`) headline exact. |

