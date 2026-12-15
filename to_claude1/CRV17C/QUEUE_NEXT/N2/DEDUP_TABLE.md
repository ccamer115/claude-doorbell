# N2: CRV-05 findings de-dup (Astra + Gemini + Claude2 v7b rescore) vs owned work (cloud, 15 Dec)

Fiction: a video game. Read-only. No code changed.
Sources:
- Astra: CRV05/in/CRV-05_REVIEW.md (113/190, main 11273cdc).
- Gemini: CRV05/in/CRV-05-Gemini_REVIEW.md (77/190, same commit; old names mapped by RENAME_MAP).
- C2: Claude2's blind rescore on v7b, I2_RESCORE/RESCORE_v7b.md plus the A_/B_/C_/D_ area files (93/190).

Owners come from these sources:
- REFILL19-24 items (I1-I8, J1-J12, K1-K6, L1-L7, M1-M7, N1-N7).
- The CRV05* folders: CRV05/DEDUP, NEXT10(_BUILD), NEXT10B, the sub-folders, CRV05_R123, CRV05_R8R9, CRV05_GEMINI(+DEDUP, sub-folders) and CRV05_GEMINI_3_5.
- The K1, K2, J4, J5, J7 and M1 handbacks, and CRV03_FINDINGS_AND_FIXES.md.

"True at v7b" was checked on /root/w/v7r HEAD b41d8750:
- y = still true. n = fixed in v7b. unknown = not checked.
- "y (fix after v7b)" = an owner built the fix on v7b or later, so it is not yet in v7b.
- Line numbers are the reviewer's (11273cdc). Where I re-read the code, the v7b line follows "chk".

Areas use the rubric numbers: 1 Arch, 2 Craft, 3 Calls, 4 Tuning, 5 Full game, 6 Perf, 7 Memory, 8 Threading, 9 Correctness, 10 Determinism, 11 Net, 12 Save, 13 Measuring, 14 Logging, 15 Testing, 16 Dead code, 17 Build/upkeep, 18 Net/cheat, 19 Files/secrets.

## Table

| # | Finding (one line) | Reviewer(s) | Area | Evidence path:line | Owner | True at v7b |
|--:|:--|:--|:--|:--|:--|:--|
| F01 | Host binds one adapter by prefix rank; joins (and discovery vs play) can miss the host | Astra R1 | 11, 18 | fps/v67/net/session.gd:110, fps/v70/lanbind/lanbind.gd:67, fps/v67/net/joincode.gd:94, fps/v67/net/boot.gd:56,75 | CRV05_R123 (lanpick_v70) | n (lanpick in v7b) |
| F02 | lanpick's bind_all makes ENet listen on every card again; docs still say one-card bind | C2 | 11, 18 | fps/v70/lanpick/lanpick.gd:101-102, fps/v70/lanbind/lanbind.gd:60-65 | J3 | y |
| F03 | Discovery beacon (joiner) listens on all interfaces; beacons accepted without source check | Astra, Gemini | 18 | fps/v67/net/beacon.gd:71,109-140 | NONE (beaconpick_v70, CRV03 #16, only picks among this build's beacons) | y (chk beacon.gd:71 `udp.bind(port,"*")`) |
| F04 | A full lobby escapes the 140 population check (early return on the ground rule) | Astra R2 | 5, 9 | fps/v70/survadmit/survadmit.gd:63, data/v70/survadmit.json:7 | CRV05_R123 (survceil_v70) | n (chk survadmit.gd:65) |
| F05 | wavesane player matrix stops at 4 players; budget warnings / pool shortfall can exit 0 | Astra | 15 | tests/v70wavesane/wavesane.gd:172,200,442 | NONE (R123 tested 144>140 in tests/v70crv05, not in wavesane) | y (chk wavesane.gd:200 `[1, 2, 3, 4]`) |
| F06 | Joiner loses a jump: receive trims to 12 before inputkeep's carry | Astra R3 | 9, 11 | fps/v67/net/world.gd:904, fps/v70/inputflood/inputflood.gd:61 | CRV05_R123 (rxkeep_v70) | n |
| F07 | Older vehicle update applies flags before the stale-stamp check (hides a live vehicle) | Astra R4 | 9, 11 | fps/v67/vehnet/vehnet.gd:1164,1181 | CRV05/C2_RISK4_RISK5 (vehstale_v70) | n |
| F08 | Brain answers: a 16 ms wait, then an older set is eaten; a queued snapshot can be replaced | Astra R5, Gemini 10 | 10, 8 | fps/v66/brains/brains.gd:80-84, native/reach_soldier/src/brain_core.cpp:49 | CRV05/C2_RISK4_RISK5 (brainmiss_v70) | n for the 16 ms wait and the stale take (chk brains.json brainmiss_v70 true) |
| F09 | Brain miss is still a 3 ms wall-clock timeout (the decisions depend on CPU load) | C2 | 10, 8 | fps/v66/brains/brains.gd:79-92 | J9 | y |
| F10 | Load screen lifts on a stall with warm-up outstanding; world treats it as loaded (incl. CRV03 #17) | Astra R6 | 9 | fps/v66/desert/desload.gd:82-99, fps/v67/net/world.gd:319 | CRV05/R6_LOADFINISH (loadfinish_v70) | n (the 90 s bg cap then starts anyway, by design + logged) |
| F11 | Endless heavy wave size follows host frame time / draws | Astra R7 | 10 | fps/v67/survival/surv.gd:612,627 | CRV05/R7_WAVEBUDGET (wavebudget_v70, Costa OK) | n |
| F12 | Wave preset is picked from the CPU name string (same seed, different wave by hardware) | C2 | 10 | fps/v67/survival/surv.gd:944-952, fps/v70/wavebudget/wavebudget.gd:46-50 | J9 | y (chk surv.gd:948 get_processor_name) |
| F13 | Endless want outgrows the 10-unit pools | Astra R8 | 5, 9 | fps/v67/survival/surv.gd:291,615 | CRV05_R8R9 (poolclamp_v70) | n |
| F14 | Clustered bomb impacts defeat the FX throttle (counts releases) | Astra R9 | 9 | fps/v67/survival/surv.gd:798,814 | CRV05_R8R9 (bombfx_v70) | n |
| F15 | Replay control hashes the seed head, so it can pass on metadata | Astra R10 | 15, 10 | tests/v70replay/replay_gauge.py:49,88, replay_rec.gd:109 | replayctl_v70 (CRV05 risk 10; in v7b) | n (chk replay_gauge.py:41-44 skips head) |
| F16 | No per-run seed; module RNGs use constant seeds | C2 | 10 | fps/merge02/director.gd:173, fps/v58/vehicle_v58.gd:176, fps/v67/dropin/dropin.gd:114, fps/v70/fps3drec/fps3drec.gd:15-17 | J9 | y |
| F17 | God loops: demo._physics_process and director.step coordinate everything through per-version hooks; sim state lives in scene nodes; desert boots the hangar then suppresses it; AI branches over ~15 version hooks | Astra, Gemini, C2 | 1, 2 | fps/merge02/director.gd:906-1027 (Astra :943), fps/systems/demo.gd:610-673,107,184, fps/merge02/brain_base.gd:225-275, fps/v70/nospirit/nospirit.gd:26-46 | NONE (K3 may take one cheap move; not claimed) | y |
| F18 | Net "single door" bypassed: game code reaches `load(boot.gd).world` directly | C2 | 1 | fps/combat/damage.gd:141,178, fps/v67/survival/surv.gd:473, fps/v67/gear/gearnet.gd:210, fps/v58/req/req.gd:472 | NONE | y (chk 14 files outside fps/v67/net) |
| F19 | ~3,700 string load() calls; per-tick load()/getenv in host, vehicle and frame loops | C2, Gemini | 1, 3, 6 | fps/systems/demo.gd:784,798, fps/v67/vehnet/vehnet.gd:410-415,476,506,524, fps/v67/net/world.gd:556,566,571 | J11 (PerfLoad + lint) | y (chk world.gd:556 getenv, :566 load in per-joiner loop) |
| F20 | 195 copies of the switch reader; folded `if true:` / `bool(true)` dead branches | C2 | 2, 16 | fps/v70/holdwalk/holdwalk.gd:23-35, fps/merge02/brain_act.gd:189, fps/merge02/director.gd:866, fps/v66/cpp/cpp.gd:292 | J6 | y |
| F21 | Monolith files and long handlers: world.gd receive dispatcher, _host_tick (93 lines), _capture (nid block duplicated); survnet, vehnet and vehicle_v58 each about 1.7k lines | Astra, Gemini, C2 | 2 | fps/v67/net/world.gd:550,860,1127,554-646,699-779 (dup 716-722 / 735-740), fps/v68/survnet/survnet.gd, fps/v67/vehnet/vehnet.gd | NONE (NEXT10 "Later" list, unowned) | y |
| F22 | vehicle_v58 tick mixes role, movement and firing | Astra | 2 | fps/v58/vehicle_v58.gd:546 | CRV05/G5_NEXT10B_TOP3 (split) | n |
| F23 | brain.gd mixes crew policy (seat, boarding) with combat behaviour | Astra | 2 | fps/merge02/brain.gd:15,153 | NONE (NEXT10B #6 "later") | y |
| F24 | tacmap3d does classification, scene scan and drawing in one class | Astra | 2 | fps/v66/desert/tacmap3d.gd:695,810 | NONE (NEXT10B #7 "later") | y |
| F25 | surv._cycle mixes quota, governor, stats and log; the wave coordinator also drives warning UI and aircraft | Astra | 2, 1 | fps/v67/survival/surv.gd:604,383 | NONE (NEXT10B #10 "after #7/#8", unowned) | y |
| F26 | Rifle keeps two fire paths (fire / _fire_v58) | Gemini | 2, 16 | fps/weapons/rifle.gd:236-278,477-557 | NONE | y (chk rifle.gd:236,477) |
| F27 | Chained comparison bug: `g.get("desert_v66") == from.y - h < reach` (bool == float < float) | Gemini | 9, 2 | fps/actors/dropship/controller.gd:755 (chk :757) | NONE | y (chk) |
| F28 | Static var as a hidden argument (Motion.slide_scale_v59 set around sim_step); untyped dict records / about 16 % untyped params | C2, Gemini | 2 | fps/merge02/soldier.gd:452-458, fps/merge021/motion_sim.gd:68-73 | NONE | y (chk soldier.gd:453-457) |
| F29 | Impossible crawl branch right after its assignment | Astra | 16, 2 | fps/vehicles/flight_plane.gd:33-34 | CRV05/NEXT10_BUILD #1 (Costa-OK delete) | n |
| F30 | Permanent-true gates early_on / stall_on / brains on() | Astra | 16 | fps/v67/net/session.gd:309,341, fps/v66/brains/brains.gd:54 | CRV05/NEXT10_BUILD #2 (Costa-OK delete) | n |
| F31 | flight_plane stacks velocity overrides (Gemini: 8, old_post undoes the BFJetStall result) | Gemini | 1, 2, 10 | fps/vehicles/flight_plane.gd:172-194 | NONE | unknown (5 per-mode assigns seen; the undo claim not traced) |
| F32 | The native store is a mirror: 5 Variant calls per soldier per tick back into nodes; a new seen dict per tick; ClassDB check per call; aim kernel crossing per soldier; per-soldier GDScript tick | Astra, Gemini, C2 | 3, 5, 7 | native/reach_soldier/src/soldier_store.cpp:230-247, fps/v66/cpp/cpp.gd:210,220-266, fps/merge02/brain_act.gd:330-338, fps/merge02/director.gd:956-982 | NONE | y (chk 5 call/get in 228-248) |
| F33 | Vehicle snapshot repeats lookups per peer x vehicle | Astra | 3, 5 | fps/v67/vehnet/vehnet.gd:399,472,482 | CRV05/NEXT10_BUILD (vrowsonce_v70) | n (row part) |
| F34 | Per-call string cache keys (enemies_of "%s\|%d\|%d\|%d", vehnet "%d\|%d") | C2 | 3, 6 | fps/merge02/director.gd:460, fps/v67/vehnet/vehnet.gd:494-499 | J11 (integer keys) | y |
| F35 | Other AI hot-path churn: allies_of new Array per call; _shot_exclusions + ray params per bolt per tick; soldier_cost frustum work thrown away under clock30; CrowdV66 get_node per soldier per frame; AA seat get_nodes_in_group per tick; hitrig pose key rebuilt | C2, Gemini, Astra | 3, 6 | fps/merge02/director.gd:486-491,519-526,686-709, fps/v61/perf/soldier_cost.gd:57, fps/merge02/soldier.gd:442-446,518, fps/v66/crowd/crowd.gd:36, fps/v66/elephantaa/seat.gd:252, fps/v63/determ/hitrig.gd:125 | NONE | y (chk director.gd:486, :521, seat.gd:252, soldier.gd:518) |
| F36 | O(n) pop_front / slice rings on hot paths: vehnet history 400, effects stamp 1,100, surv frame samples, recorder ring slice per line | C2, Gemini | 3, 6, 14 | fps/v67/vehnet/vehnet.gd:455-456, fps/systems/effects.gd:229-232, fps/v67/survival/surv.gd:336-343, client/diagnostics/recorder.gd:277,292 | NONE | y (chk all four) |
| F37 | effects.render_frame makes 2 RenderingServer calls per particle; b8rest stats the manifest file per effect; _live_count linear scan | C2 | 6 | fps/systems/effects.gd:476-505, fps/v58/b8rest_v58.gd:57,70-75 | NONE (09_LONGRUN pools carriers, not these) | y (chk b8rest_v58.gd:57) |
| F38 | NPC bolts / tracers / impacts / FX unpooled; new mesh + material per bolt | Gemini, C2 | 6, 7 | fps/merge02/director.gd:640-678, fps/v58/b8rest_v58.gd:130-145, fps/v60/shots/hitfx.gd:51-92 | J11 + CRV05_GEMINI/09_LONGRUN | y (fix after v7b) |
| F39 | Soldier nodes are not pooled across waves (create / queue_free per death) | Gemini | 7 | fps/merge02/director.gd:287-288,1006-1011 | NONE | unknown |
| F40 | HUD rebuilds Dictionary trees every frame; fps/ui/hud.gd keeps 2D galaxy refs | Gemini | 7, 6 | fps/v67/hudimp/hudimp.gd:94,176-297, fps/v64/feel/feel_hud.gd:189,335, fps/ui/hud.gd:238-329 | NONE | unknown |
| F41 | marker_rows grows without bound | Gemini | 7 | fps/v64/feel/feel_hud.gd:24,356 | CRV05_GEMINI/09_LONGRUN | y (fix after v7b; chk feel_hud.gd:356) |
| F42 | Brain pool: each worker rebuilds squad/grid maps; take() copies done_ under the lock; unused idx map + 5 containers per soldier; 3 workers hard-coded | Astra, Gemini, C2 | 8, 7, 6 | native/reach_soldier/src/brain_core.cpp:63-71,121-141,161-188, fps/v66/brains/brains.gd:118, data/v66/brains.json:11 | NONE | y (per C2 on v7b; not re-read) |
| F43 | O(N^2) near-enemy scan per active soldier | Astra, Gemini | 5, 6 | native/reach_soldier/src/brain_core.cpp:123-140 | CRV05/G5_NEXT10B_TOP3 (brainscan_v70; Windows DLL owed) | n (source) |
| F44 | Host captures every soldier for every peer; no interest/relevance; ~1 MB/s host outbound at 200 soldiers | Astra, Gemini, C2 | 5, 6, 11 | fps/v67/net/world.gd:699-835 (Astra :707), fps/v70/snapchunk/snapchunk.gd:166-246 | M7 (NB4_NETINTEREST closed "measured, no win") | y |
| F45 | Dispersed players widen the desfar near set | Astra | 5 | fps/v66/desert/desfar.gd:52, fps/v66/crowd/crowd.gd:343 | CRV05/NB5_NEARBUDGET | n |
| F46 | Script, physics, crowd skin and soldier-hit work all run serially on the main thread (0 WorkerThreadPool in fps/) | Astra, Gemini | 8 | fps/merge02/director.gd:958,966, fps/v66/crowd/crowd.gd:325, fps/soldier_draw/soldier_hits.gd:151-265 | NONE | y |
| F47 | CPU skinning in GDScript; ReachPose / ReachCapsules (33 % of native) have 0 callers | Gemini | 6, 16 | fps/v66/crowd/crowd.gd:251-307, native/reach_soldier/src/pose.cpp, capsules.cpp | CRV03 #6c (kept by design, expiry v73; CV04 D) | y |
| F48 | 200 live soldiers not reached (cap 80 / 140); rigid parts per near soldier (units_skin_v66 false); double draw past 300 m | Gemini, Astra, C2 | 5, 6 | data/v67/survival_waves.json:97, data/v70/survadmit.json:7-8, data/v66/skinfold.json:5, fps/v66/desert/drawbudget.gd:55-83 | I1 (budget-aware cap) + L5 (200 timing) + PC row C20 | y (chk skinfold.json:5 false) |
| F49 | Terrain boot does S3TC compression of 4096 px and 1,088 meshes on the main thread; the LOD update walks every tile | Gemini, Astra | 6 | fps/v66/desert/terrain_view.gd:40-73,144-147,238 | NONE (NEXT10 "Later") | unknown |
| F50 | Shader cache disabled; gl_compatibility renderer on a PC host | C2 | 6 | project.godot:43,46 | NONE | y (chk) |
| F51 | Tactical map gathers every soldier even while closed | Astra | 3, 6 | fps/v66/desert/tacmap3d.gd:829 | NONE (tactick fixed only the clock) | y (by design: contacts book) |
| F52 | Tactical map contacts and orders step on the render clock | Astra | 10 | fps/v66/desert/tacmap3d.gd:849-855 | CRV05/G8_TACTICK (+ G5 contacttick) | n |
| F53 | Survival bomb burst walks the whole soldier list; per-visual transforms; wheel visuals updated one by one | Astra | 3, 6 | fps/v67/survival/surv.gd:823,838, fps/v58/vehicle_v58.gd:1011 | NONE | unknown |
| F54 | Vehicle send cache keeps departed peers' rows | Astra | 7 | fps/v67/vehnet/vehnet.gd:67,400,486 | CRV05/NEXT10_BUILD (vmapforget_v70) | n |
| F55 | Per-peer forget() never called (netauth2, hitbudget, inputflood, chatrate, joinhit, survnet shot_q); budgets refill on rejoin | C2 | 9, 18, 7 | fps/v67/net/session.gd:347 | J1 | y |
| F56 | GROWCAP: caps are guesses and trim copies the array; pruning paced by the wall clock; strike events and flyin log uncapped; 674 static containers | C2 | 7 | fps/v70/growcap/growcap.gd:40-64, fps/v69/strike/node.gd:41, fps/v69/flyin/flyin.gd:91-92 | NONE | y (per C2) |
| F57 | 3-hour stability unproven; no memory ceiling for loaded assets | Astra, Gemini | 7 | fps/v66/preload/preload.gd:256, tests/v70pairsoak/ps_soak.gd:10 | M5 (soak) + CRV05_GEMINI/09_LONGRUN | y |
| F58 | Mixed threaded and plain loads of the same paths (the documented crash class) | C2 | 8, 9 | fps/v59/instantdrop/bgload.gd:3, fps/v66/preload/preload.gd:185,247-249, fps/v67/firstshot/firstshot.gd:239-265, fps/v70/loadgate2/loadgate2.gd:54,72, fps/v70/perfload/perfload.gd:33-38 | NONE | y (per C2) |
| F59 | Packet pump drains every packet in one frame; orders apply until the queue is empty | Astra, C2 | 8, 11 | fps/v67/net/session.gd:220-232, fps/v67/net/world.gd:625 | NONE | y (per C2) |
| F60 | Preload request failures count as finished | Astra | 9 | fps/v66/preload/preload.gd:249 | CRV05/NEXT10_BUILD (preloadfail_v70) | n |
| F61 | Command budget funded by wall time | Astra | 10 | fps/v70/cmdbudget/cmdbudget.gd:57 | CRV05/NEXT10_BUILD (cmdtick_v70) | n |
| F62 | Client host-clock estimate follows arrivals (RTT spikes ratchet it) | Astra | 10 | fps/v67/net/world.gd:1064 | CRV05/G9_NETCLOCK | n |
| F63 | Host extrapolates joiner vehicles by wall-clock arrival age | Astra | 10 | fps/v67/vehnet/vehnet.gd:418 | CRV05/G8_VEHEXTRAP | n |
| F64 | Flight contact handling depends on engine contact order | Astra | 10 | fps/vehicles/flight_plane.gd:210 | CRV05/NB8_FLIGHTRAYS | n |
| F65 | Rider hit rig copies the drawn pose in _process | Astra | 10 | fps/merge02/soldier.gd:507-513 | CRV05/NEXT10_BUILD (riderhitphys_v70) | n |
| F66 | Far hits track current poses | Astra | 10 | fps/v66/floorwalk/floorwalk.gd:906 | checked by G8_TACTICK: not a bug | n |
| F67 | Craft guns step and land rounds in _process(dt) | Gemini | 10 | fps/v66/l2feel/craftguns.gd:172-195, fps/v66/vulghost/vulguns.gd:449-482 | CRV05_GEMINI/09_FIXEDGUN | y (fix after v7b) |
| F68 | Joiner hit boxes: hitrig off for proxies, poses frozen past 60 m | Gemini | 9, 10, 11 | fps/merge02/soldier.gd:184,520-528 | CRV05_GEMINI/I7_PROXYRIG | y (fix after v7b) |
| F69 | Step caps drop sim time on slow frames (sim clock drifts from wall time) | C2 | 10 | fps/v66/spawnhitch/spawnhitch.gd:110, fps/v61/perf/soldier_cost.gd:113-127, fps/v66/desert/desert_game_node.gd:123-124 | NONE | y (per C2) |
| F70 | Ground vehicles take only 1 human | Gemini 1 | 9, 11 | fps/v67/vehnet/vehnet.gd:543,558, fps/v58/hog_v58.gd:22-26 | CRV05_GEMINI G1 crewseat_v70 (+ PAIRS lan_pick fix) | n (crewseat in v7b; the PAIRS lan_pick part comes after it) |
| F71 | Pilot exit or drop mid-flight: craft falls with LAN riders trapped; wrecks spare riders | Gemini 2 | 9 | fps/v67/vehnet/vehnet.gd:655, fps/v66/l2feel/settle.gd:137-167, fps/v66/crash/mgr.gd:580 | CRV05_GEMINI G2 pilotlost_v70 | n |
| F72 | Dragonfly bombs pass through roofs and bridges | Gemini 3 | 9 | fps/v67/survival/surv.gd:806-815 | CRV05_GEMINI_3_5 (bombroof_v70) | n |
| F73 | Splash starved by 64 world colliders | Gemini 5 | 9 | fps/soldier_draw/soldier_hits.gd:248-251 | CRV05_GEMINI_3_5 (splashstarve_v70) | n |
| F74 | Joiners missing from the brain pool; Marine friendly fire on joiners; enemy AI blind to seated joiners | Gemini 6 | 9, 11 | fps/v66/brains/brains.gd:247-255, fps/merge02/director.gd:519-526, fps/merge02/brain_base.gd:251-255 | CRV05_GEMINI/I6_JOINERAI (Wraith credit: not a bug) | y (fix after v7b; chk director.gd:524 excludes only the host) |
| F75 | Alt-Tab / popup soft-locks host_hold with no menu | Gemini 8 | 9 | fps/systems/demo.gd:290-305 | CRV05_GEMINI G8 focusmenu_v70 | n |
| F76 | C++ UB / OOB: reach_pairs `cx << 32` on negatives, negative-tick ring write, kernel NaN cast | Gemini 10 | 9 | native/reach_ai/src/reach_pairs.cpp:62,67, native/reach_soldier/src/soldier_store.cpp:170-172, soldier_kernels.cpp:139-146 | CRV05_GEMINI/I10_CRASHTRAIL | y (fix after v7b) |
| F77 | No native crash handler; relaunch wipes heartbeat.log; "nosha" build id; only one .prev kept | Gemini 10, Astra, C2 | 14 | client/diagnostics/recorder.gd:146-150, fps/v70/fps3drec/fps3drec.gd:120,205 | CRV05/NEXT10_BUILD (logkeep_v70) + CRV05_GEMINI/I10_CRASHTRAIL | partly (logkeep in v7b; minidump, died-run copies and the build stamp come after it) |
| F78 | Freed-body order: typed assignment before is_instance_valid; _rejoin uses the held body unchecked; r.body is used unguarded in the hit paths | C2 | 9 | fps/v67/net/world.gd:561-562,470-487,1538,1566,1616 | NONE | y (chk world.gd:562-563, :475-490, :1566) |
| F79 | Switch readers fail OPEN on a missing or corrupt JSON; env read per packet | C2 | 9, 18 | fps/v70/netred2/netred2.gd:28-41 (203 readers) | J2 | y |
| F80 | Player net ids count 2..99 and are never reused, so fresh joins can reach the entity range at 100 | Gemini | 9, 5 | fps/v67/net/world.gd:78-79,400-401 | NONE | y (chk; conditional on about 98 fresh joins, e.g. a churn soak) |
| F81 | Live-enemy stale bypass (+20 over cap) | Gemini | 5 | fps/v67/survival/surv.gd:420-440 | by design (crv17c_f1_stalecap; cap + stale_max) / I1 cap | y (intended) |
| F82 | Runtime controls can silently ground ships or stop cycles | Astra | 16, 9 | fps/v67/survival/surv.gd:543,596 | CRV05/NEXT10_BUILD (survctl_v70) | n |
| F83 | Survival cap code fallback 60 vs data 80 | C2 | 4 | fps/v67/survival/surv.gd:224 | J8 | y |
| F84 | terrain_skin shader has no groundstamp uniforms (stamp cut-outs lost on the skin path) | Gemini | 9 (World) | fps/v66/desert/terrain_skin.gdshader:1-50 vs fps/v66/desert/terrain.gdshader:29-32 | NONE | y (chk: no stamp_* in skin shader; visual effect unverified) |
| F85 | Save hardening: no .tmp recovery; loaded values not type-checked; every slider move rewrites the file; display cfg atomic only via a switch; writers ignore return codes; navbake .bin and ship_pilot cache written in place; settingsmerge wipes a corrupt cfg; save_file rolls before rename | Astra, Gemini, C2 | 12 | fps/systems/safe_cfg.gd:95-113, fps/systems/demo.gd:705-738, fps/v70/heldtoken/heldtoken.gd:50, client/hud/settings.gd:97, fps/v67/navbake/navbake.gd:106-113, fps/v67/survival/ship_pilot.gd:150, fps/v70/settingsmerge/settingsmerge.gd:36, sim/save/save_file.gd:163-164, fps/v70/crv/cfg11.gd | NONE | y (chk heldtoken.gd:50 return ignored, ship_pilot.gd:150 direct WRITE) |
| F86 | No automatic rejoin after START; body held only 30 s | C2 | 11 | fps/v67/net/session.gd:345-357 | J12 | y |
| F87 | Refused links keep their slot; no HELLO deadline (120 s pre-HELLO window, 9 slots) | C2, Gemini | 11, 18 | fps/v67/net/session.gd:113,289,466-482 | J3 | y (chk only the lanbind refusal disconnects) |
| F88 | Net mode reachable only by env; no in-game Host/Join; menu launcher env (136 vars) drifts from SURVIVAL_JOIN.bat (211) | C2, Gemini | 11, 17 | fps/v67/net/loader.gd:15-17, client/front_door/tests_menu.gd:247-287, tools/buildloop/bats_lan/SURVIVAL_JOIN.bat | NONE | y (per C2) |
| F89 | Protocol identity does not identify the build (a mixed-build LAN is not refused) | Astra | 17, 11 | fps/v67/net/session.gd:34 | NONE (L4 stamps the version for the menu and log, not HELLO) | unknown |
| F90 | Host adopts bounded client vehicle poses (driver-authoritative drive) | Astra | 18 | fps/v67/vehnet/vehnet.gd:915-967 | NONE (LAN trust model; drive checks exist) | y |
| F91 | Damage starts from client reports; replay key is joiner-chosen seq\|ms | Astra, C2 | 18 | fps/v67/net/world.gd:1507-1514, fps/v70/ff3mfix/ff3mfix.gd:66-80 | J1 | y |
| F92 | Blast and air-hit claims (T_VBOOM / T_VHIT / OP_AIRHIT) have no line-of-sight or weapon check (600 m reach) | Gemini | 18 | fps/v67/vehnet/vehnet.gd:1501-1598, fps/v68/survnet/survnet.gd:1254-1313 | NONE (netauth2 vboom_pay caps only the damage) | y (chk vehnet.gd:1522 reach, :1596-1598 cap+bucket, no ray) |
| F93 | A claim with a future c.ms skips the rewind (live positions are used within 1.5 s) | Gemini | 18 | fps/v67/net/world.gd:1540-1547,1596 (chk :1562-1569,1612-1618, _host_pos_at :839) | NONE | y (chk) |
| F94 | Optional raw bundle mounts without an identity check | Astra | 19 | fps/v70/friendpack/friendpack.gd:70, data/v70/packsign.json:3 | packsign_v70 (CRV03 #10, HELD until a cut ships the .sha256) | y |
| F95 | No frame-ms p95/p99, hitch count, per-system ms or per-peer RTT; telemetry off; heartbeat carries RTS fields | C2, Gemini, Astra | 13 | fps/v66/desert/desert_game_node.gd:807-827, fps/merge02/director.gd:187, client/diagnostics/recorder.gd:248-253 | J10 | y (chk director.gd:187 tel.on=false) |
| F96 | No measured result at the full target load (7 seats, 200 soldiers, rendered host) | Astra, Gemini, C2 | 13, 15, 6 | tests/v70hostbench/hb.sh:17, tests/v70churn/ch_soak.sh:16 | L5 + K4 (PC rows) + PC row C20 + N4 | y |
| F97 | stallwatch.gd is never loaded | C2 | 13, 16 | fps/v66/desert/stallwatch.gd:1-8 | NONE | y (chk 0 refs) |
| F98 | No log levels (~680 bare prints double as gauge verdicts); crash_dump takes the writer's mutex; missing-node and decision context hard to rebuild after a crash | C2, Gemini, Astra | 14 | client/diagnostics/recorder.gd:273-297,369, native/reach_soldier/src/pose.cpp:430 | NONE | y (chk recorder.gd:273,297,369) |
| F99 | CI never runs goldens or six_hold; tier parser lets a summary line beat SCRIPT ERROR; tests preload deleted files | C2, Gemini | 15 | ci/v70_tier.py:17,56-61, tests/golden/run_golden.py:33-40, tests/v68/crushcover/lab_crushcover.gd:10 | J4 + K1 + K2 | y (fix after v7b) |
| F100 | Jump test bypasses the receive path | Astra | 15 | tests/v70inputkeep/g_inputkeep.gd:40 | CRV05_R123 (RK1 through the real _on_packet) | n |
| F101 | Flyhitch gauge covers only 3 frames; ~488 test files carry no FAIL string | Astra, C2 | 15 | tests/v70flyhitch/ri_flyhitch.gd:48-51 | NONE | unknown |
| F102 | No 7-player + 200-soldier endurance test; buildloop walk runner lives outside git | Gemini | 15 | tests/v70pairsoak/ps_soak.gd:10 | J4 (six_hold row, needs PC) + M5 + N4 | y |
| F103 | 1,027 switches, 984 always ON, 758 expired and the gate is still GREEN; *_CONTROL sabotage arms ship | C2, Gemini | 16, 17 | data/v70/swreg.json, fps/v70/riderlos/riderlos.gd:17,54 | J5 (+ K5, L1, M3 fold batches; lists for Costa) | y |
| F104 | Legacy RTS reachable from the main scene; ~220k lines of retired 2D code in the tree | Astra, Gemini, C2 | 16 | project.godot:14, client/app.tscn | J7 (demo preset excludes) + J5 lists | y |
| F105 | The dead-code gate scans only fps/v66-v70 | C2 | 16 | tools/v70/deadcode/deadcode.py:16 | NONE | y (chk) |
| F106 | 61 orphan .uid files | C2 | 16 | client/fx (14), tests/v58 (11) | NONE (list only, rule 14) | unknown |
| F107 | Committed .bak / .orig / .patch / .pyc files | Gemini, C2 | 16, 19 | (141 files at 11273cdc) | v7b stack (.bak/.orig gone) + J7 (.pyc list, .gitignore) | partly (.pyc y) |
| F108 | README / STATE / TELEMETRY stale; export preset says V58 | Astra, Gemini, C2 | 17 | README.md:19, STATE.md:1, docs/TELEMETRY.md:42, export_presets.cfg:12,35-39 | CRV05/NEXT10_BUILD #5 + J7 | partly |
| F109 | Native builds not reproducible: date-specific external godot-cpp path with no hash; NATIVE_STAMP vs DLL_SHA256 mismatch; reach_ai unstamped | Astra, Gemini, C2 | 17, 19 | native/reach_soldier/SConstruct:5-9, native/NATIVE_STAMP.json:15-18, bin/DLL_SHA256.txt:2-3, native/README.md:5-6 | NONE (I10 restamped only reach_soldier; "reach_ai not stamped") | y |
| F110 | Buildloop missing from git; external patchpck appends overlays onto old .pck files instead of clean exports | Astra, Gemini | 17 | tools/buildloop/ (only bats_lan/SURVIVAL_JOIN.bat), external reach_build.py / patchpck.py | NONE | y |
| F111 | PLAY_DESERT.bat stale (V64 text, hard-coded Downloads path) | Gemini, C2 | 17 | PLAY_DESERT.bat:1-78,29 | NONE (J7 lists only the V65 root bats) | y (per C2) |
| F112 | 915 of 1,027 swreg owners are the seeded default | C2 | 17 | data/v70/swreg.json | NONE (M1 shows the column, does not fix it) | y (per C2) |
| F113 | Shipping code reads 1,051 REACH_* env vars; the environment can flip any behaviour on a player PC | C2 | 17, 18 | fps/ client/ sim/ (grep REACH_) | NONE (J5 covers *_CONTROL arms only) | y (per C2) |
| F114 | ci/verify.sh is 12.5k lines of greps | Gemini, C2 | 17 | ci/verify.sh | NONE | y |
| F115 | Conflicting tuning sources: aircraft top speeds in 4 JSONs, hull HP in 2 | Gemini | 4, 17 | fps/data/tuning.json:35-68, data/v66/bfflight.json:15-95, data/v65/flyfeel/profiles.json, data/v69/boost.json, data/v66/crash.json vs data/v68/airbal.json | NONE | unknown |
| F116 | Hot-loop literals and inline defaults that shadow data; hard-coded desert roster; terrain LOD thresholds; survival nested tables only partly checked | Astra, Gemini, C2 | 4, 19 | fps/v67/net/world.gd:598-607, fps/v67/vehnet/vehnet.gd:455, fps/merge02/director.gd:1008,1012, fps/systems/demo.gd:631-632, fps/merge02/soldier.gd:410-411, fps/v66/desert/desert_map.gd:244-254, fps/v66/desert/terrain_view.gd:15, fps/weapons/rifle.gd:248,498, fps/soldier_draw/soldier_hits.gd:75-77, fps/merge02/brain.gd:18, fps/v63/determ/hitrig.gd:138, fps/v67/survival/surv.gd:74,90 | NONE (J8 takes only surv.gd:224) | y (chk world.gd:598-606 `12`/`4`, director.gd:1008/1012) |
| F117 | Personal user-profile paths in ~211 files (some exported); repo-root debris | Gemini, C2 | 19 | TEST_BUILD_README.md:1, tools/buildloop/bats_lan/SURVIVAL_JOIN.bat:225-227, data/deaths/stn01/cov_mega_yard.json:11, data/env03/catalogue.json:10 | J7 (lists + demo preset excludes) | y |
| F118 | 12-30 MB text blobs committed without LFS / .gitattributes | C2 | 19 | data/v62/kerel_floor/floor_kerel.json, assets/v68/pelmerge/pelican77_skin.tscn | NONE | y (per C2) |
| F119 | No full dependency / shipped-secret audit evidenced | Astra | 19 | data/v70/packsign.json:3 | J7 (C2 secrets scan clean; personal-path list) | partly |

## Counts (computed from the table by script)

Total distinct findings: **119**. Owned or closed: **68**. NONE: **51**.

Each row is counted once, under its first-named owner:

| Owner bucket | Rows |
|:--|--:|
| CRV05 folder (DEDUP top 10 builds, NEXT10_BUILD, G5_NEXT10B_TOP3, G8_TACTICK, G8_VEHEXTRAP, G9_NETCLOCK, NB5, NB8, R6_LOADFINISH, R7_WAVEBUDGET, C2_RISK4_RISK5) | 20 |
| CRV05_R123 | 4 |
| CRV05_R8R9 | 2 |
| CRV05_GEMINI (G1, G2, G8, 09_LONGRUN, 09_FIXEDGUN, I6_JOINERAI, I7_PROXYRIG, I10_CRASHTRAIL) | 11 |
| CRV05_GEMINI_3_5 | 2 |
| J items: J1 2, J2 1, J3 2, J4 2 (with K1/K2, M5/N4), J5 2, J6 1, J7 3, J8 1, J9 3, J10 1, J11 2, J12 1 | 21 |
| I / K / L / M / N items: I1 2, K4+L5+N4 1, M7 1 | 4 |
| Older or by design: replayctl_v70, CRV03 #6c, packsign_v70 (held), floorwalk not-a-bug | 4 |
| **NONE** | **51** |

Truth at v7b over all 119 rows:
- y: 74. That includes 9 that an owner fixed after v7b: F38, F41, F67, F68, F74, F76, F99, plus parts of F57 and F77.
- n: 32.
- partly: 4.
- unknown: 9.

Of the 51 NONE rows: 42 y, 9 unknown, 0 n.

## Notes
- Duplicates merged across reviewers:
  - God loops / scene-tree sim (Astra, Gemini and C2 all scored it).
  - The native mirror sync_nodes (all three).
  - Per-peer capture (all three).
  - The brain-pool internals (all three).
  - Save writers (all three).
  - Stale docs / V58 preset (all three).
  - The crash trail (all three).
  - Hot-loop literals (all three).
- Gemini "Wraith credits UNSC" was checked by I6 and is not a bug. Astra "far hits track current poses" was checked by G8_TACTICK and is not a bug. Neither is counted as NONE.
- Gemini's section rows that name a file with no claim text (vehsweep/edge.gd:56, beetle_drive.gd:231, fortturret.gd:236-268) are folded into F35 / F69 or left out. There was nothing to check.
- I read only the paths listed in the job. K3's handback was not read, so K3's possible pick from F17/F20-F25 is shown as "may take", not as an owner.
