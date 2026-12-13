# Project Reach • CRV-02 Astra code review

**96 / 190 · 50.53 / 100**　 |　 **+11 points** over V69　 |　 **Seven-player demo blocked on the default host**

13 December 2026 · main `ed0cec89` · `land-g16-1` · **gpt-6.3-astra** · high reasoning  
Blind scores sealed **2026-12-13T15:21:36Z** · [Machine-readable scores](CRV-02-Astra_SCORES.json)

**Source trace.** The PC host uses one of six roster slots. Five friends can join by default. The sixth is refused even though the transport accepts more connections. The release decision should wait for a seven-player session at the intended load. See risks 1–2 below.

**Review scope.** Desert Firebase survival on 26 December, assessed against a AAA demo with a PC host, six LAN friends and 200 live soldiers. Only the 19 areas contribute to the total. The seven systems are independent cross-checks. All findings are **source trace**, including observations from supplied logs. No Godot, timed test or reviewer gameplay run took place. Failing cases describe expected behavior to verify.

## 1. Master scores

| # | Area | /10 | Basis | Evidence and assessment |
|---:|---|---:|---|---|
| 1 | Architecture | **6** | source trace | The joiner gets a read-only soldier world and aircraft share one flight dispatcher. The main physics loop still decides remote ownership, player damage, vehicle updates and sound together. `fps/v67/net/boot.gd:35`, `fps/vehicles/flight_model.gd:23`, `fps/systems/demo.gd:638` |
| 2 | Code craft | **4** | source trace | Typed bounds checks are easy to audit. The network world also owns prediction, telemetry and combat, with long positional records and dictionary contracts that callers must reconstruct. `fps/v67/net/safe_buf.gd:47`, `fps/v67/net/world.gd:764`, `fps/v67/net/world.gd:934` |
| 3 | Calls (how code is called, hot paths) | **5** | source trace | Ground vehicle queries reuse a dirty cache and the brain pool accepts a batch. Building it still walks nodes, reads dynamic properties and makes a packed array per soldier. `fps/systems/demo.gd:333`, `fps/v66/brains/brains.gd:131`, `fps/v66/brains/brains.gd:147` |
| 4 | Tuning in data | **7** | source trace | Wave sizes, timings and reserve policy live in one data set with difficulty overlays. The live flight path still embeds handling thresholds alongside data-driven charge and acceleration. `data/v67/survival_waves.json:308`, `fps/v67/survival/surv.gd:100`, `fps/vehicles/flight_plane.gd:137` |
| 5 | Built for the full game (scale) | **4** | source trace | Streaming tiles help the large map. The native nearest-enemy pass still scans the population for each active soldier, and snapshots encode the captured world again per peer. No seven-seat, 200-live budget is demonstrated. `fps/v66/desert/terrain_collide.gd:85`, `native/reach_soldier/src/brain_core.cpp:133`, `fps/v67/net/world.gd:700` |
| 6 | Performance engineering | **6** | source trace | Distance-based tick scheduling, native perception and spatial filtering reduce work. Long rays still traverse the soldier list and there is no supplied frame-time distribution for the target fight. `fps/merge02/director.gd:954`, `native/reach_soldier/src/brain_core.cpp:113`, `fps/soldier_draw/soldier_hits.gd:127` |
| 7 | Memory | **4** | source trace | Aircraft are pooled and snapshot history expires. Host view-error samples keep growing with traffic, without a matching retirement path or three-hour plateau evidence. `fps/v67/survival/surv.gd:284`, `fps/v67/net/world.gd:682`, `fps/v67/net/world.gd:824` |
| 8 | Threading | **6** | source trace | The pool synchronizes work and joins workers on stop. Three workers are configured and the script still gathers scene data on the main thread. No evidence of broad 16-core scaling. `native/reach_soldier/src/brain_core.cpp:34`, `native/reach_soldier/src/brain_core.cpp:78`, `data/v66/brains.json:10` |
| 9 | Correctness | **5** | source trace | Stopping during the packet pump is deferred and broken deltas are rejected. A missing floor can leave a new remote frozen indefinitely, clearing inputs on every attempt. `fps/v67/net/session.gd:160`, `fps/v67/net/world.gd:904`, `fps/v67/net/world.gd:502` |
| 10 | Determinism | **4** | source trace | The fixed physics step helps, but the soldier golden forces a wait that ordinary play skips. Endless-wave composition also depends on the host’s measured frame time and draw count. `tests/golden/run_golden.py:35`, `fps/v66/brains/brains.gd:149`, `fps/v67/survival/surv.gd:542` |
| 11 | Networking | **5** | source trace | Per-peer acknowledged deltas and batched shot messages are sound choices. The default roster rejects player seven and the supplied smoke cannot establish latency or bandwidth at capacity. `fps/v67/net/world.gd:689`, `fps/v67/net/world.gd:1164`, `fps/v67/net/session.gd:397` |
| 12 | Save safety | **5** | source trace | Settings use a temporary file and rename, but the FPS caller ignores the result. The on-foot section checks a checksum and rejects version mismatches without upgrading the payload. `fps/systems/safe_cfg.gd:17`, `fps/systems/demo.gd:733`, `fps/v59/onesave/payload.gd:96` |
| 13 | Measuring | **7** | source trace | The in-game overlay counts live soldiers, draws and FPS. Boot stages record hitches, and snapshots record host cost. Long-session network metrics still retain and sort raw samples. `fps/v66/desert/desert_game_node.gd:730`, `fps/v69/loadledger/ledger.gd:29`, `fps/v67/net/world.gd:1075` |
| 14 | Logging | **5** | source trace | The recorder writes heartbeats and handles crash notifications. Its seed depends on a bound simulation link. The direct FPS entry lacks a demonstrated build, seed and last-event record on every peer, and the host launcher deletes the previous text log. `client/diagnostics/recorder.gd:122`, `client/diagnostics/recorder.gd:225`, `_build/SURVIVAL_HOST.bat:264` |
| 15 | Testing | **6** | source trace | Input events, mutation checks and a LAN hold harness give useful coverage. The supplied smoke ends with zero sessions and 16 soldiers. No current seven-player load or three-hour soak verdict is supplied. `tools/realinput/ri.gd:31`, `tests/golden/run_golden.py:36`, `_build/_logs/smoke_PLAY.txt:826` |
| 16 | Dead code | **3** | source trace | Some flight switches are constants now, yet old reset helpers and launcher overrides remain. The safe launcher asks for brain workers off while the runtime starts the pool whenever the native class is available. `fps/v69/boost/boost.gd:42`, `_build/PLAY_SAFE.bat:256`, `fps/v66/brains/brains.gd:74` |
| 17 | Build and upkeep | **5** | source trace | The native source and toolchain revision are documented. Rebuilding still needs a particular folder layout, the external builder layers files over V69, and G16 reports red watchdog and boot checks. `native/README.md:6`, `_build/BUILD_RESULT.json:4`, `_build/BUILD_RESULT.json:4165` |
| 18 | Net/cheat safety | **4** | source trace | Length checks and host plausibility checks reduce accidental damage from malformed input. The host still applies client-stated hit values within limits and the server setup does not restrict its bind to a LAN interface. `fps/v67/net/safe_buf.gd:48`, `fps/v67/net/world.gd:1297`, `fps/v67/net/session.gd:106` |
| 19 | Files and secrets | **5** | source trace | Native provenance is recorded and on-foot state uses object-free decoding. The exported game mounts a replace-capable resource pack without first checking its identity. The archive cannot establish secret hygiene of all shipped binaries. `native/README.md:5`, `fps/v59/onesave/payload.gd:102`, `fps/v58/friend_pack.gd:50` |
| | **Total** | **96 / 190** | | **50.53 / 100** |

## 2. System scores

| System | /10 | Basis | Evidence and assessment |
|---|---:|---|---|
| Soldier sim | **6** | source trace | Staggered steps and native perception share a director. Fallback from stale answers can change the candidate set, and snapshot preparation still scales with every soldier. `fps/merge02/director.gd:954`, `fps/v66/brains/brains.gd:233`, `fps/merge02/brain.gd:259` |
| Soldier drawing and hits | **6** | source trace | Skinned models validate their skeletons. World geometry bounds the hit search and short rays use a grid. Long segments still visit every soldier before box rejection. `fps/v66/skinsoldier/skinsoldier.gd:160`, `fps/soldier_draw/soldier_hits.gd:49`, `fps/soldier_draw/soldier_hits.gd:127` |
| Flight and vehicles | **6** | source trace | One dispatcher separates plane and hover updates, and remote pilots avoid a competing local tick. A correction is sent unreliably and cleared before delivery is known. `fps/vehicles/flight_model.gd:43`, `fps/systems/demo.gd:649`, `fps/v67/vehnet/vehnet.gd:480` |
| Combat and waves | **6** | source trace | The host counts live and inbound troops before launch and owns loss checks. Pool ceilings and render-dependent heavy allocation constrain the configured ramp. `fps/v67/survival/surv.gd:489`, `fps/v67/survival/survend.gd:156`, `fps/v67/survival/surv.gd:554` |
| Networking | **5** | source trace | Prediction replays outstanding commands. Admission counts the host, and rejoin ownership depends on a display name. The default session falls one seat short. `fps/v67/net/world.gd:980`, `fps/v67/net/session.gd:397`, `fps/v67/net/world.gd:362` |
| Boot and export | **5** | source trace | Queued start and a warm-up checklist coordinate play. A timeout can lift the screen before completion, and the supplied headless smoke skips the actual drop-in. `fps/v67/net/session.gd:574`, `fps/v66/desert/desload.gd:74`, `_build/_logs/smoke_PLAY.txt:826` |
| World and UI | **5** | source trace | Terrain streaming prioritizes nearby tiles. The watch list misses remote walkers in the traced path. The open map sorts candidates and compares them against retained markers each update. `fps/v66/desert/terrain_collide.gd:107`, `fps/v66/desert/desert_game_node.gd:50`, `fps/v66/desert/tacmap3d.gd:940` |

## 3. Ten risks to the 26 December demo

Ranked by likely player impact. Each case names the conditions under which to look for failure.

### 1. The sixth friend is refused

**source trace** · The default six seats include the PC host. Extra ENet transport slots do not increase roster capacity.

**Failing case.** Start SURVIVAL_HOST with no inherited cap override. After five friends join, the next welcome request receives “game is full (6/6 players)”.

`data/v67/net.json:7`, `fps/v67/net/session.gd:116`, `fps/v67/net/session.gd:397`

### 2. The release check misses the required fight

**source trace** · Smoke can be green without a LAN game. The survival cap counts enemies and reserves room for heavies. It is not proof of 200 live soldiers across both teams.

**Failing case.** With 76 enemies alive, none aboard and a load of eight, even the full default cap of 80 holds the ship. A smoke ending at 16 soldiers and zero sessions still qualifies.

`data/v67/survival_waves.json:97`, `fps/v67/survival/surv.gd:489`, `_build/_logs/smoke_PLAY.txt:826`

### 3. A remote walker can lose the ground

**source trace** · The host streams collision around the local player and vehicles. Creating a remote infantry body does not add it to that watch list.

**Failing case.** Leave the host and vehicles at base. Walk a joiner beyond all retained tiles onto bare desert. The host can remove the floor under that body while the client still has ground.

`fps/v66/desert/desert_game_node.gd:50`, `fps/v67/net/world.gd:367`, `fps/v66/desert/terrain_collide.gd:100`

### 4. A new arrival can stay frozen

**source trace** · A remote starts frozen. The host discards each pending input until a short downward floor query succeeds, with no timed relocation in that loop.

**Failing case.** Join after the intro with the offset over a deep drop and no supporting surface within 20 m below the body. Repeated movement input cannot move it onto a safe tile.

`fps/v67/net/world.gd:373`, `fps/v67/net/world.gd:387`, `fps/v67/net/world.gd:508`

### 5. An old address can prevent automatic discovery

**source trace** · An address read from the shared file takes precedence over listening for a beacon. Early retries use the same target.

**Failing case.** Restart the host at a different address while a joiner still has a 10-minute-old mailbox entry. The joiner keeps trying the old endpoint despite the current host broadcasting.

`_build/SURVIVAL_JOIN.bat:175`, `fps/v67/net/boot.gd:66`, `fps/v67/net/session.gd:322`

### 6. A rejoin can restore the wrong player

**source trace** · Active names are made unique, but disconnected bodies are held by name alone. A fresh session with that name can receive the old position and health.

**Failing case.** Disconnect a player named Alex at low health. Before the 30-second grace period expires, a different Alex joins while the name is free. The host selects the held body.

`fps/v67/net/session.gd:365`, `fps/v67/net/world.gd:344`, `fps/v67/net/world.gd:419`

### 7. LAN diagnostics grow through the evening

**source trace** · The host stores view errors at nine timing offsets plus nominal and best values. The joiner retains received shot IDs. These collections lack the snapshot ring’s expiry.

**Failing case.** Keep six clients reporting six visible peers at 4 Hz for three hours. At full delivery that offers 1,555,200 rows before offset expansion. Later percentile reads copy and sort growing arrays.

`fps/v67/net/world.gd:824`, `fps/v67/net/world.gd:1009`, `fps/v67/net/world.gd:1251`

### 8. A remote pose can remain one update behind

**source trace** · The client compares each decoded proxy against the acknowledged compression baseline. That baseline can differ from the last state it displayed.

**Failing case.** A stationary remote turns from A to B and back to A before the host receives a new acknowledgement. Both updates use base A. B is displayed, then A is skipped, leaving B until another change or refresh.

`fps/v67/net/codec.gd:195`, `fps/v67/net/world.gd:931`, `fps/v67/net/client_world.gd:204`

### 9. A lost correction leaves a driver out of sync

**source trace** · Ordinary snapshots omit the driver’s own vehicle. A correction flag is removed before the unreliable send and can be suppressed during the correction window.

**Failing case.** Lose the first correction after a rejected drive update. The driver remains at the predicted pose until a later correction reaches it, which can produce a delayed jump.

`fps/v67/vehnet/vehnet.gd:460`, `fps/v67/vehnet/vehnet.gd:480`, `fps/v67/vehnet/vehnet.gd:709`

### 10. The safe launcher cannot isolate a worker fault

**source trace** · The safe batch sets the brain-thread flag off. The runtime enables brains unconditionally and creates the pool when the class exists.

**Failing case.** Use PLAY_SAFE after a suspected worker-related failure with the native library present. Both launch paths still start the pool, so a second failure cannot rule out the worker path.

`_build/PLAY_SAFE.bat:256`, `fps/v66/brains/brains.gd:53`, `fps/v66/brains/brains.gd:76`

## 4. Change since CRV-01

**85 → 96 out of 190** · **44.74 → 50.53 out of 100** · **+5.79 percentage points**

CRV-01 reviewed V69 on 11 December with `gpt-6.2-astra` at xhigh. CRV-02 used `gpt-6.3-astra` at high. The brief disclosed the prior total. I opened the previous score breakdown and the 138-commit change list only after sealing this review. These are two judgments against the same rubric. Differences in weighting can move scores as well as changes to the code, especially for craft and dead code.

| # | Area | CRV-01 | CRV-02 | Δ | Explanation and frozen evidence · source trace |
|---:|---|---:|---:|---:|---|
| 1 | Architecture | 4 | 6 | **+2** | A shared vehicle registry and separate plane and hover steps reduce competing owners. The demo root still coordinates several systems. `fps/systems/demo.gd:315`, `fps/vehicles/flight_model.gd:52`, `fps/vehicles/flight_model.gd:74` |
| 2 | Code craft | 5 | 4 | **-1** | The new shot batch couples producer and consumer through numeric tuple positions. This extra maintenance cost outweighs the clearer reader helpers in my assessment. `fps/v67/net/world.gd:1136`, `fps/v67/net/world.gd:1156`, `fps/v67/net/world.gd:1168` |
| 3 | Calls (how code is called, hot paths) | 3 | 5 | **+2** | The enemy cache now reuses a team list within a tick, and the worker pool gets a shared snapshot instead of rebuilding every nearest list in script. `fps/merge02/director.gd:458`, `fps/v66/brains/brains.gd:147` |
| 4 | Tuning in data | 7 | 7 | **0** | Wave data remains editable. Two ten-unit pools still limit a requested maximum of forty each. `data/v67/survival_waves.json:311`, `data/v67/survival_waves.json:332`, `fps/v67/survival/surv.gd:572` |
| 5 | Built for the full game (scale) | 3 | 4 | **+1** | V69 allowed four guests. The new default allows five and provides an override. The roster still needs another seat for the brief. `data/v67/net.json:7`, `fps/v67/net/session.gd:92`, `fps/v67/net/session.gd:397` |
| 6 | Performance engineering | 5 | 6 | **+1** | Cached terrain shapes, a spare-tile budget and a short-ray grid remove repeated work. The gain is architectural, with no target-load frame-rate claim. `fps/v66/desert/terrain_collide.gd:86`, `fps/v66/desert/terrain_collide.gd:173`, `fps/soldier_draw/soldier_hits.gd:129` |
| 7 | Memory | 4 | 4 | **0** | Pooling helps, but host timing samples and received shot IDs still accumulate. `fps/v67/net/world.gd:824`, `fps/v67/net/world.gd:1251` |
| 8 | Threading | 6 | 6 | **0** | The pool is active and has shutdown handling. Three workers and main-thread packing still limit the score. `fps/v66/brains/brains.gd:76`, `fps/v66/brains/brains.gd:312`, `fps/v66/brains/brains.gd:109` |
| 9 | Correctness | 4 | 5 | **+1** | The launcher now uses a machine name and the host disambiguates active names. A disconnected player’s name can still be reused. `_build/SURVIVAL_JOIN.bat:166`, `fps/v67/net/session.gd:404`, `fps/v67/net/world.gd:362` |
| 10 | Determinism | 5 | 4 | **-1** | Worker answers now affect normal play. Their freshness depends on completion time, while the soldier reference test enables lockstep. The timing-dependent governor already existed. `fps/v66/brains/brains.gd:153`, `fps/v66/brains/brains.gd:233`, `tests/golden/run_golden.py:35` |
| 11 | Networking | 4 | 5 | **+1** | With no address the joiner can discover the host immediately. Bounded batches replace the default one-message-per-shot path. `fps/v67/net/boot.gd:69`, `fps/v67/net/beacon.gd:96`, `fps/v67/net/world.gd:1164` |
| 12 | Save safety | 4 | 5 | **+1** | Settings now stage and rename the file, preserving a surviving destination on rename failure. The caller still discards the error. `fps/systems/safe_cfg.gd:11`, `fps/systems/safe_cfg.gd:19`, `fps/systems/demo.gd:733` |
| 13 | Measuring | 7 | 7 | **0** | Boot timings expand good instrumentation. Unbounded network samples make long-session reporting progressively more expensive. `fps/v69/loadledger/ledger.gd:20`, `fps/v67/net/world.gd:196` |
| 14 | Logging | 4 | 5 | **+1** | The load ledger identifies the stage before each long frame, and stalls now record role and remote count. A complete per-peer crash record remains unproven. `fps/v69/loadledger/ledger.gd:32`, `fps/v67/net/world.gd:253` |
| 15 | Testing | 6 | 6 | **0** | Golden checks catch invalid exits and use mutations. The hold test defaults to six and the supplied smoke omits LAN play. `tests/golden/run_golden.py:184`, `tests/v69lan/six_hold.gd:66`, `_build/_logs/smoke_PLAY.txt:826` |
| 16 | Dead code | 4 | 3 | **-1** | Many switches were retired. The safe launcher still promises an inactive worker setting, and the boost reset writes a cache that the constant branch bypasses. I penalized these misleading controls. `_build/PLAY_SAFE.bat:256`, `fps/v69/boost/boost.gd:42`, `fps/v69/boost/boost.gd:64` |
| 17 | Build and upkeep | 3 | 5 | **+2** | Native sources, a recorded toolchain and a passing three-library load probe address V69’s loader uncertainty. Two rule checks still fail. `native/README.md:5`, `_build/_logs/rules_native_probe.txt:6`, `_build/BUILD_RESULT.json:4165` |
| 18 | Net/cheat safety | 3 | 4 | **+1** | The checked reader validates counts against the bytes left, and the client drops incomplete snapshot bodies. Game-state authority remains incomplete. `fps/v67/net/safe_buf.gd:48`, `fps/v67/net/world.gd:904` |
| 19 | Files and secrets | 4 | 5 | **+1** | The dependency commit and shipped DLL fingerprints improve provenance. The runtime pack mount still accepts an unverified local replacement. `native/README.md:5`, `_build/BUILD_RESULT.json:27`, `fps/v58/friend_pack.gd:50` |
| | **Total** | **85** | **96** | **+11** | Out of 190 |

### System changes

| System | CRV-01 | CRV-02 | Δ | Explanation and frozen evidence · source trace |
|---|---:|---:|---:|---|
| Soldier sim | 4 | 6 | **+2** | Shared enemy lists and worker results reduce duplicate perception work. The fast path also includes remote players in its candidates. `fps/merge02/director.gd:459`, `fps/merge02/brain.gd:259`, `fps/merge02/brain.gd:266` |
| Soldier drawing and hits | 4 | 6 | **+2** | World-first tests now use live box transforms and spatial candidates. The separate far-pose interpolation concern remains open. `fps/soldier_draw/soldier_hits.gd:41`, `fps/soldier_draw/soldier_hits.gd:166`, `fps/v66/floorwalk/floorwalk.gd:956` |
| Flight and vehicles | 5 | 6 | **+1** | Peer loss explicitly releases passenger and driver state. The flight dispatcher also separates movement modes. `fps/v67/net/world.gd:337`, `fps/v67/vehnet/vehnet.gd:343`, `fps/vehicles/flight_model.gd:73` |
| Combat and waves | 5 | 6 | **+1** | Host-side fortress events now carry shot kinds to the joiner’s presentation path. The pool mismatch remains. `fps/v68/survnet/survnet.gd:1397`, `fps/v68/survnet/survnet.gd:1557`, `fps/v69/fortweap/fortweap.gd:74` |
| Networking | 4 | 5 | **+1** | Beacon filtering, retries before start and unique active names improve joining. The default cap remains short. `fps/v67/net/beacon.gd:96`, `fps/v67/net/session.gd:322`, `fps/v67/net/session.gd:404` |
| Boot and export | 3 | 5 | **+2** | The native probe reports all three libraries loaded. The supplied PLAY and SAFE logs record 184.0 and 150.2 ms to create 24 pooled units, versus seconds in V69. These are stage observations on separate builds. `_build/_logs/rules_native_probe.txt:6`, `_build/_logs/smoke_PLAY.txt:784`, `_build/_logs/smoke_PLAY_SAFE.txt:783` |
| World and UI | 5 | 5 | **0** | Tile reuse helps, but remote ground coverage and marker comparison cost limit large-map confidence. `fps/v66/desert/terrain_collide.gd:173`, `fps/v66/desert/desert_game_node.gd:703`, `fps/v66/desert/tacmap3d.gd:940` |

## 5. What the supplied evidence establishes

- **source trace · Build status.** PLAY and PLAY_SAFE are green in the smoke stage. Both end at zero network sessions and 16 soldiers. The rules stage is red for watchdog and boot, with native checks green. The summary gives no failing launcher or switch name, so the specific cause of each red result is unresolved. `_build/BUILD_RESULT.json:4140`, `_build/BUILD_RESULT.json:4165`, `_build/_logs/smoke_PLAY_SAFE.txt:820`
- **source trace · Golden tests.** All six supplied test logs contain dump completion markers. The runner compares dumps separately. I found no final six-result judge output in the supplied G16 evidence. The soldier log also reports missing `npc60_grid` metadata before completion. I cannot establish six matching results or a gameplay divergence from those logs. `_build/golden_lane_g16/golden_soldier_trace_check_8432.txt:10`, `_build/golden_lane_g16/golden_soldier_trace_check_8432.txt:19`, `tests/golden/run_golden.py:245`
- **source trace · Long-range pose.** The new box query addresses physics-server lag. The earlier card alignment question remains open because the card follows the soldier while a far step can sample the previous hit pose at zero interpolation. Check a moving target across all far-step phases. `fps/v66/desert/drawbudget.gd:82`, `fps/merge02/director.gd:960`, `fps/v66/floorwalk/floorwalk.gd:955`
- **source trace · Bandwidth verdict.** The thin client can print FAIL and then exit zero. A release check relying solely on process status would miss that failure. `tests/v67net/net_thin_join.gd:95`, `tests/v67net/net_thin_join.gd:99`

**Recommended acceptance check.** Exercise the actual host and join launchers with all six guests. Verify seven controllable bodies and 200 simultaneous living soldiers counted across teams. Include a distant walker, a driver disconnect and a late join. Record host and client p95/p99 frame times, traffic per peer, correction counts and memory over three hours. Repeat the golden comparison and retain the judge output. These checks remain pending.

## Review record

- Frozen root — `C:\Users\costa\Project Reach - Installation 00\Experiments\crv02_main_ed0cec89`. File and line references are relative to this root. The external `tools/buildloop` copy counts as build tooling. The 2D game and retired prototypes count only for dead code and upkeep. Redactions and packaging omissions carry no penalty.
- Local delivery — `C:\Users\costa\Project Reach - Installation 00\Experiments\CRV-02-Astra\stage\Round 1`
- Requested drop — `C:\Users\costa\OneDrive\Project Reach\Astra Drops\CRV-02-Astra`
- Blind record — `C:\Users\costa\Project Reach - Installation 00\Experiments\CRV-02-Astra\blind\CRV-02-Astra_SCORES.json`
- SHA-256 of that record — `7c453bd2192197657d430f3a925345defd235defb0878f36b6de063828932a41`
- Comparison sources — `CRV-01-Astra/SCORES.json`, `CRV-01-Astra/REVIEW.md` and `CHANGES_SINCE_V69_ed0cec89.txt`. The published JSON uses CRV-01’s nested evidence layout and adds the requested seal, ten risks and comparison. All scores and rankings match the blind record.
