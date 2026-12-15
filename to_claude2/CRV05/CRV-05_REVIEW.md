gpt-6.3-astra · High

# CRV-05-Astra · Project Reach

**113 / 190 · 59.47 / 100** · main `11273cdc` · Sealed 2026-12-15T00:28:07Z

The code supports seven seats, but the full-load checks stop short of the demo bar. The most consequential risks are a host binding to the wrong adapter, population checks that miss a full lobby and lost or stale state during LAN play.

Desert Firebase survival on 26 December 2026. AAA shipping bar for a PC host, six LAN clients and 200 live soldiers. Legacy systems count only for dead code and upkeep.

**Evidence** · Blind static review. References are one-based at 11273cdc. All findings are source traces. No Godot, build, gameplay, benchmark or probe execution. Failure cases are conditional deductions. Scores are independent judgments. Only the master areas contribute to the total. Null means not applicable. Each table’s Source trace column labels every finding in that table.

## Master scorecard

| Area | /10 | Source trace |
|:--|--:|:--|
| 1. Architecture | 6 | Damage and flight have shared entry points. The director still coordinates brains, body placement, crew and combat in one tick. `fps/combat/damage.gd:26` · `fps/vehicles/flight_model.gd:24` · `fps/merge02/director.gd:943` |
| 2. Code craft | 5 | Types help at boundaries. Large routines mix roles and side effects. The crawl reset tests a condition and its just-computed negation. `fps/vehicles/flight_plane.gd:33` · `fps/v67/net/world.gd:550` · `fps/v58/vehicle_v58.gd:546` |
| 3. Calls | 6 | One store sync batches the handoff, but native code calls back into each node and snapshot work repeats lookups per peer and vehicle. `fps/v66/cpp/cpp.gd:273` · `native/reach_soldier/src/soldier_store.cpp:236` · `fps/v67/vehnet/vehnet.gd:482` |
| 4. Tuning in data | 7 | Wave loads and worker cadence are editable. Terrain thresholds and several fallback values still live in scripts. `data/v67/survival_waves.json:186` · `data/v66/brains.json:11` · `fps/v66/desert/terrain_view.gd:15` |
| 5. Built for the full game | 5 | Sector relinking and distance tiers help a large map. Dispersed players expand the near set and each active brain still scans the population. `fps/v66/desert/nav_desert.gd:815` · `fps/v66/desert/desfar.gd:52` · `native/reach_soldier/src/brain_core.cpp:133` |
| 6. Performance engineering | 6 | Native selection, batched crowds and delta snapshots save work. The host still walks the soldier list for every capture. No cut establishes frame or bandwidth margins. `fps/v66/crowd/crowd.gd:347` · `native/reach_soldier/src/brain_core.cpp:140` · `fps/v67/net/world.gd:707` |
| 7. Memory | 6 | Reusable slots and bounded histories help. The vehicle send cache retains peer-specific rows across departures. Three-hour stability is unproven. `native/reach_soldier/src/soldier_store.cpp:70` · `fps/v70/snapchunk/snapchunk.gd:220` · `fps/v67/vehnet/vehnet.gd:486` |
| 8. Threading | 6 | Workers read snapshots and join at a barrier. Three are configured. Most node updates and collision work remain serial. `native/reach_soldier/src/brain_core.cpp:78` · `data/v66/brains.json:11` · `fps/merge02/director.gd:958` |
| 9. Correctness and robustness | 5 | Receive and application order can lose input or restore stale state. Loading can also release on timeout with work pending. `fps/v70/inputflood/inputflood.gd:61` · `fps/v67/vehnet/vehnet.gd:1164` · `fps/v66/desert/desload.gd:99` |
| 10. Determinism | 5 | Fixed publication and replay traces help, but worker deadlines and render load affect decisions. The seed appears inside the compared trace. `fps/v66/brains/brains.gd:80` · `fps/v67/survival/surv.gd:612` · `tests/v70replay/replay_rec.gd:109` |
| 11. Networking | 6 | The seventh seat, acknowledged bucket deltas and prediction are real. Drivers supply poses. State ordering and six-client throughput remain concerns. `fps/v67/net/session.gd:99` · `fps/v70/snapchunk/snapchunk.gd:117` · `fps/v67/vehnet/vehnet.gd:966` |
| 12. Save safety | 7 | Temporary replacement, digest checks and stepwise migration are present. Some writers ignore errors and the outer save layer is outside scope. `fps/systems/safe_cfg.gd:110` · `fps/v59/onesave/payload.gd:102` · `fps/v59/onesave/payload.gd:124` |
| 13. Built-in measuring | 8 | Phase timers, network percentiles and memory and object counts support diagnosis. There is no matched result for the full target load. `fps/merge02/director.gd:996` · `fps/v67/net/world.gd:1263` · `client/diagnostics/memtrace.gd:107` |
| 14. Logging and crash trail | 7 | Build, seed, events and flushed heartbeats give useful context. Reopening the same heartbeat path truncates the previous run. `fps/v70/fps3drec/fps3drec.gd:120` · `client/diagnostics/recorder.gd:279` · `client/diagnostics/recorder.gd:149` |
| 15. Testing | 6 | Tests exercise repeated joins and planted faults. The capacity check stops at four players and the replay control can pass on metadata alone. `tests/v70churn/ch_soak.sh:39` · `tests/v70replay/replay_gauge.py:88` · `tests/v70wavesane/wavesane.gd:200` |
| 16. Dead code | 4 | An impossible branch and permanent true gates remain in live modules despite a switch ownership convention. `fps/vehicles/flight_plane.gd:34` · `fps/v67/net/session.gd:341` · `docs/v70_ship_checklist.md:17` |
| 17. Build and upkeep | 6 | Import and protocol checks plus a build stamp help. Native builds depend on a date-specific external directory. The root state notes describe an older lane. `tools/v70/cut/precut.py:91` · `native/reach_soldier/SConstruct:5` · `STATE.md:4` |
| 18. Net/cheat safety | 6 | The host checks membership, packet structure and movement limits. It still accepts bounded client poses. Discovery listens on all interfaces. `fps/v67/net/session.gd:433` · `fps/v67/vehnet/vehnet.gd:945` · `fps/v67/net/beacon.gd:71` |
| 19. Files and secrets | 6 | Navigation data denies object decoding. The default optional bundle can mount without an identity check. No full dependency or shipped-secret audit is evidenced. `fps/v67/navbake/navbake.gd:120` · `fps/v70/friendpack/friendpack.gd:70` · `data/v70/packsign.json:3` |

## Systems

| System | /10 | Source trace |
|:--|--:|:--|
| Soldier sim | 7 | Snapshot workers and fixed publication are credible. Late completion can still change which answer the director consumes. `native/reach_soldier/src/brain_core.cpp:85` · `fps/v66/brains/brains.gd:84` · `fps/merge02/director.gd:945` |
| Soldier drawing and hits | 6 | Crowds batch well and the hit rig caches poses. Riders copy the drawn pose during frame processing. `fps/v66/crowd/crowd.gd:350` · `fps/merge02/soldier.gd:513` · `fps/v63/determ/hitrig.gd:125` |
| Flight and vehicles | 6 | Distinct flight modes and finite checks help. Vehicle state can change on an older packet before the time check. `fps/vehicles/flight_model.gd:44` · `fps/vehicles/flight_plane.gd:52` · `fps/v67/vehnet/vehnet.gd:1181` |
| Combat and waves | 6 | The host runs a data-driven schedule. Render performance changes reinforcement counts and the total limit is conditional. `fps/combat/damage.gd:26` · `fps/v67/survival/surv.gd:612` · `fps/v70/survadmit/survadmit.gd:64` |
| Networking | 6 | The host plus six fit the default roster. Per-bucket acknowledgments help under loss, but input is discarded before edge preservation. `fps/v67/net/session.gd:99` · `fps/v70/snapchunk/snapchunk.gd:179` · `fps/v67/net/world.gd:904` |
| Boot | 6 | Threaded requests, staged draws and timing logs are useful. Timed release allows incomplete warm-up. `fps/v66/preload/preload.gd:184` · `fps/v66/desert/desload.gd:97` · `fps/v69/loadledger/ledger.gd:32` |
| World and UI | 6 | Terrain uses multiple detail levels. The tactical map scans actors even when closed and samples contacts on the frame clock. `fps/v66/desert/terrain_view.gd:245` · `fps/v66/desert/tacmap3d.gd:829` · `fps/v66/desert/tacmap3d.gd:855` |

## Top 10 risks for 26 December

### 1. All six joins can miss the host

The game binds one address selected by prefix rank, without considering which adapter reaches the players. **Failing case** — A PC has an isolated 192.168 virtual adapter and a 10.x Ethernet LAN. The virtual adapter wins. The join code names it and the socket is absent on the players’ LAN.

**Source trace** · `fps/v67/net/session.gd:110` · `fps/v70/lanbind/lanbind.gd:67` · `fps/v67/net/joincode.gd:94`

### 2. A full lobby escapes the population check

An ordinary wave that fits the ground limit returns before checking the 140 total. The ceiling test stops at four players. **Failing case** — With 84 friendly soldiers, 56 counted enemies and none aboard, a four-soldier load passes the ground check at 60 of 80. The projected total rises from 140 to 144. This exposes a gap in load coverage. Actual frame cost is unknown.

**Source trace** · `fps/v70/survadmit/survadmit.gd:63` · `data/v70/survadmit.json:7` · `tests/v70wavesane/wavesane.gd:200`

### 3. A joiner loses a jump after a hitch

The receive path trims to 12 before the host tick can carry forward a dropped jump. Movement can diverge until correction. **Failing case** — Thirteen new commands arrive together with a single jump in the first. Receive drops that command. The later preservation pass sees exactly 12.

**Source trace** · `fps/v67/net/world.gd:904` · `fps/v70/inputflood/inputflood.gd:61` · `fps/v67/net/world.gd:594`

### 4. An older update can hide a live vehicle

Visibility and collision flags apply before the transform history rejects old time stamps. **Failing case** — A newer visible update for a non-owned vehicle arrives before an older hidden update. Position stays fresh, but the old update hides the vehicle and can clear collision until another update.

**Source trace** · `fps/v67/vehnet/vehnet.gd:1164` · `fps/v67/vehnet/vehnet.gd:1181` · `fps/v68/survnet/survnet.gd:451`

### 5. A busy host can stall and consume older AI decisions

The publish path waits up to 16 ms, then takes the completed buffer even on timeout. A busy pool can replace a queued snapshot. **Failing case** — With a previous result still pending beyond the deadline, the same tick can use an older set on a loaded PC and the expected set on a quiet one. The wait alone nearly fills a 60 Hz frame.

**Source trace** · `fps/v66/brains/brains.gd:80` · `fps/v66/brains/brains.gd:84` · `native/reach_soldier/src/brain_core.cpp:49`

### 6. Loading can finish with work outstanding

The timeout path lifts the screen even if readiness is false. The network world treats a lifted screen as loaded. **Failing case** — A fleet bake remains incomplete and the progress signature stops changing after the soft cap. Once the stall interval expires, the screen lifts without the normal 30 ready frames.

**Source trace** · `fps/v66/desert/desload.gd:82` · `fps/v66/desert/desload.gd:97` · `fps/v67/net/world.gd:319`

### 7. The same wave changes with host rendering cost

The host uses measured frame time and draw count to decide how many heavy units to send. **Failing case** — At the first standard endless cycle, with free pools and no storm, a 13 ms average and 900 peak draws allow 10 of each. At a 16 ms average, 15 reserve slots split into 8 and 7. Identical commands face different opposition.

**Source trace** · `fps/v67/survival/surv.gd:612` · `fps/v67/survival/surv.gd:627` · `data/v67/survival_waves.json:345`

### 8. The endless escalation outgrows its pools

The director increases requested counts, but the launch loops can only use prebuilt units. **Failing case** — At 21 minutes with frame cost below both thresholds, each target rises from 10 to 13. Each pool holds only 10, even if every unit is free. The extra three of each cannot appear together.

**Source trace** · `fps/v67/survival/surv.gd:291` · `fps/v67/survival/surv.gd:615` · `tests/v70wavesane/wavesane.gd:439`

### 9. Clustered impacts defeat effect throttling

Effect detail uses the total number released at impact time. All impacts between releases share one decision. **Failing case** — Six bombs are released before any land and no further release occurs. With the counter at six and the interval at two, all six request full effects instead of three.

**Source trace** · `data/v67/survival_waves.json:324` · `fps/v67/survival/surv.gd:798` · `fps/v67/survival/surv.gd:814`

### 10. The replay control can report a false success

The control compares whole-file digests, including a header containing the seed. **Failing case** — A regression ignores the seed during simulation. The header still changes from seed 2 to 3. Identical fight records can satisfy the different-seed check when the repeated runs agree.

**Source trace** · `tests/v70replay/replay_rec.gd:109` · `tests/v70replay/replay_gauge.py:49` · `tests/v70replay/replay_gauge.py:88`

## Supporting evidence · source trace

**Seat count** · The base is six. The enabled host-seat increment adds one, for seven unless an environment override changes it. `data/v67/net.json:5` · `data/v70/seatcap.json:3` · `fps/v70/seatcap/seatcap.gd:35`

**Population** · The standard PC ground cap is 80. At 12 Marines per participant, seven full squads add 84. The resulting 164 is a sizing example, neither a universal cap nor proof of 200 live soldiers. `data/v67/survival_waves.json:97` · `data/v59/feelb2.json:26` · `data/v70/marinelan.json:8`

**Load coverage** · The wave check compares its four-player maximum with 128. The churn script starts at a 128 enemy override by default. Neither establishes the requested simultaneous load on a rendered host. `data/v70/survr2m.json:9` · `tests/v70wavesane/wavesane.gd:202` · `tests/v70churn/ch_soak.sh:16`

**Jump coverage** · Both trimming and jump preservation default on. The jump test fills the host queue itself and calls the host tick, bypassing receive. `data/v70/inputflood.json:4` · `data/v70/inputkeep.json:4` · `tests/v70inputkeep/g_inputkeep.gd:40`

**Endless settings** · Both pools start at ten and the targets add three each minute. The reserve trades four infantry places per heavy above a minimum of 20 infantry. `data/v67/survival_waves.json:311` · `data/v67/survival_waves.json:330` · `data/v67/survival_waves.json:351`

**Loading limits** · The standard screen cap is 120 seconds. Past it, unchanged progress can release after 20 seconds, or 60 while threaded requests are busy. The hard limit is 600 seconds. `data/v66/desert/desert.json:72` · `data/v70/loadgate.json:3` · `data/v70/loadgate2.json:7`

**Build evidence** · The committed buildloop directory contains only the join launcher. The pinned pre-cut script checks imports and message IDs, then writes a SHA. The launcher takes the FPS scene directly. `tools/buildloop/bats_lan/SURVIVAL_JOIN.bat:235` · `tools/v70/cut/precut.py:83` · `tools/v70/cut/precut.py:112`

**Upkeep** · The checklist calls for switch owners and controls. The root README still introduces the RTS simulation and the default export path names V58. `docs/v70_ship_checklist.md:17` · `README.md:19` · `export_presets.cfg:12`

**Test inputs** · The tactical map probes inject key presses and relative mouse movement. The host benchmark runs headless, so it cannot establish rendered frame times for the LAN night. `tests/v70tacmap/open_map.gd:51` · `tests/v66desert/test_tacmap3d.gd:40` · `tests/v70hostbench/hb.sh:17`

**Input loss** · The client retains up to 32 commands, so 13 unacknowledged commands fit. The later trim carries a jump only when more than 12 remain. `fps/v67/net/world.gd:241` · `fps/v70/inputkeep/inputkeep.gd:48` · `fps/v70/inputkeep/inputkeep.gd:56`

**Worker deadline** · Fixed lag is enabled with a 16 ms wait. The store path takes completed answers before publishing again. `data/v66/brains.json:8` · `data/v66/brains.json:22` · `fps/v66/brains/brains.gd:256`

**External build tooling · source trace** — Only the join launcher is committed under tools/buildloop. For the missing builder, the external script copies a base PCK and applies an overlay (lines 248–251). It also defines a performance verdict (line 500). That unpinned script gives context only. No cut from this commit was available. `C:\Users\costa\Project Reach - Installation 00\tools\buildloop\reach_build.py`

## Section scorecards

### 1. Soldier brain and C++

| Area | /10 | Source trace |
|:--|--:|:--|
| 1. Architecture | 7 | Snapshot handoff separates worker computation from the scene director. `native/reach_soldier/src/brain_core.cpp:38` · `fps/merge02/director.gd:945` |
| 2. Code craft | 6 | Separate update and decision routines still mix crew policy with behavior. `fps/merge02/brain.gd:15` · `fps/merge02/brain.gd:153` |
| 3. Calls | 7 | Batch publication from the store, then individual queries for nearby IDs. `fps/v66/brains/brains.gd:257` · `fps/v66/brains/brains.gd:279` |
| 4. Tuning in data | 7 | Cadence is data-driven. Suppression decay is embedded. `data/v66/brains.json:14` · `fps/merge02/brain.gd:18` |
| 5. Built for the full game | 5 | An inner scan per active soldier grows quadratically. `native/reach_soldier/src/brain_core.cpp:123` · `native/reach_soldier/src/brain_core.cpp:133` |
| 6. Performance engineering | 7 | Column storage and partial sorting reduce cost per search. `native/reach_soldier/src/soldier_store.cpp:54` · `native/reach_soldier/src/brain_core.cpp:140` |
| 7. Memory | 6 | Slots recycle, but synchronization constructs a new presence map each tick. `native/reach_soldier/src/soldier_store.cpp:106` · `fps/v66/cpp/cpp.gd:228` |
| 8. Threading | 7 | Joined shutdown and a guarded completion count support three workers. `native/reach_soldier/src/brain_core.cpp:33` · `native/reach_soldier/src/brain_core.cpp:90` · `data/v66/brains.json:11` |
| 9. Correctness and robustness | 7 | Missing native code falls back and old answers are rejected. `fps/v66/brains/brains.gd:112` · `fps/v66/brains/brains.gd:284` |
| 10. Determinism | 6 | A timed-out wait still consumes the latest result. A queued snapshot can be replaced. `fps/v66/brains/brains.gd:80` · `native/reach_soldier/src/brain_core.cpp:49` |
| 11. Networking | 6 | Remote proximity influences simulation rate. Capture still includes every valid soldier. `fps/v66/desert/desfar.gd:48` · `fps/v67/net/world.gd:707` |
| 12. Save safety | n/a | The worker pool has no independent save format. |
| 13. Built-in measuring | 8 | The bridge and the director both accumulate phase costs. `fps/v66/brains/brains.gd:134` · `fps/merge02/director.gd:996` |
| 14. Logging and crash trail | 6 | Missing libraries and wave transitions are visible. No per-decision crash history was established. `fps/v66/brains/brains.gd:112` · `fps/v70/fps3drec/fps3drec.gd:95` |
| 15. Testing | 7 | The race harness checks answer ticks. Replay rejects an absent worker class. `tests/v70brainrace/brainrace.cpp:37` · `tests/v70replay/replay_gauge.py:76` |
| 16. Dead code | 5 | An always-true gate coexists with another check that can block the pool. `fps/v66/brains/brains.gd:54` · `fps/v66/brains/brains.gd:100` |
| 17. Build and upkeep | 6 | Source stamps and strict float flags help, but the binding path is machine-dependent. `native/reach_soldier/SConstruct:5` · `native/reach_soldier/SConstruct:9` · `native/NATIVE_STAMP.json:18` |
| 18. Net/cheat safety | n/a | Worker snapshots have no peer-facing decoder. Admission is scored in section 3. |
| 19. Files and secrets | 6 | Configuration uses JSON and the extension has a source digest. Binding provenance is incomplete. `fps/v66/brains/brains.gd:28` · `native/NATIVE_STAMP.json:18` |

### 2. Soldier bodies, animation and hits

| Area | /10 | Source trace |
|:--|--:|:--|
| 1. Architecture | 7 | A distinct simulation rig covers walking. Riders use the presentation pose. `fps/merge02/soldier.gd:501` · `fps/merge02/soldier.gd:513` |
| 2. Code craft | 6 | A readable cache key sits beside a long, stateful motion routine. `fps/v63/determ/hitrig.gd:125` · `fps/merge021/motion.gd:315` |
| 3. Calls | 7 | One native fill per crowd list, but rider processing still looks up the crowd node. `fps/v66/crowd/crowd.gd:347` · `fps/merge02/soldier.gd:509` |
| 4. Tuning in data | 6 | Distance tiers are configured. Pose clamps stay inline. `data/v66/desert/desert.json:74` · `fps/v63/determ/hitrig.gd:138` |
| 5. Built for the full game | 6 | Distance thinning and crowd capacity scale. Separated players keep more agents near. `fps/v66/desert/desfar.gd:52` · `fps/v66/crowd/crowd.gd:343` |
| 6. Performance engineering | 7 | MultiMesh uploads and equality-based pose skips avoid repeated work. `fps/v66/crowd/crowd.gd:350` · `fps/v63/determ/hitrig.gd:127` |
| 7. Memory | 6 | Capacity is reused, but buffers are padded and a pose key array is rebuilt. `fps/v66/crowd/crowd.gd:349` · `fps/v63/determ/hitrig.gd:125` |
| 8. Threading | 5 | Physics placement and frame submission run in serial script loops. `fps/merge02/director.gd:966` · `fps/v66/crowd/crowd.gd:325` |
| 9. Correctness and robustness | 7 | Both native input length and missing rig roots are guarded. `native/reach_soldier/src/pose.cpp:429` · `fps/v66/floorwalk/floorwalk.gd:897` |
| 10. Determinism | 5 | Far hits can track current poses. Rider hit transforms depend on render cadence. `fps/v66/floorwalk/floorwalk.gd:906` · `fps/merge02/soldier.gd:507` · `fps/merge02/soldier.gd:513` |
| 11. Networking | 6 | Proxy interpolation derives visible motion from compact host state. `fps/merge021/motion.gd:44` · `fps/v67/net/world.gd:1112` |
| 12. Save safety | n/a | No separate durable pose format is involved in the live draw loop. |
| 13. Built-in measuring | 7 | Draw totals and pose skips are counted, without an end-to-end GPU cost. `fps/v66/crowd/crowd.gd:340` · `fps/v63/determ/hitrig.gd:128` |
| 14. Logging and crash trail | 5 | A skip or pose increments counters. The missing node is hard to reconstruct after a crash. `native/reach_soldier/src/pose.cpp:430` · `fps/v63/determ/hitrig.gd:118` |
| 15. Testing | 7 | A test deliberately drops look direction from the pose key to check for stale poses. `tests/v70poseskip/poseskip.gd:76` · `tests/v70poseskip/poseskip.gd:82` |
| 16. Dead code | 5 | Native and script paths coexist. The fallback still has a runtime purpose. `fps/v66/crowd/crowd.gd:327` · `fps/merge021/motion.gd:315` |
| 17. Build and upkeep | 6 | Feature detection accommodates different extension builds. Available pose checks can vary by build. `native/reach_soldier/src/pose.cpp:44` · `fps/v70/poseguard/poseguard.gd:34` |
| 18. Net/cheat safety | 6 | The host checks claimed regions and target bounds without reconstructing each drawn joint. `fps/v67/net/world.gd:1511` · `fps/v67/net/world.gd:1613` |
| 19. Files and secrets | 6 | Native pose inputs have guards. External art inherits the shared bundle policy. `native/reach_soldier/src/pose.cpp:429` · `fps/v58/friend_pack.gd:59` |

### 3. Networking, sessions and saves

| Area | /10 | Source trace |
|:--|--:|:--|
| 1. Architecture | 6 | Session, world and codec are separate. The world dispatcher still spans many gameplay responsibilities. `fps/v67/net/boot.gd:52` · `fps/v67/net/session.gd:437` · `fps/v67/net/world.gd:860` |
| 2. Code craft | 5 | Typed entry points lead into long handlers with mutable peer dictionaries. `fps/v67/net/world.gd:550` · `fps/v67/net/world.gd:1127` |
| 3. Calls | 6 | Encoded sections are shared per baseline. Vehicles repeat lookup work per recipient. `fps/v70/snapchunk/snapchunk.gd:118` · `fps/v67/vehnet/vehnet.gd:482` |
| 4. Tuning in data | 7 | Snapshot frequency is configured. Queue depth is repeated in receive and simulation code. `data/v67/net.json:6` · `fps/v67/net/world.gd:594` |
| 5. Built for the full game | 6 | Seven seats and partitioned deltas fit the brief. There is no spatial filter in normal soldier capture. `fps/v67/net/session.gd:99` · `fps/v70/snapchunk/snapchunk.gd:73` · `fps/v67/net/world.gd:707` |
| 6. Performance engineering | 6 | Baseline caching saves encoding. The vehicle loop repeats for each peer. `fps/v70/snapchunk/snapchunk.gd:112` · `fps/v67/vehnet/vehnet.gd:472` |
| 7. Memory | 5 | History expires, but disconnect cleanup leaves the per-peer vehicle send cache behind. `fps/v67/net/world.gd:784` · `fps/v67/vehnet/vehnet.gd:353` · `fps/v67/vehnet/vehnet.gd:486` |
| 8. Threading | 5 | Packet drain and order application run synchronously until their queues empty. `fps/v67/net/session.gd:223` · `fps/v67/net/world.gd:625` |
| 9. Correctness and robustness | 5 | Trimming precedes input preservation and stale vehicle flags precede timestamp rejection. `fps/v67/net/world.gd:904` · `fps/v70/inputflood/inputflood.gd:62` · `fps/v67/vehnet/vehnet.gd:1181` |
| 10. Determinism | 5 | Wall time funds commands and clock estimates follow arrivals. `fps/v70/cmdbudget/cmdbudget.gd:57` · `fps/v67/net/world.gd:1064` |
| 11. Networking | 6 | Packed deltas, independently acknowledged sections and prediction replay are implemented. `fps/v67/net/codec.gd:100` · `fps/v70/snapchunk/snapchunk.gd:179` · `fps/v67/net/world.gd:1169` |
| 12. Save safety | 7 | Replacement, non-object decode and migration checks are visible. Outer save rotation is out of scope. `fps/systems/safe_cfg.gd:110` · `fps/v59/onesave/payload.gd:105` · `fps/v59/onesave/payload.gd:124` |
| 13. Built-in measuring | 8 | Host cost, view error, bytes and client corrections are exposed. `fps/v67/net/world.gd:1263` · `fps/v67/net/session.gd:242` |
| 14. Logging and crash trail | 7 | Load timeout mode and peer identity are recorded. Retention depends on the recorder. `fps/v67/net/session.gd:291` · `fps/v70/fps3drec/fps3drec.gd:144` |
| 15. Testing | 6 | Six churn clients exercise joins. The jump probe starts downstream of packet trimming. `tests/v70churn/ch_soak.sh:39` · `tests/v70inputkeep/g_inputkeep.gd:40` |
| 16. Dead code | 5 | Early retry and stall predicates are permanently enabled. `fps/v67/net/session.gd:309` · `fps/v67/net/session.gd:342` |
| 17. Build and upkeep | 6 | Wire ID clashes are checked. Protocol identity does not identify a specific build. `tools/v70/cut/precut.py:91` · `fps/v67/net/session.gd:34` |
| 18. Net/cheat safety | 6 | Admission checks and size limits help. Discovery still binds broadly. `fps/v67/net/session.gd:458` · `fps/v70/netred2/netred2.gd:137` · `fps/v67/net/beacon.gd:71` |
| 19. Files and secrets | 6 | Reconnect tokens use fresh randomness. Their writer ignores the return code. `fps/v70/heldtoken/heldtoken.gd:49` · `fps/v70/heldtoken/heldtoken.gd:50` |

### 4. Combat and waves

| Area | /10 | Source trace |
|:--|--:|:--|
| 1. Architecture | 6 | Damage dispatch is shared. The wave coordinator also drives warning UI and aircraft. `fps/combat/damage.gd:26` · `fps/v67/survival/surv.gd:383` |
| 2. Code craft | 6 | Schedule construction is separate. Cycle selection mixes quotas, render load and stats. `fps/v67/survival/surv.gd:250` · `fps/v67/survival/surv.gd:604` |
| 3. Calls | 5 | Alive counts are sampled, but bursts still traverse the soldier list. `fps/v67/survival/surv.gd:375` · `fps/v67/survival/surv.gd:838` |
| 4. Tuning in data | 8 | The wave table holds loads, difficulty overrides and governor thresholds. `data/v67/survival_waves.json:186` · `data/v67/survival_waves.json:344` · `fps/v67/survival/surv.gd:104` |
| 5. Built for the full game | 5 | Total admission is conditional and the ceiling test enumerates only one through four players. `fps/v70/survadmit/survadmit.gd:64` · `tests/v70wavesane/wavesane.gd:200` |
| 6. Performance engineering | 6 | Cheap distance rejection and instancing help. Each live visual still gets an individual transform. `fps/v67/survival/surv.gd:839` · `fps/v67/survival/surv.gd:823` |
| 7. Memory | 7 | Heavy units are pooled and impacts remove entries. Long-session heap behavior is unmeasured. `fps/v67/survival/surv.gd:291` · `fps/v67/survival/surv.gd:813` |
| 8. Threading | 5 | Aircraft, ground units and area checks are serial within the physics path. `fps/v67/survival/surv.gd:387` · `fps/v67/survival/surv.gd:838` |
| 9. Correctness and robustness | 5 | An admission shortcut bypasses a ceiling. Concurrent effects share a global counter. `fps/v70/survadmit/survadmit.gd:64` · `fps/v67/survival/surv.gd:814` |
| 10. Determinism | 4 | Render frame cost and draw counts alter authoritative heavy quotas. `fps/v67/survival/surv.gd:338` · `fps/v67/survival/surv.gd:612` · `fps/v67/survival/surv.gd:628` |
| 11. Networking | 6 | Clients mirror host state and receive a reliable end event. Periodic state is separate. `fps/v67/survival/surv.gd:369` · `fps/v68/survnet/survnet.gd:858` · `fps/v68/survnet/survnet.gd:874` |
| 12. Save safety | n/a | No durable mid-wave resume contract was identified for this survival session. |
| 13. Built-in measuring | 7 | Frame samples and requested versus launched counts are available. `fps/v67/survival/surv.gd:339` · `fps/v67/survival/surv.gd:650` |
| 14. Logging and crash trail | 7 | Cycle decisions and wave changes are logged. The console records more detail than the crash trail. `fps/v67/survival/surv.gd:657` · `fps/v70/fps3drec/fps3drec.gd:95` |
| 15. Testing | 6 | Budget warnings can exit successfully. The player matrix excludes a full lobby. `tests/v70wavesane/wavesane.gd:172` · `tests/v70wavesane/wavesane.gd:200` |
| 16. Dead code | 5 | Runtime controls can suppress launches or later cycles. Their production lifetime is unclear. `fps/v67/survival/surv.gd:543` · `fps/v67/survival/surv.gd:596` |
| 17. Build and upkeep | 6 | Default difficulty is explicit. A pool shortfall can remain an advisory. `data/v67/survival_waves.json:394` · `tests/v70wavesane/wavesane.gd:442` |
| 18. Net/cheat safety | 6 | Host claim checks and budgets are present. Damage still starts from client reports. `fps/v67/net/world.gd:1507` · `fps/v67/net/world.gd:1514` |
| 19. Files and secrets | 6 | JSON avoids executable parsing. Nested tables receive only partial structural checks. `fps/v67/survival/surv.gd:74` · `fps/v67/survival/surv.gd:90` |

### 5. Vehicles and flight

| Area | /10 | Source trace |
|:--|--:|:--|
| 1. Architecture | 6 | A shared flight entry selects modes, but driver and crew roles still steer state transitions. `fps/vehicles/flight_model.gd:27` · `fps/vehicles/flight_model.gd:44` · `fps/v58/vehicle_v58.gd:587` |
| 2. Code craft | 5 | Dead conditions and a tick that combines role, movement and firing complicate review. `fps/vehicles/flight_plane.gd:33` · `fps/v58/vehicle_v58.gd:546` |
| 3. Calls | 5 | Snapshot lookups and seat work repeat inside hot paths. `fps/v67/vehnet/vehnet.gd:482` · `fps/v58/vehicle_v58.gd:593` |
| 4. Tuning in data | 6 | Tuning rows supply flight values alongside inline thresholds and defaults. `fps/vehicles/flight_plane.gd:63` · `fps/vehicles/flight_plane.gd:64` · `fps/actors/dropship/controller.gd:490` |
| 5. Built for the full game | 5 | The host maps a fleet to each peer and traverses it again on each send. `fps/v67/vehnet/vehnet.gd:399` · `fps/v67/vehnet/vehnet.gd:472` |
| 6. Performance engineering | 6 | Unchanged transforms can be suppressed. Wheel visuals still update individually. `fps/v67/vehnet/vehnet.gd:484` · `fps/v58/vehicle_v58.gd:1011` |
| 7. Memory | 5 | Effects are freed, but fresh send records accumulate by peer and vehicle. `fps/v58/vehicle_v58.gd:1005` · `fps/v67/vehnet/vehnet.gd:486` |
| 8. Threading | 5 | Remote transform application and flight collision handling are serial scene work. `fps/v67/vehnet/vehnet.gd:411` · `fps/vehicles/flight_plane.gd:210` |
| 9. Correctness and robustness | 5 | Nonfinite flight state stops safely. Stale flags can still alter visibility. `fps/vehicles/flight_plane.gd:52` · `fps/v67/vehnet/vehnet.gd:1164` |
| 10. Determinism | 5 | Extrapolation uses time since arrival and motion uses scene collision results. `fps/v67/vehnet/vehnet.gd:418` · `fps/vehicles/flight_plane.gd:210` |
| 11. Networking | 6 | The host enforces driver identity and sequence, then adopts a bounded client transform. `fps/v67/vehnet/vehnet.gd:917` · `fps/v67/vehnet/vehnet.gd:967` |
| 12. Save safety | 6 | The shared payload collects host properties and handles a different map. Full flight continuity is unverified. `fps/v59/onesave/payload.gd:228` · `fps/v59/onesave/payload.gd:440` |
| 13. Built-in measuring | 7 | Impact phase costs and drive refusals are counted. `fps/v58/vehicle_v58.gd:1238` · `fps/v67/vehnet/vehnet.gd:960` |
| 14. Logging and crash trail | 6 | Both refusal and correction have logs. No continuous pose trail was established. `fps/v67/vehnet/vehnet.gd:963` · `fps/v67/vehnet/vehnet.gd:1170` |
| 15. Testing | 6 | A first-play collision-pair limit can fail the gauge. It covers only three frames. `tests/v70flyhitch/ri_flyhitch.gd:48` · `tests/v70flyhitch/ri_flyhitch.gd:51` |
| 16. Dead code | 4 | The crawl reset condition cannot hold immediately after its assignment. `fps/vehicles/flight_plane.gd:33` · `fps/vehicles/flight_plane.gd:34` |
| 17. Build and upkeep | 6 | Plane and hover modules are discoverable, with continued dependence on versioned helpers. `fps/vehicles/flight_model.gd:53` · `fps/vehicles/flight_model.gd:76` |
| 18. Net/cheat safety | 6 | The host checks the driver, pose and speed. It also accepts client transforms. `fps/v67/vehnet/vehnet.gd:915` · `fps/v67/vehnet/vehnet.gd:946` |
| 19. Files and secrets | n/a | The shared pack and save readers own the relevant trust boundaries. |

### 6. World, loading and interface

| Area | /10 | Source trace |
|:--|--:|:--|
| 1. Architecture | 6 | World assembly, survival and map collection have visible entry points. Setup coordinates many systems. `fps/v66/desert/desert_game_node.gd:39` · `fps/v66/desert/desert_game_node.gd:186` · `fps/v66/desert/tacmap3d.gd:810` |
| 2. Code craft | 5 | The map combines object classification, scene scanning and presentation. `fps/v66/desert/tacmap3d.gd:695` · `fps/v66/desert/tacmap3d.gd:810` |
| 3. Calls | 5 | Warm-up polls scene state and contacts scan live nodes while the map is closed. `fps/v66/desert/desload.gd:57` · `fps/v66/desert/tacmap3d.gd:829` |
| 4. Tuning in data | 7 | Load timing is configurable. Terrain detail thresholds are constants. `fps/v66/desert/terrain_view.gd:15` · `data/v66/desert/desert.json:72` |
| 5. Built for the full game | 6 | Terrain tiers and staged navigation repair support distance. LOD updates still traverse all tiles. `fps/v66/desert/terrain_view.gd:238` · `fps/v66/desert/nav_desert.gd:815` |
| 6. Performance engineering | 6 | Only changed meshes are assigned and contacts are rate-limited. Work persists offscreen. `fps/v66/desert/terrain_view.gd:258` · `fps/v66/desert/tacmap3d.gd:855` |
| 7. Memory | 6 | Draw stand-ins are freed. Loaded assets remain referenced without a demonstrated memory ceiling. `fps/v66/preload/preload.gd:243` · `fps/v66/preload/preload.gd:256` |
| 8. Threading | 6 | Resource requests use workers. Status collection and scene setup return to the main thread. `fps/v66/preload/preload.gd:184` · `fps/v66/preload/preload.gd:239` |
| 9. Correctness and robustness | 5 | A stall can release the screen. Some request failures count as finished work. `fps/v66/desert/desload.gd:97` · `fps/v66/preload/preload.gd:249` |
| 10. Determinism | 5 | Contact updates and loading completion depend on frame and wall clocks. `fps/v66/desert/tacmap3d.gd:849` · `fps/v66/desert/desload.gd:95` |
| 11. Networking | 6 | Lobby and discovery are integrated. Multiple adapters can lead discovery and play to different addresses. `fps/v67/net/boot.gd:56` · `fps/v67/net/boot.gd:75` |
| 12. Save safety | 7 | Newer versions are protected and writes use a temporary file. A settings caller ignores the result. `fps/systems/safe_cfg.gd:63` · `fps/systems/safe_cfg.gd:110` · `client/hud/settings.gd:97` |
| 13. Built-in measuring | 8 | Load hitches, open-map timing and orphan counts are visible. `fps/v69/loadledger/ledger.gd:32` · `fps/v66/desert/tacmap3d.gd:891` · `client/diagnostics/memtrace.gd:110` |
| 14. Logging and crash trail | 7 | Crash notification writes a dump. An abrupt stop leaves a heartbeat vulnerable to truncation. `client/diagnostics/recorder.gd:125` · `client/diagnostics/recorder.gd:149` |
| 15. Testing | 7 | Key events and relative mouse motion traverse Godot input. No packaged hardware result was supplied. `tests/v70tacmap/open_map.gd:51` · `tests/v66desert/test_tacmap3d.gd:40` |
| 16. Dead code | 5 | The default project scene and the direct LAN entry both remain. This is an upkeep cost, with no evidence the RTS scene runs during survival. `project.godot:14` · `tools/buildloop/bats_lan/SURVIVAL_JOIN.bat:235` |
| 17. Build and upkeep | 6 | Cut checks and export exclusions help. Root guidance predates current desert settings. `export_presets.cfg:11` · `tools/v70/cut/precut.py:83` · `STATE.md:4` |
| 18. Net/cheat safety | 5 | Gameplay admission checks address class, while discovery listens on all interfaces. `fps/v67/net/beacon.gd:71` · `fps/v70/lanbind/lanbind.gd:96` |
| 19. Files and secrets | 6 | Navigation forbids objects and checks cells. Bundle identity can be optional. `fps/v67/navbake/navbake.gd:120` · `fps/v67/navbake/navbake.gd:132` · `fps/v70/friendpack/friendpack.gd:72` |
