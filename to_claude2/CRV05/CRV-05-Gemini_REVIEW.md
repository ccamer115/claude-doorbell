# CRV-05-Gemini Blind Code Review — Project Reach (`main 11273cdc`)

**Reviewer Model:** Gemini 4 Carbon (High) *(evidence collection, git reads, checks, and packaging by Gemini Neon subagents)*
**Review:** `CRV-05-Gemini` | **Build:** `main 11273cdc` (`11273cdc12b7dc6543ad0cfbc5728648781766ec`, 2026-12-14) | **Sealed UTC:** `2026-12-15T02:21:48Z` | **Total:** **77 / 190** (`40.5 / 100`)

**Bar & Scope:** AAA studio shipping a 7-player (host + 6 LAN, host = PC) combined-arms Desert Firebase survival demo with 200 live soldiers on 26 Dec 2026. Active Desert demo runtime scored across Areas 1–19; 2D space game and retired prototypes counted only under Areas 16–17. Buildloop judged from external `C:\Users\costa\Project Reach - Installation 00\tools\buildloop\` (`external:tools/buildloop/...`) because `11273cdc` contains only `tools/buildloop/bats_lan/SURVIVAL_JOIN.bat` inside `tools/buildloop/`. Every scored row and risk states `source trace` or `run` with exact `path:line` refs.

---

## Master 19-Area Scorecard (`77 / 190` · `40.5 / 100`)

|#|Area|Score|Basis|Key Evidence & Summary|
|---:|---|---:|---|---|
|1|Architecture|**3**|`source trace`|Sim state, colliders, and meshes live in scene-tree scripts (`fps/merge02/soldier.gd:7,160-196`, `fps/actors/dropship/controller.gd:1,20-60`); Desert boots `SpiritOfFireFPS` (`fps/systems/demo.gd:107,184`), suppresses the 6,000-node hangar (`fps/v70/nospirit/nospirit.gd:26-46`), attaches ~16 `set_meta()` overlays, and branches AI across ~15 version/proxy hooks (`fps/merge02/brain_base.gd:225-275`).|
|2|Code craft|**3**|`source trace` + `run`|1,600–1,800-line monoliths (`fps/v68/survnet/survnet.gd:1-1818`, `fps/v67/vehnet/vehnet.gd:1-1690`, `fps/v58/vehicle_v58.gd:1-1689`) plus 174 micro-patch folders in `fps/v70/`; 16.5% of `fps/` params untyped (`2,158/13,105`), leaving `bool == float < float` (`fps/actors/dropship/controller.gd:755`), duplicated fire methods (`fps/weapons/rifle.gd:236-278,477-557`), and 8 velocity overwrites where `old_post` undoes `BFJetStallV66` (`fps/vehicles/flight_plane.gd:172-194`).|
|3|Calls|**4**|`source trace`|`ReachBrainPool.publish_store` (20 Hz), `ReachPairs.close_pairs` (10 Hz), and `CrowdV66` batch work, but `fps/merge02/director.gd:956-982` ticks soldiers individually (~470–670 GDScript→C++ crossings/tick at 200 near), `native/reach_soldier/src/soldier_store.cpp:230-247` makes ~800–1,000 `Variant` calls/tick back into Godot, `fps/merge02/soldier.gd:520` → `fps/v66/crowd/crowd.gd:36` polls `get_node_or_null("CrowdV66")` per soldier/frame, and `fps/v66/elephantaa/seat.gd:252` polls `get_nodes_in_group("aa_target")` per tick.|
|4|Tuning in data|**4**|`source trace` + `run`|Later JSONs override earlier stats: aircraft top speeds conflict across `fps/data/tuning.json:35-68`, `data/v66/bfflight.json:15-95`, `data/v65/flyfeel/profiles.json:1-98`, `data/v69/boost.json:1-19`; hull HP conflicts between `data/v66/crash.json:1-683` and `data/v68/airbal.json:1-23` (`fps/v68/airbal/airbal.gd:50-70`); constants stay hardcoded (`fps/weapons/rifle.gd:248,498`, `fps/merge02/director.gd:1008`, `fps/soldier_draw/soldier_hits.gd:75-77`).|
|5|Built for the full game|**3**|`source trace`|12 km heightmap (`sim/v66/desert/terrain.gd:17-22`) and 7-player cap (`fps/v67/net/session.gd:95-99`) exist, but Survival caps Covenant at `80` (`data/v67/survival_waves.json:97`) and total soldiers at `140` (`data/v70/survadmit.json:7-8`); `publish_store` (`native/reach_soldier/src/brain_pool.cpp:129-162`) takes 1 host player; Warthogs block >1 human (`fps/v67/vehnet/vehnet.gd:543,558`); `next_player_id` collides with entity `100` (`fps/v67/net/world.gd:78,396-397`); `fps/` shares no sim with 2D space.|
|6|Performance engineering|**4**|`source trace` + `run`|SoA `ReachSoldierStore` (`native/reach_soldier/src/soldier_store.h:31-51`), `CrowdV66`, `RockCellV70`, `Perf68` help, but `native/` has 0 SIMD, `native/reach_soldier/src/brain_core.cpp:133-249` runs O(N²) loops, `data/v66/skinfold.json:5` leaves `units_skin_v66: false` (~19–23 rigid parts/soldier `<=60 m` in `gl_compatibility`), >300 m double-draws `CrowdV66` + 200 `StandardMaterial3D.new()` billboards (`fps/v66/desert/drawbudget.gd:55-83`), `fps/v66/crowd/crowd.gd:251-307` CPU-skins in GDScript, and `fps/v66/desert/terrain_view.gd:144-147` S3TC-compresses 4096px at boot.|
|7|Memory|**3**|`source trace` + `run`|Zero pooling for soldiers (~95+ nodes created/`queue_free()`d per wave death, `fps/merge02/director.gd:287-288,1006-1011`) or FX (`186` `MeshInstance3D.new()`, `92` `StandardMaterial3D.new()` sites: `fps/merge02/director.gd:640-678`, `fps/v58/vehicle_v58.gd:1241-1262`); `squad_think` allocates 5 heap containers/soldier including unused `unordered_map idx` (`native/reach_soldier/src/brain_core.cpp:161-188`); `fps/v67/hudimp/hudimp.gd:94,176-297` allocates HUD `Dictionary` trees per frame; `marker_rows` (`fps/v64/feel/feel_hud.gd:24,356`) leaks unboundedly.|
|8|Threading|**4**|`source trace` + `run`|`brain::Pool` (`native/reach_soldier/src/brain_core.cpp:21-109`) runs 3 `std::thread` workers (`data/v66/brains.json:11`) and `fps/v66/preload/preload.gd:182-186` uses threaded loads, but `fps/` uses `0` other threads (`WorkerThreadPool`/`Thread.new`), serializing physics, A*, `s.tick`, `SoldierHits`, `CrowdV66._skin_cpu`, and 6-client encoding on 1 core, while `native/reach_soldier/src/brain_core.cpp:63-67` copies `done_` under `m_`.|
|9|Correctness and robustness|**3**|`source trace`|C++ UB/OOB and demo-breaking bugs: `native/reach_ai/src/reach_pairs.cpp:62,67` signed negative `<< 32` UB; `native/reach_soldier/src/soldier_store.cpp:170-172` negative `tick` OOB write; Dragonfly bombs ignore Firebase roofs (`fps/v67/survival/surv.gd:806-815`); Warthogs block a 2nd human (`fps/v67/vehnet/vehnet.gd:543,558`); pilot exit drops aircraft with LAN riders (`fps/v67/vehnet/vehnet.gd:655`, `fps/v66/l2feel/settle.gd:137-167`); blasts starve at 64 colliders (`fps/soldier_draw/soldier_hits.gd:248-251`); Alt-Tab `host_hold` lock (`fps/systems/demo.gd:290-305`, `fps/v67/net/boot.gd:153-174`).|
|10|Determinism|**4**|`source trace`|`native/reach_soldier/SConstruct:9` sets `-ffp-contract=off -fno-fast-math` and `fps/merge02/director.gd:920-982` steps soldiers in spawn order at 60 Hz, but Falcon/Hawk/Pelican and Vulture/Ghost guns step/damage in `_process(dt)` (`fps/v66/l2feel/craftguns.gd:172-195`, `fps/v66/vulghost/vulguns.gd:449-482`), `fps/v66/brains/brains.gd:80-84` uses a 16 ms timeout (`brainlockstep_v66: false`, `data/v66/brains.json:4`), and joiner hitboxes move in `_process(delta)` (`fps/merge02/soldier.gd:184,528`).|
|11|Networking|**5**|`source trace`|Binary `StreamPeerBuffer` codec (`fps/v67/net/codec.gd:96-189`) with 16-bucket `<=1,200 B` delta chunks (`fps/v70/snapchunk/snapchunk.gd:166-246`, ~165 KB/s/client = ~990 KB/s host outbound at 200 soldiers + 90 vehicles), client prediction (`fps/v67/net/world.gd:1127-1185`), and 30 s rejoin (`fps/v67/net/world.gd:354-388`), hurt by broken multi-human seats, pilot-drop aircraft, `riders` wreck desyncs (`fps/v67/vehnet/vehnet.gd:387-392,543,558,655,1583`), >60 m hitbox freeze (`fps/merge02/soldier.gd:520-521`), and ~1,080–1,560 host UDP pps.|
|12|Save safety|**6**|`source trace`|Survival is session-only; settings/tokens use `fps/systems/safe_cfg.gd:15-69,94-115` (`cfg_version` + `.tmp` rename) and campaign saves verify SHA-256 with `allow_objects=false` (`sim/save/save_file.gd:138-189,240-246`, `fps/v59/onesave/payload.gd:98-130`), but `.cfg` lacks checksums (`fps/v70/settingsmerge/settingsmerge.gd:36` wipes corrupt configs on next save), `fps/v67/navbake/navbake.gd:106-113` writes `.bin` in place, and `sim/save/save_file.gd:163-164` rolls `save.json` before renaming `.tmp`.|
|13|Built-in measuring|**5**|`source trace`|`fps/v69/loadledger/ledger.gd:1-37` logs 25 boot stages at zero play cost, `fps/systems/demo.gd:67-69` keeps a 1,024-frame ring, `fps/v67/survival/surv.gd:336-343` tracks frame ms + draw calls (via per-frame `pop_front()`), `native/reach_soldier/src/brain_pool.cpp:114-121` reports worker µs, and `client/diagnostics/memtrace.gd:26,52-65` samples CSV memory when env-enabled, but play lacks per-subsystem frame timings (`fps/merge02/director.gd:187` disables `telemetry.gd`).|
|14|Logging and crash trail|**5**|`source trace` + `run`|`client/diagnostics/recorder.gd:119-159,357-422` and `fps/v70/fps3drec/fps3drec.gd:69-219` write 1 Hz `heartbeat.log` and `NOTIFICATION_CRASH` JSON (UTC, `seed`, `wave`, `peer_id`), but `native/` has 0 C++ crash/minidump handlers, `client/diagnostics/recorder.gd:146-149` overwrites `heartbeat.log` via `FileAccess.WRITE` on relaunch, `res://build_sha.txt` is absent (`"nosha"`), and `690` `print(` sites add noise.|
|15|Testing|**5**|`source trace` + `run`|External `external:tools/buildloop/walk/tools/pcwalk_runner.py:1-510` runs a rendered `1600x900` 60 s desert walk with `Input.parse_input_event` and 4 red controls, and `SURVNET_PAIR.ps1:32-55` runs 11 pair arms, but `pcwalk_runner.py` is unversioned outside git, `ci/verify.sh:1-60` (`12,577` lines, `461` greps) and `tests/**/*.sh` (`181` `--headless` vs `1` rendered) lean on stubs, and zero 7-player + 200-soldier endurance test exists (`tests/v70pairsoak/ps_soak.gd:10`).|
|16|Dead code|**1**|`run` + `source trace`|`swreg.py check` on `data/v70/swreg.json:1-30` finds **990 JSON flags** (`947` default `true`, **758 expired at v70** back to v44) and `824` unique `REACH_*` tokens in `.gd` (`117` `*_CONTROL` red arms; `BATDEAD` flags unread env vars in `tools/buildloop/bats_lan/SURVIVAL_JOIN.bat:1-236`); `1,187/3,607` lines (33%) of `native/` C++ (`native/reach_soldier/src/pose.cpp:1-1013`, `native/reach_soldier/src/capsules.cpp:1-174`) have 0 callers; ~220K+ lines of 2D/retired code (`client/merge02/net/m02_replica.gd:1-220`) sit in tree; **141** `.bak`/`.pyc`/`.patch`/`.orig` files committed.|
|17|Build and upkeep|**2**|`run` + `source trace`|Buildloop is missing from git except `tools/buildloop/bats_lan/SURVIVAL_JOIN.bat:1-236`; external `external:tools/buildloop/reach_build.py:222-258` and `external:tools/buildloop/patchpck.py:66-128` binary-append overlays from `C:\Users\costa\reach-sync\...` onto old `.pck`s instead of clean exports (`export_presets.cfg:12` targets `V58`); `native/NATIVE_STAMP.json:15-16` DLL hashes contradict `bin/DLL_SHA256.txt:2-3` and omit `reach_ai`; `PLAY_DESERT.bat:1-78` is stale V64; `README.md:21-32` (V17) and `STATE.md:1-18` (V65) are stale.|
|18|Net/cheat safety|**6**|`source trace` + `run`|Zero `@rpc`, `bytes_to_var_with_objects`, or net `ResourceLoader` RCE; `lanbind_v70` binds RFC1918 LAN IP (`fps/v67/net/session.gd:110-113,458-465`); `SafeBuf` + `NetRed2`/`NetAuth2` bound packets/rates. Deductions: `T_VBOOM`/`T_VHIT` (`fps/v67/vehnet/vehnet.gd:1501-1576`) and `OP_AIRHIT` (`fps/v68/survnet/survnet.gd:1254-1313`) allow 600 m blast hits through walls without weapon checks; `fps/v67/net/session.gd:113,289` gives 9 slots a `120,000 ms` pre-`T_HELLO` DoS window; `fps/v67/net/beacon.gd:71,109-140` auto-joins unvalidated UDP; `fps/v67/net/world.gd:1540-1547,1596` lets future `c.ms` skip rewind.|
|19|Files and secrets|**7**|`run` + `source trace`|All 4 `.env` files (`tools/v59/alloff/alloff.env:1-10`..`tools/v62/alloff/alloff.env:1-10`) hold only `REACH_*=off` flags, 0 keys/passwords (`data/v58/roles.json:5`), and loaders set `allow_objects=false` (`sim/save/save_file.gd:245`, `fps/v67/navbake/navbake.gd:122`) with 0 `Expression`/`GDScript.new`/`OS.execute` in `fps/`. Deductions: `../../cpp_toolchain_2026-11-25/godot-cpp` (`native/reach_soldier/SConstruct:5-6`) lacks build hash check, `reach_ai` is unstamped, and literal `C:\Users\costa\...` / OneDrive paths appear in `tools/buildloop/bats_lan/SURVIVAL_JOIN.bat:225-227`, `TEST_BUILD_README.md:1`, `data/deaths/stn01/cov_mega_yard.json:11`, `data/env03/catalogue.json:10`.|

---

## 7 System Scores (0–10)

|#|System|Score|Basis|Key Evidence & Summary|
|---:|---|---:|---|---|
|1|Soldier sim|**4**|`source trace`|SoA `ReachSoldierStore` (`native/reach_soldier/src/soldier_store.h:31-51`), `ReachNavGrid` A*, and 3-worker `brain::Pool` work, but `publish_store` drops 6 LAN joiners (`fps/v66/brains/brains.gd:247-255`), `native/reach_soldier/src/brain_core.cpp:133-188` runs O(N²) loops and allocates 5 containers/soldier, Covenant AI ignores joiners in vehicles (`fps/merge02/brain_base.gd:251-255`), and `data/v70/survadmit.json:7-8` caps live soldiers at `140` (`80` Covenant).|
|2|Soldier drawing and hits|**3**|`source trace`|`CrowdV66` MultiMeshes >60 m, but `data/v66/skinfold.json:5` leaves `units_skin_v66: false` (~19–23 rigid parts/soldier `<=60 m`), >300 m double-draws `CrowdV66` + 200 `StandardMaterial3D.new()` billboards (`fps/v66/desert/drawbudget.gd:55-83`), `pose.cpp`/`capsules.cpp` are unused, LAN proxies disable `hitrig_v63` and freeze >60 m poses (`fps/merge02/soldier.gd:184,520-521`), and `fps/soldier_draw/soldier_hits.gd:248-251` drops blasts at 64 world colliders.|
|3|Flight and vehicles|**3**|`source trace`|Warthogs/ground vehicles block a 2nd human (`fps/v67/vehnet/vehnet.gd:543,558-559`), pilot exit/disconnect drops aircraft in freefall with LAN `riders` (`fps/v67/vehnet/vehnet.gd:655`, `fps/v66/l2feel/settle.gd:137-167`), wrecks spare/desync `riders` (`fps/v66/crash/mgr.gd:580`, `fps/v67/vehnet/vehnet.gd:387-392`), craft guns step in `_process(dt)` (`fps/v66/l2feel/craftguns.gd:172-195`), `fps/vehicles/flight_plane.gd:172-194` stacks 8 velocity overrides across 4 conflicting JSONs, and Wraith shells credit UNSC (`fps/v58/vehicle_v58.gd:1217`).|
|4|Combat and waves|**4**|`source trace`|Wave/pad/Command loop staggers spawns (`fps/v66/spawnhitch/spawnhitch.gd:66-82`), but Dragonfly bombs ignore Firebase roofs/walls (`fps/v67/survival/surv.gd:806-815`), Marine spread hits LAN joiners (`fps/merge02/director.gd:519-526,610-612`), live enemies cap at `80` (`+20` stale bypass at `fps/v67/survival/surv.gd:420-430`), and tracers/bolts/blasts allocate unpooled nodes/materials (`fps/merge02/director.gd:640-678`, `fps/v58/arms_v58.gd:650-671`).|
|5|Networking|**5**|`source trace`|Binary `StreamPeerBuffer` delta codec + `<=1,200 B` `snapchunk_v70` (`fps/v70/snapchunk/snapchunk.gd:166-246`, ~990 KB/s host outbound across 6 clients at 200 soldiers + 90 vehicles) and `lanbind_v70` (`fps/v67/net/session.gd:110-113`), offset by broken `VehNet` co-op seats/pilot-drop/wrecks (`fps/v67/vehnet/vehnet.gd:543,558,655,1501-1576`), 9-slot 120 s pre-`T_HELLO` DoS (`fps/v67/net/session.gd:113,289`), unvalidated UDP beacon (`fps/v67/net/beacon.gd:109-140`), and `host_hold` lock (`fps/v67/net/boot.gd:153-174`).|
|6|Boot|**4**|`source trace`|`NoSpiritV70` skips the 6,000-node ship (`fps/v70/nospirit/nospirit.gd:26-46`) and `Preload` + `LoadLedger` pace/time warm-up (`fps/v66/preload/preload.gd:182-186`, `fps/v69/loadledger/ledger.gd:1-37`), but `PLAY_DESERT.bat:1-78` is stale V64, menu launch forks Godot with 136 env vars (`client/front_door/tests_menu.gd:247-287`) vs 211 in `tools/buildloop/bats_lan/SURVIVAL_JOIN.bat:1-236`, and `fps/v66/desert/terrain_view.gd:40-73,144-147` builds 1,088 meshes and S3TC-compresses 4096px on main thread.|
|7|World and UI|**4**|`source trace`|12 km heightmap (`sim/v66/desert/terrain.gd:17-22`), LRU `TileCapV70` colliders (`fps/v66/desert/terrain_collide.gd:11-21`), and `Perf68` culling work, but `fps/v66/desert/terrain_skin.gdshader:1-289` dropped stamp uniforms from `fps/v66/desert/terrain.gdshader:29-32,88-96`, `fps/v64/feel/feel_hud.gd:24,189,335,356` + `fps/v67/hudimp/hudimp.gd:94,176-297` rebuild Dictionaries every frame and leak `marker_rows`, `fps/ui/hud.gd:238-329` leaks 2D galaxy refs, and focus-out soft-locks the host (`fps/systems/demo.gd:290-305`).|

---

## 6 Section Scorecards (19 Areas Each)

### Section 1: Soldier brain and C++ (`68 / 170` · `40.0 / 100`)

|#|Area|Score|Basis|Evidence (`path:line`)|
|---:|---|---:|---|---|
|1|Architecture|4|`source trace`|`native/reach_soldier/src/soldier_store.h:31-51`, `fps/merge02/brain_base.gd:225-275`|
|2|Code craft|4|`source trace`|`fps/merge02/director.gd:1-1064`, `fps/v58/squad_v58.gd:1-1667`, `fps/v59/squadmind/mind.gd:1-1412`|
|3|Calls|3|`source trace`|`fps/merge02/director.gd:956-982`, `native/reach_soldier/src/soldier_store.cpp:230-247`|
|4|Tuning in data|5|`source trace`|`data/v66/brains.json:1-24`, `fps/merge02/director.gd:1008`, `fps/v66/floorwalk/floorwalk.gd:798`|
|5|Built for the full game|3|`source trace`|`native/reach_soldier/src/brain_pool.cpp:129-162`, `fps/v66/brains/brains.gd:247-255`, `native/reach_soldier/src/brain_core.cpp:133-249`|
|6|Performance engineering|5|`source trace`|`native/reach_soldier/src/nav_grid.cpp:72-87`, `native/reach_soldier/src/brain_core.cpp:133-249`, `fps/v66/desert/desfar.gd:51-56`|
|7|Memory|4|`source trace`|`native/reach_soldier/src/brain_core.cpp:161-188`, `native/reach_ai/src/reach_pairs.cpp:56-58`|
|8|Threading|5|`source trace`|`data/v66/brains.json:11`, `native/reach_soldier/src/brain_core.cpp:21-109`|
|9|Correctness and robustness|3|`source trace`|`native/reach_ai/src/reach_pairs.cpp:62,67`, `native/reach_soldier/src/soldier_store.cpp:170-172`, `native/reach_soldier/src/soldier_kernels.cpp:139-146,342`|
|10|Determinism|5|`source trace`|`native/reach_soldier/SConstruct:9`, `fps/v66/brains/brains.gd:80-84`, `native/reach_soldier/src/brain_core.cpp:210`|
|11|Networking|3|`source trace`|`fps/v66/brains/brains.gd:247-255`, `fps/merge02/brain_base.gd:251-255`, `fps/merge02/director.gd:519-526`|
|12|Save safety|n/a|`source trace`|No AI persistence (`fps/v67/survival/surv.gd:1-40`)|
|13|Built-in measuring|5|`source trace`|`native/reach_soldier/src/brain_pool.cpp:114-121`, `fps/merge02/director.gd:187`|
|14|Logging and crash trail|3|`run`|`native/reach_soldier/src/register_types.cpp:17-22`, `client/diagnostics/recorder.gd:357`|
|15|Testing|5|`source trace`|`tests/v70aibench/q13_micro.gd:1-40`, `SURVNET_PAIR.ps1:32-55`|
|16|Dead code|2|`run`|`native/reach_soldier/src/pose.cpp:1-1013`, `native/reach_soldier/src/capsules.cpp:1-174`, `native/reach_sight/held_include_fix.diff:1-20`|
|17|Build and upkeep|3|`run`|`native/reach_soldier/SConstruct:5-6`, `native/NATIVE_STAMP.json:3-21`, `bin/DLL_SHA256.txt:1-6`|
|18|Net/cheat safety|n/a|`source trace`|Host-only AI parses no packets (`fps/v66/brains/brains.gd:247-255`)|
|19|Files and secrets|6|`source trace`|`native/README.md:5`, `native/reach_soldier/build.sh:1-9`|

### Section 2: Soldier bodies, animation and hits (`64 / 180` · `35.6 / 100`)

|#|Area|Score|Basis|Evidence (`path:line`)|
|---:|---|---:|---|---|
|1|Architecture|3|`source trace`|`fps/merge02/soldier.gd:7,160-196`, `fps/v66/skinsoldier/skinsoldier.gd:5-10`|
|2|Code craft|4|`source trace`|`fps/merge021/motion.gd:351`, `fps/v63/determ/hitrig.gd:149`, `fps/merge02/soldier.gd:507-528`|
|3|Calls|3|`source trace`|`fps/merge02/soldier.gd:520`, `fps/v66/crowd/crowd.gd:36`, `fps/v66/skinsoldier/pose_from_parts.gd:34-56`|
|4|Tuning in data|4|`source trace`|`fps/soldier_draw/soldier_hits.gd:75-77`, `fps/v66/desert/drawbudget.gd:60-76`, `data/v66/skinfold.json:5`|
|5|Built for the full game|3|`source trace`|`data/v66/skinfold.json:5`, `fps/v66/crowd/crowd.gd:60,66-98`, `fps/v66/desert/drawbudget.gd:55-83`|
|6|Performance engineering|3|`source trace`|`fps/v66/crowd/crowd.gd:43,251-307`, `fps/v66/desert/drawbudget.gd:68-76`|
|7|Memory|3|`source trace`|`fps/merge02/director.gd:287-288,1006-1011`, `fps/v63/determ/hitrig.gd:125-126`, `fps/v66/crowd/crowd.gd:88-90`|
|8|Threading|1|`source trace`|`fps/v66/crowd/crowd.gd:251-307`, `fps/soldier_draw/soldier_hits.gd:151-265`|
|9|Correctness and robustness|3|`source trace`|`fps/soldier_draw/soldier_hits.gd:248-251`, `fps/merge02/soldier.gd:184,520-521`, `native/reach_soldier/src/pose.cpp:105-129,490`|
|10|Determinism|4|`source trace`|`fps/v63/determ/hitrig.gd:115-165`, `fps/merge021/motion.gd:315-600`, `fps/v66/crowd/crowd.gd:102-154`|
|11|Networking|3|`source trace`|`fps/merge021/motion.gd:26-81`, `fps/merge02/soldier.gd:184,520-521`, `fps/v67/net/world.gd:1562-1620`|
|12|Save safety|n/a|`source trace`|No body/hitbox persistence (`fps/merge02/soldier.gd:1-30`)|
|13|Built-in measuring|3|`source trace`|`fps/v66/crowd/crowd.gd:72`, `fps/v66/desert/drawbudget.gd:55-83`|
|14|Logging and crash trail|4|`source trace`|`fps/v70/fps3drec/fps3drec.gd:117-160`, `native/reach_soldier/src/pose.cpp:426-435`|
|15|Testing|4|`source trace`|`fps/v70/poseguard/poseguard.gd:1-25`, `fps/soldier_draw/soldier_hits.gd:248-251`|
|16|Dead code|2|`run`|`native/reach_soldier/src/capsules.cpp:1-174`, `native/reach_soldier/src/pose.cpp:1-1013`, `fps/v66/crowd/crowd.gd:43,95-97`|
|17|Build and upkeep|4|`source trace`|`data/deaths/stn01/cov_mega_yard.json:11`, `data/v66/skinsoldier.json:1-17`|
|18|Net/cheat safety|6|`source trace`|`fps/v67/net/world.gd:1511,1540-1547,1562-1620`, `fps/v70/headclaim/headclaim.gd:44-55`|
|19|Files and secrets|7|`source trace`|`data/deaths/stn01/cov_mega_yard.json:11`, `export_presets.cfg:10`|

### Section 3: Networking, sessions and saves (`89 / 190` · `46.8 / 100`)

|#|Area|Score|Basis|Evidence (`path:line`)|
|---:|---|---:|---|---|
|1|Architecture|5|`source trace`|`fps/v67/net/session.gd:1-120`, `fps/v67/vehnet/vehnet.gd:1-90`, `fps/v68/survnet/survnet.gd:1-130`|
|2|Code craft|4|`run`|`fps/v68/survnet/survnet.gd:1-1818`, `fps/v67/vehnet/vehnet.gd:1-1690`, `fps/v67/net/world.gd:860-1022`|
|3|Calls|5|`source trace`|`fps/v67/net/codec.gd:96-189`, `fps/v67/net/world.gd:1551-1558`|
|4|Tuning in data|5|`source trace`|`data/v67/net.json:1-25`, `fps/v67/net/world.gd:1587-1618`, `fps/v67/net/session.gd:289`|
|5|Built for the full game|4|`source trace`|`fps/v67/net/session.gd:95-99`, `fps/v67/net/world.gd:78,396-397`, `fps/v67/vehnet/vehnet.gd:543,558`|
|6|Performance engineering|6|`source trace`|`fps/v67/net/codec.gd:96-189`, `fps/v70/snapchunk/snapchunk.gd:166-246`, `fps/v70/vsnapchunk/vsnapchunk.gd:43-74`|
|7|Memory|5|`source trace`|`fps/v70/netcap/netcap.gd:96-114`, `fps/v67/net/world.gd:746-748`, `fps/v70/netred2/netred2.gd:98-130`|
|8|Threading|2|`source trace`|`fps/v67/net/session.gd:253`, `fps/v67/navbake/navbake.gd:106-113`|
|9|Correctness and robustness|4|`source trace`|`fps/v67/net/safe_buf.gd:1-80`, `fps/v67/vehnet/vehnet.gd:543,558,655,986,1583`|
|10|Determinism|5|`source trace`|`fps/v70/opseq/opseq.gd:46-83`, `fps/v67/net/world.gd:1059-1070`, `fps/v67/net/session.gd:251`|
|11|Networking|5|`source trace`|`fps/v70/snapchunk/snapchunk.gd:166-246`, `fps/v67/net/world.gd:354-388,1127-1185`, `fps/v67/vehnet/vehnet.gd:543,655`|
|12|Save safety|6|`source trace`|`fps/systems/safe_cfg.gd:15-69,94-115`, `fps/v70/settingsmerge/settingsmerge.gd:36`, `sim/save/save_file.gd:163-164,240-246`|
|13|Built-in measuring|5|`source trace`|`fps/v67/vehnet/vehnet.gd:986-996`, `fps/v70/fps3drec/fps3drec.gd:117-160`|
|14|Logging and crash trail|5|`source trace`|`fps/v70/fps3drec/fps3drec.gd:203-219`, `client/diagnostics/recorder.gd:146-149`|
|15|Testing|5|`source trace`|`SURVNET_PAIR.ps1:32-55`, `tests/v70pairsoak/ps_soak.gd:10`|
|16|Dead code|2|`run`|`client/merge02/net/m02_replica.gd:1-220`, `fps/merge021/soldiers_net.gd:1-40`, `fps/v70/saveblobsha/saveblobsha.gd:1-60`|
|17|Build and upkeep|3|`source trace`|`tools/buildloop/bats_lan/SURVIVAL_JOIN.bat:1-236`, `CHECK_SURVNET_PAIR.ps1:1-6`|
|18|Net/cheat safety|6|`source trace`|`fps/v67/net/session.gd:110-113,289,458-465`, `fps/v67/vehnet/vehnet.gd:1501-1576`, `fps/v67/net/beacon.gd:71,109-140`|
|19|Files and secrets|7|`source trace`|`sim/save/save_file.gd:245`, `fps/v59/onesave/payload.gd:105`, `tools/buildloop/bats_lan/SURVIVAL_JOIN.bat:225-227`|

### Section 4: Combat and waves (`71 / 180` · `39.4 / 100`)

|#|Area|Score|Basis|Evidence (`path:line`)|
|---:|---|---:|---|---|
|1|Architecture|4|`source trace`|`fps/combat/damage.gd:1-255`, `fps/v67/survival/surv.gd:14,36-66`, `fps/merge02/weapon.gd:20-25`|
|2|Code craft|3|`source trace`|`fps/weapons/rifle.gd:236-278,477-557`, `fps/v58/foefire_v58.gd:148-164`, `fps/v67/survival/surv.gd:854`|
|3|Calls|4|`source trace`|`fps/merge02/director.gd:741-747`, `fps/v58/arms_v58.gd:419-432`, `fps/v68/fortturret/fortturret.gd:236-268`|
|4|Tuning in data|4|`source trace`|`data/v67/survival_waves.json:97`, `data/v70/survadmit.json:7-8`, `fps/weapons/rifle.gd:248,498`|
|5|Built for the full game|3|`source trace`|`data/v67/survival_waves.json:97,500`, `data/v70/survadmit.json:7-8`, `fps/merge02/director.gd:519-526`|
|6|Performance engineering|4|`source trace`|`fps/v66/spawnhitch/spawnhitch.gd:66-82`, `fps/v67/survival/surv.gd:326,815-824`, `fps/merge02/director.gd:741-747`|
|7|Memory|3|`source trace`|`fps/merge02/director.gd:640-678`, `fps/v58/arms_v58.gd:650-671`, `fps/v60/shots/hitfx.gd:51-92`|
|8|Threading|2|`source trace`|`fps/v67/survival/surv.gd:801-825`, `fps/v68/fortturret/fortturret.gd:236-268`|
|9|Correctness and robustness|2|`source trace`|`fps/v67/survival/surv.gd:806-815`, `fps/merge02/director.gd:519-526,610-612`, `fps/soldier_draw/soldier_hits.gd:248-251`|
|10|Determinism|4|`source trace`|`fps/v67/survival/beetle_drive.gd:231`, `fps/v67/survival/surv.gd:336-343`|
|11|Networking|5|`source trace`|`fps/v68/survnet/survnet.gd:477-488,605-612,860-874`, `fps/v67/net/world.gd:1329-1384`|
|12|Save safety|n/a|`source trace`|Survival state does not persist (`fps/v67/survival/surv.gd:1-30`)|
|13|Built-in measuring|4|`source trace`|`fps/v67/survival/surv.gd:336-343`, `fps/merge021/shot_log.gd:26`, `fps/v68/fortturret/fortturret.gd:236-268`|
|14|Logging and crash trail|5|`source trace`|`fps/v70/fps3drec/fps3drec.gd:69-160`, `client/diagnostics/recorder.gd:146-149`|
|15|Testing|4|`source trace`|`tests/v68_survnet/surv_pair.gd:1-60`, `fps/v67/survival/surv.gd:806-815`|
|16|Dead code|3|`source trace`|`fps/merge02/weapon.gd:20-25`, `fps/v58/foefire_v58.gd:155`, `fps/weapons/rifle.gd:236-278`|
|17|Build and upkeep|4|`source trace`|`TUNING.md:4308-4322`, `data/v70/survadmit.json:1-9`|
|18|Net/cheat safety|5|`source trace`|`fps/v69/lanveh/lanveh.gd:274-282`, `fps/v68/survnet/survnet.gd:1254-1313`, `fps/v70/joinhit/joinhit.gd:118-288`|
|19|Files and secrets|8|`run`|`tools/click_ban/banned_sounds.json:4-5`, `fps/weapons/rifle.gd:222`|

### Section 5: Vehicles and flight (`63 / 190` · `33.2 / 100`)

|#|Area|Score|Basis|Evidence (`path:line`)|
|---:|---|---:|---|---|
|1|Architecture|2|`source trace`|`fps/vehicles/flight_plane.gd:172-194`, `fps/actors/dropship/controller.gd:1-60`, `fps/v58/vehicle_v58.gd:1-90`|
|2|Code craft|3|`source trace`|`fps/actors/dropship/controller.gd:755`, `fps/v65/walker/rig.gd:1222-1494`, `fps/v66/crash/mgr.gd:1-1589`|
|3|Calls|4|`source trace`|`fps/v66/elephantaa/seat.gd:252`, `fps/v68/perf68/perf68_node.gd:91-103`|
|4|Tuning in data|2|`run`|`fps/data/tuning.json:35-68`, `data/v66/bfflight.json:15-95`, `fps/v68/airbal/airbal.gd:50-70`|
|5|Built for the full game|2|`source trace`|`fps/v66/vehsweep/edge.gd:56`, `fps/v67/vehnet/vehnet.gd:543,558-559`, `fps/merge02/brain_base.gd:251-255`|
|6|Performance engineering|4|`source trace`|`fps/actors/dropship/controller.gd:759-765`, `fps/v58/vehicle_v58.gd:948-964,1241-1262`|
|7|Memory|3|`source trace`|`fps/v58/vehicle_v58.gd:948-964,1091-1107,1195-1262`, `fps/v58/hog_v58.gd:507-561`|
|8|Threading|2|`source trace`|`fps/v66/crash/mgr.gd:575-620`, `fps/v67/vehnet/vehnet.gd:469-503`|
|9|Correctness and robustness|2|`source trace`|`fps/v67/vehnet/vehnet.gd:543,558,655,1583`, `fps/v66/l2feel/settle.gd:137-167`, `fps/v58/vehicle_v58.gd:1217`|
|10|Determinism|2|`source trace`|`fps/v66/l2feel/craftguns.gd:172-195`, `fps/v66/vulghost/vulguns.gd:449-482`, `fps/v65/flyfeel/flyfeel.gd:18-43`|
|11|Networking|3|`source trace`|`fps/v70/vsnapchunk/vsnapchunk.gd:43-74`, `fps/v67/vehnet/vehnet.gd:387-392,543,558,655`|
|12|Save safety|6|`source trace`|`fps/systems/vehicle_tuning.gd:102`, `fps/systems/safe_cfg.gd:94-115`|
|13|Built-in measuring|4|`source trace`|`fps/v67/vehnet/vehnet.gd:986-996`, `fps/v68/perf68/perf68_node.gd:24`|
|14|Logging and crash trail|4|`source trace`|`fps/v70/fps3drec/fps3drec.gd:117-160`, `fps/v66/crash/mgr.gd:306-326`|
|15|Testing|3|`source trace`|`fps/v67/vehnet/vehnet.gd:543,558,655`, `fps/v58/hog_v58.gd:22-26`|
|16|Dead code|2|`run`|`fps/vehicles/flight_plane.gd:178-186`, `fps/v66/lance/model.gd:1-30`, `fps/actors/dropship/controller.gd.orig:1-10`|
|17|Build and upkeep|3|`source trace`|`TUNING.md:4308-4322`, `data/v68/airbal.json:1-23`, `data/v69/boost.json:1-19`|
|18|Net/cheat safety|4|`source trace`|`fps/v67/vehnet/vehnet.gd:907-975,986,1501-1576`|
|19|Files and secrets|8|`source trace`|`data/v58/vehicles.json:1-40`, `fps/systems/vehicle_tuning.gd:102`|

### Section 6: World, loading and interface (`77 / 180` · `42.8 / 100`)

|#|Area|Score|Basis|Evidence (`path:line`)|
|---:|---|---:|---|---|
|1|Architecture|3|`source trace`|`fps/systems/demo.gd:107,184`, `fps/v70/nospirit/nospirit.gd:26-46`, `fps/v67/hudimp/hudimp.gd:129-160`|
|2|Code craft|4|`source trace`|`fps/v66/desert/cities.gd:725-1036`, `fps/v66/desert/terrain.gdshader:29-32,88-96`, `fps/v66/desert/terrain_skin.gdshader:1-50`|
|3|Calls|4|`source trace`|`fps/v64/feel/feel_director.gd:111`, `fps/v64/feel/feel_hud.gd:189,335`, `fps/v66/desert/desert_game_node.gd:761`|
|4|Tuning in data|5|`source trace`|`data/v66/desert/desert.json:1-30`, `fps/v66/desert/terrain_view.gd:13-17`, `fps/v66/desert/terrain_collide.gd:11-21`|
|5|Built for the full game|5|`source trace`|`sim/v66/desert/terrain.gd:17-22`, `sim/v66/desert/loader.gd:32-37`, `fps/v70/tilecap/tilecap.gd:62-76`|
|6|Performance engineering|5|`source trace`|`fps/v68/perf68/perf68_node.gd:57-88,112-151`, `fps/v66/preload/preload.gd:182-186`, `fps/v66/desert/terrain_view.gd:40-73,144-147`|
|7|Memory|3|`source trace`|`fps/v64/feel/feel_hud.gd:24,356`, `fps/v67/hudimp/hudimp.gd:94,176-297`, `fps/ui/hud.gd:238-329`|
|8|Threading|4|`source trace`|`fps/v66/preload/preload.gd:182-186`, `client/diagnostics/memtrace.gd:64`, `fps/v66/desert/terrain_view.gd:144-147`|
|9|Correctness and robustness|4|`source trace`|`fps/systems/demo.gd:290-305,479-480`, `fps/v67/net/boot.gd:153-174`, `fps/v66/nograb.gd:9-17`|
|10|Determinism|6|`source trace`|`sim/v66/desert/terrain.gd:17-22`, `data/v66/desert/desert.json:25`, `fps/v66/desert/desert_game_node.gd:122-126`|
|11|Networking|4|`source trace`|`fps/v67/net/lobby.gd:1-90`, `client/front_door/tests_menu.gd:247-287`, `fps/v67/net/boot.gd:153-174`|
|12|Save safety|5|`source trace`|`fps/systems/demo.gd:723-734`, `fps/v70/settingsmerge/settingsmerge.gd:36`, `fps/v67/navbake/navbake.gd:106-113`|
|13|Built-in measuring|5|`source trace`|`fps/v69/loadledger/ledger.gd:1-37`, `fps/systems/demo.gd:67-69`, `client/diagnostics/memtrace.gd:52-65`|
|14|Logging and crash trail|5|`source trace`|`client/diagnostics/recorder.gd:146-149,357-422`, `fps/v70/fps3drec/fps3drec.gd:205-208`|
|15|Testing|5|`run`|`ci/verify.sh:1-60`, `tests/v70pairsoak/ps_soak.gd:10`, `external:tools/buildloop/walk/tools/pcwalk_runner.py:1-90`|
|16|Dead code|1|`run`|`data/v70/swreg.json:1-30`, `fps/v58/level_menu_v58.gd:1-50`, `client/battle_view.gd:1-50`|
|17|Build and upkeep|2|`run`|`PLAY_DESERT.bat:1-78`, `export_presets.cfg:12`, `README.md:21-32`, `external:tools/buildloop/patchpck.py:66-120`|
|18|Net/cheat safety|n/a|`source trace`|World/UI terminates no net endpoints; session safety in Section 3 (`fps/v67/net/lobby.gd:1-90`)|
|19|Files and secrets|7|`run`|`tools/v62/alloff/alloff.env:1-10`, `TEST_BUILD_README.md:1`, `data/env03/catalogue.json:10`|

---

## Top 10 Risks to the 26 Dec Demo (Worst First)

1. **Warthogs and standard ground vehicles hard-block multi-player co-op boarding (1 human max per vehicle)** (`source trace`: `fps/v67/vehnet/vehnet.gd:543-559,1047-1053`, `fps/v58/hog_v58.gd:22-26`, `fps/v70/seatrole/seatrole.gd:80-81`)
   - **What goes wrong:** `hog.role` vs `v.role` defaults to `"driver"`, only `role.begins_with("troop_")` routes into `riders`, and `seats.has(i) or (v.get("occupied") == true and not _local_rider(v))` rejects any 2nd human with `"seat taken"`.
   - **Concrete failing case:** Player 1 drives a Warthog and calls Player 2 to man the chaingun/gauss turret; Player 2 is rejected and ejected onto the sand.

2. **Mid-flight pilot exit or disconnect cuts aircraft power into freefall with LAN passengers trapped inside (and crashes spare/desync riders)** (`source trace`: `fps/v67/vehnet/vehnet.gd:370-392,646-660,1583-1591`, `fps/v66/l2feel/settle.gd:46-56,137-167`, `fps/v66/crash/mgr.gd:306-326,580`)
   - **What goes wrong:** `_release` sets `v.occupied = _local_rider(v)` (`false`) while `vehnet.riders` stay seated; `Settle.tick` calls `_power_down` + `9.8 m/s²` `_fall`; `_craft_out` ejects `riders` alive with `0` wreck damage.
   - **Concrete failing case:** Falcon pilot at 120 m exits or drops connection for 1 s with two LAN door-gunners aboard; craft drops out of the sky with gunners trapped in `my_seat`, explodes, and pops gunners out unharmed.

3. **Dragonfly bombs pass straight through Firebase buildings, roofs, and bridges—detonating only on the bare terrain heightmap** (`source trace`: `fps/v67/survival/surv.gd:183-184,806-815`, `fps/v68/survnet/survnet.gd:633-638`)
   - **What goes wrong:** `_tick_bombs` checks only `p.y <= ground(p)` (`Terrain.height_at`) with zero physics raycast against world/Anvil structures.
   - **Concrete failing case:** 4 players shelter under a Firebase Command/Anvil roof during an endless bomber wave; a `220`-damage, `14 m` bomb drops straight through the solid roof and detonates on the terrain floor inside their room.

4. **Survival caps total live soldiers at 140 (80 Covenant), and raising to 200 near the Firebase blows `gl_compatibility` rigid-part draw calls while >300 m double-draws** (`source trace`: `data/v67/survival_waves.json:97,500`, `data/v70/survadmit.json:7-8`, `data/v66/skinfold.json:5`, `fps/v66/crowd/crowd.gd:60,66-98`, `fps/v66/desert/drawbudget.gd:55-83`, `data/v66/desert/desert.json:25`)
   - **What goes wrong:** `cap_alive: 80` / `total_max: 140` prevents 200 live soldiers; `units_skin_v66: false` leaves ~19–23 separate rigid `MeshInstance3D`s per non-Elite soldier `<=60 m`; >300 m draws `CrowdV66` MultiMeshes plus 200 unbatched `StandardMaterial3D.new()` billboards simultaneously at 60 Hz physics.
   - **Concrete failing case:** Demo never reaches 200 soldiers (`<=140` total / `<=80` enemies), or raising the cap pushes 120+ soldiers inside 60 m of Firebase Command (`2,000–2,600+` soldier draw calls alone) and tanks host FPS.

5. **Explosions near dense Firebase walls, rocks, and wreckage deal zero splash damage to soldiers (`max_results = 64` collider starvation)** (`source trace`: `fps/soldier_draw/soldier_hits.gd:235-265`, `fps/v58/vehicle_v58.gd:1204-1234`)
   - **What goes wrong:** `intersect_shape(q, 64)` returns static world colliders first and returns early at `out.size() >= 64` (`fps/soldier_draw/soldier_hits.gd:250-251`) before testing soldier `HitBox` OBBs.
   - **Concrete failing case:** Rocket, tank shell, or grenade lands among 10 Grunts in a prop/wreck-dense Firebase breach (>=64 world colliders in blast sphere) and deals `0` damage to every Grunt.

6. **6 LAN joiners are absent from C++ `ReachBrainPool`, take friendly fire from UNSC Marines, and are ignored by Covenant AI inside vehicles (while Wraith shells credit UNSC)** (`source trace`: `fps/v66/brains/brains.gd:247-255`, `fps/merge02/director.gd:519-526,610-612`, `fps/merge02/brain_base.gd:251-255`, `fps/v58/vehicle_v58.gd:1217,1230`)
   - **What goes wrong:** 1-player `publish_store`, `_shot_exclusions` omitting joiner `proxy_dir` hitboxes with friendly fire ON, `brain_base` LOS rays hitting joiners' own layer-4 vehicle hulls, and Wraith `_detonate` hardcoding UNSC `-1000`.
   - **Concrete failing case:** Joiner defending alongside UNSC Marines gets shot in the back by friendly Marine spread, while another joiner in an enclosed vehicle drives past Covenant squads unengaged.

7. **LAN joiner soldier hitboxes disable `hitrig_v63`, lag in `_process`, and freeze limb/crouch poses beyond 60 m** (`source trace`: `fps/merge02/soldier.gd:184,520-528`, `fps/v66/crowd/crowd.gd:60,93-94`, `fps/v67/net/client_world.gd:114-133,253-256`, `fps/v70/headclaim/headclaim.gd:44-55`)
   - **What goes wrong:** `net_proxy = true` disables `hitrig_v63`, and `CrowdV66.take` >60 m returns before `motion.render()`, freezing `s.model.position` and head/limb crouch poses while `CrowdV66` renders upright at `s.global_position`.
   - **Concrete failing case:** Joiner snipes an Elite at 85 m that crouched before crossing 60 m and then stood up; shots aimed at the visible head miss the frozen crouched `Head` `HitBox` or get downgraded to `"torso"` by `headclaim`.

8. **Host Alt-Tab or Windows notification popup soft-locks the LAN host in `host_hold` with uncaptured mouse and no pause menu** (`source trace`: `fps/systems/demo.gd:290-305,479-480`, `fps/v67/net/boot.gd:153-174`)
   - **What goes wrong:** `NOTIFICATION_APPLICATION_FOCUS_OUT` calls `soft_pause(self, true)` (`world.host_hold = true`, `MOUSE_MODE_VISIBLE`) without opening `EscMenu` and with no `FOCUS_IN` handler.
   - **Concrete failing case:** A Windows/Discord notification steals focus on the Host PC mid-wave; clicking back into the window leaves the host unable to look/aim with no menu visible until pressing `Esc` twice.

9. **3-hour LAN run degrades from unpooled node/material churn, unbounded `marker_rows` memory leak, and `_process(dt)` aircraft guns** (`source trace`: `fps/v64/feel/feel_hud.gd:24,189,335,356`, `fps/v67/hudimp/hudimp.gd:94,176-297`, `fps/merge02/director.gd:287-288,640-678,1006-1011`, `fps/v66/l2feel/craftguns.gd:172-195`, `fps/v66/vulghost/vulguns.gd:449-482`)
   - **What goes wrong:** Zero pooling across waves/projectiles/blasts, uncapped `marker_rows` appending every hit forever + per-frame `HudImp.state` Dictionary rebuilds, and aircraft cannons stepping/damaging in render `_process(dt)`.
   - **Concrete failing case:** Hour 2–3 of demo night accumulates tens of thousands of `marker_rows` entries and heavy allocator churn; frame drops widen `_process(dt)` steps on Falcon/Pelican/Vulture guns, causing erratic projectile tunneling/hit registration.

10. **C++ UB/OOB faults lack any native crash handler, and relaunching immediately wipes `heartbeat.log`** (`source trace` + `run`: `native/reach_ai/src/reach_pairs.cpp:62,67`, `native/reach_soldier/src/soldier_store.cpp:170-172`, `native/reach_soldier/src/soldier_kernels.cpp:139-146,342`, `client/diagnostics/recorder.gd:146-149`, `fps/v70/fps3drec/fps3drec.gd:205-208`)
    - **What goes wrong:** Signed negative left-shift UB `cx[i] << 32` across the `x < 0` half of the map, negative `tick` `SIZE_MAX` OOB write, 0 C++ SEH/minidump handlers, missing `res://build_sha.txt` (`"nosha"`), and `FileAccess.WRITE` truncating `heartbeat.log` on startup.
    - **Concrete failing case:** A LAN PC crashes in native code (or hangs and force-closes) and the player immediately relaunches `SURVIVAL_JOIN.bat` to rejoin—truncating `heartbeat.log` with no `crash_<stamp>.json` and `"build": "nosha"`, erasing all crash evidence.
