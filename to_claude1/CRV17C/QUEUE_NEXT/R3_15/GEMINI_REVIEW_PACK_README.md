# Gemini code review pack: Project Reach V70 on PC head 11273cdc + v7c
> This file is a copy of GEMINI_REVIEW_PACK_README_v3.md (the one live version). Older: _v2.md (16:46Z), _v1_1409Z.md, _c2rocks_2016Z_merged_into_v3.md.
Version 3, written 20:15Z and updated 20:55Z on 14 Dec (date -u), for HEAD e7219965; it replaces v2 (16:46Z, on fec5a422). Fiction: a video game (Godot 4.7.2, GDScript). Every count below is copied from the file it names, with that file's own time.

## 1. What to review
- **Now: PC HEAD 11273cdc + v7c.** v7c: REVIEW_STACK/v7/ diff f7195b1b on v7b, combined v6+v7c a9510084 on plain 11273cdc, bat PLAY_SAFE_11273cdc_v7c.bat (0dc2c56b). It adds 29 ON switches, including the Gemini fixes crashtrail (10), joinerai (6), proxyrig (7), longrun + fixedgun (9), and wavevar, lanonecard, hostgone, autorejoin, peerkey, linkrefuse, the Bastion set, perfmon, hotalloc, seedlog. STACK_ORDER_v7c.md. The PC swaps the crashtrail + joinerai reach_soldier DLLs first.
- **Before that: 11273cdc + v7b.** v7b: REVIEW_STACK/v7/REVIEW_STACK_v7b_on_11273cdc_v6_v7a.diff (fb6a54a3), combined v6+v7 on plain 11273cdc 35c1a255, bat PLAY_SAFE_11273cdc_v7.bat (36214d2c). It adds 15 ON switches, including the Gemini CRV-05 fixes bombroof (item 3), splashstarve (5), focusmenu (8), crewseat (1) and pilotlost (2), plus cockpitaim, stormfeel, nearbudget, flightrays, engoffclear, engoffpause, gearspawn, orbitalopen, stallreview, lancewarm. STACK_ORDER_v7b.md and GATES_v7b.md. Gemini items 6 (joinerai), 7 (proxyrig), 9 (longrun: FX churn -88%, materials -92%, marker list capped; fixedgun: aircraft rounds land on the fixed step) and 10 (crashtrail: native crash guard + minidump, died-run logs kept, C++ bound fixes) are in CRV17C/QUEUE_NEXT/CRV05_GEMINI/I6, I7, 09_LONGRUN, 09_FIXEDGUN and I10 for the next cut. Item 4 (cap 200) waits for PC row C20. Gemini's map: CRV05_GEMINI/DEDUP.md.
- **Before that: 11273cdc + v7a.** v7a: REVIEW_STACK/v7/REVIEW_STACK_v7a_on_11273cdc_v6.diff (5e59e755), combined on 11273cdc REVIEW_STACK_v6v7a_on_11273cdc.diff (212fba9d), bat PLAY_SAFE_11273cdc_v7.bat (8466d8ca). It adds the CRV-05 fixes, all ON with gauge + red: lanpick, survceil, rxkeep (risks 1-3), vehstale, brainmiss (4-5), loadfinish (6), wavebudget (7, Costa 01:41Z), poolclamp, bombfx (8-9), replayctl (10), the NEXT10 set (vmapforget, logkeep, cmdtick, preloadfail, survctl, vrowsonce, riderhitphys), tactick, vehxtick, brainscan, netclock, wavemix (Costa 01:03Z), and the 4 code deletes Costa OK'd at 01:02Z (STACK_ORDER_v7a.md). Gates: GATES_v7a.md, all GREEN. CRV-05 risk map: QUEUE_NEXT/CRV05/DEDUP.md.
- **Before that: 11273cdc + v6.** 11273cdc = 9eafa8af + v5 + rockvar ON + squadreturn OFF (RED/in/MAIN_11273cdc/). v6: REVIEW_STACK/v6/REVIEW_STACK_v6_on_11273cdc.diff (fce9b2ab), bat PLAY_SAFE_11273cdc_v6.bat (a69934f9). v6 turns squadhold_v70 ON (Costa 23:20Z: a surviving squad holds position, "squad still alive" notice) and removes squadwatch_v70, the 76 .bak/.orig files and the 4 C6B junk files (Costa OK 23:52Z). It also adds the E8 errsmoke gate and the drbfan swreg fix. squadreturn_v70 stays OFF; its delete waits for Costa (by 28 Dec). 21 gates GREEN; golden 6/6 SAME. The older entries below are history.
- **PC HEAD 9eafa8af (22:44Z, green):** e7219965 + REVIEW_STACK v3 + v4 landed on the PC (riderlos 8/8 on the real game), plus Drawbridge intake fans (drbfan ON), W7 parse fixes and X6 honesty 01+02. On the PC rockvar stays OFF; the held bakclean/C6B deletes are not applied. Diff: CRV17C/RED/in/MAIN_9eafa8af/MAIN_e7219965_to_9eafa8af.diff.gz (7f25668f, 356 files); apply fec5a422 -> cdd5b0f4 -> e7219965 -> 9eafa8af. Review 9eafa8af + v5: CRV17C/REVIEW_STACK/v5/REVIEW_STACK_v5_on_9eafa8af.diff (ccb06e1d, 35 files, +809/-222); PLAY_SAFE v5/PLAY_SAFE_9eafa8af_full.bat (82ab1681, 217 switches). v5 turns ON crashpeer_v70 and scriptrun_v70. It also removes 4 dead flags (C6A: hovertrim, tiltsafe, hoverweight, tilefast) and 20 dead bat lines (D5 reader check), and adds the PERSPATH gate, nativestamp v2 (gate accepts every recorded build; PC records its own with stamp --add), D1 PC row scripts, the cfgmigrate swreg fields and honest riderlos exits. squadwatch stays ON (its REMOVE diff is held for Costa). Gates: 20 GREEN; golden 6/6 SAME vs 9eafa8af. The v3/v4 notes below say what 9eafa8af holds.
- **The review cut is v4:** PC head e7219965 (~20:30Z; cdd5b0f4 + all of REVIEW_STACK v2 below + rock flips: ftkkit, rockpal, rockrange ON; diff CRV17C/RED/in/MAIN_e7219965/, 2d9865d3) + the v3 diff CRV17C/REVIEW_STACK/v3/ (sha d00250ba, 251 files; order in v3/STACK_ORDER_v3.md) that adds rockvar ON (X2; the PC kept it OFF in 9eafa8af), seatcap + nativestamp (X8), comment-drift fixes (Y8) and U8; hdr/swdoc GREEN with the v3 bat (207 switches, 0 missing). PLAY_SAFE (v3): v3/PLAY_SAFE_e7219965_full.bat. sightnative_v68 and the Bastion trio are ON in it.
- **v4 on top of v3** (CRV17C/REVIEW_STACK/v4/): REVIEW_STACK_v4_on_v3.diff (d05fc6bf, 97 files); combined v3+v4 on e7219965 REVIEW_STACK_v3v4_on_e7219965.diff (20627932, 330 files). PLAY_SAFE: v4/PLAY_SAFE_e7219965_full.bat (1c308bf7, 214 switches). v4 turns ON riderlos (replaces millishield), squadwatch, squadreturn, tokenname, survadmit (ceiling 140), recutc, drawnbody, headclaim. It adds MON_1 splits, the gaugecov/batdead/beetlelines gates, fuzz tools (lenfuzz, netfuzz, churn) and the ship checklist, and removes 16 dead PLAY_SAFE lines. Gates: 19 GREEN (v4/GATES_v4.md); golden 6/6 SAME vs e7219965.
- **Base:** PC main cdd5b0f4 (pinned 18:50Z, all PC gates green: golden 6/6, swreg, dupkeys, flagdoc, rmflag, playsafe). It is fec5a422 plus FOLD1, FOLD2, FOLD3, the first REVIEW_STACK (136 commits, v1), growcap, fallguard and netauth. Source of truth: CRV17C/RED/in/MAIN_cdd5b0f4/README_MAIN_cdd5b0f4.md (diff 801163e7).
- **Stack v2 on top:** CRV17C/REVIEW_STACK/v2/REVIEW_STACK_v2_on_cdd5b0f4.diff (sha d1a2605c, 58 commits in v2/STACK_ORDER_v2.md, 275 files; gates v2/GATES_v2.md). It holds everything delivered after v1, with pieces already in cdd5b0f4 skipped, including:
  - the six space-layer removals (REMOVALS_SPACE_STACK/on_cdd5b0f4, Costa OK 17:50Z; the code stays in fec5a422, cdd5b0f4 and older),
  - sightnative_v68 back ON behind the reach_sight 1.2 gate (PC red item 4, CRV17C/Q14/PCRED4),
  - the approved-sound redo (basegunsnd / craftgunsnd ON), PC3 respawnauth rig, widefront ON, U8 pointsfresh, V8 warnsweep3, and the integration fixes (netauth2 / T9 runners).
  - Integration check 2 (REVIEW_STACK/INTEGRATION_cdd5b0f4.md) lists every post-v1 diff with IN-BASE / OK / SUPERSEDED.
- **Pre-review notes, by area:** REVIEW_STACK/PREREVIEW.md (gates, tests, PLAY_SAFE), PREREVIEW_net_lan.md, PREREVIEW_vehicle_flight_fx.md; their fix diffs are in prereview_fix/, net_fix/, vff_fix/.
- **Architecture:** docs/v70_architecture.md (module map, switch flow, net model, how to run each gate). **Every switch:** docs/v70_switches.md (generated; owner, data value, reader, test, PLAY_SAFE line, status).

## 2. The rule: nothing ships OFF (Costa, 14 Dec 14:07Z, standing)
- Every V70 change is a switch:
  - a data flag (data/v70/<name>.json)
  - code under fps/v70/<name>/ (or sim/, net/)
  - an env override REACH_<NAME>=on|off, which beats the data
- A change ships **ON**. Each switch also has:
  - an off line in PLAY_SAFE_e7219965_full.bat (CRV17C/REVIEW_STACK/v3/), so PLAY_SAFE runs the old code;
  - a gauge with a **red control** (switch off or a planted fault) that was seen failing.
- A switch may stay OFF only with a written reason plus an ON date or the PC row that decides it.
- A dead flag (code never reads it, or a fold pinned it) is **removed**, not left OFF.
- **Reviewer trap (removals):** the V58-family loaders (fps/v58/loader.gd, sim/v58/loader_sim.gd) read a MISSING flag as ON, so removing only a flag line can turn its code on. Each removal diff removes the reader too, or proves none is left (e.g. raider_retask_v58, CRV04/D/OFF/raider_retask_v58). A name-grep 'dead flag' scan also misses flags read from data rows ("flag" fields in data/v66/ffx02/ffx02.json and data/v58/req.json cards).

## 3. Switch burn-down today
Source: CRV04/D/OFF_BACKLOG.md (refreshed 19:33Z). It started at 14:12Z with 138 OFF flags (every false bool in a data flags table on fec5a422); later scans added rows, giving 144.

| status | rows |
|---|---|
| ON now (gauge PASS, red FAIL, PLAY_SAFE line) | 65 |
| Removed / retired (dead arm deleted, or the six space removals Costa released 17:50Z; goldens or gauges identical before/after) | 38 |
| OFF, dated: tonight's PC rows (AIBUDGET-DESERT and similar) | 7 |
| OFF, dated: Tue 15 / Wed 16 Dec PC rows (frame walks, rocks, draw-merge, poolwarm, n18...) | 19 |
| OFF, Costa's call (design rulings) | 9 |
| post-demo | 2 |
| OFF with a written reason, by design (test-only or one-way arms) | 4 |

Holds that stay OFF tonight with a written reason: ffx02_movers_v66, tacmapreal (rockpal and Badger R10 are ON; rockvar stays OFF on PC HEAD 9eafa8af); sightnative_v68 (reach_sight 1.2 gate) and the Bastion trio (PC5 Rim rows) are ON in e7219965.

Each row's folder is CRV04/D/OFF/<switch>/. It holds STATUS.md (first line dated), the diff, the gauge logs ON and red, and the PLAY_SAFE line.

## 4. Gates (each with a red seen failing)
| gate | what it checks | state on the stack |
|---|---|---|
| swreg (tools/v70 swreg) | every switch registered with reader, env, data and doc | GREEN on the v2 tree (v2/GATES_v2.md) |
| playsafe_gate.py | every ON switch has a PLAY_SAFE off line, and every line has a reader | GREEN: 201 switches on v2; v3 bat adds drbc12 x5, ftkkit/rockpal/rockrange and 5 netred2 lines (v3/PLAY_SAFE_e7219965_full.bat) |
| dupkeys | one value, one home: duplicated data keys must be declared | GREEN after stack fixes RS 97 and RS 102 |
| exledger (QUEUE_NEXT/R3_3/v70_exemptions.md) | every exemption in every gate list has a written reason | 510 entries, 0 UNEXPLAINED (integration check 2) |
| warnscan (QUEUE_NEXT/R2I) | GDScript warnings in v70 files vs a tightened baseline | v70 warnings 97 to 31; 19 new from stacked files fixed in RS 98 |
| exit codes (QUEUE_NEXT/R3_2 + PREREVIEW.md section 3) | a gauge's verdict is its exit code (1 on FAIL), not only a printed line | 21 v70 tests fixed at R3_2, 2 more at pre-review; 3 FF3/net gauges print FAIL with exit 0, and their runners are being checked |
| goldens (tests/golden) | 6 FPS goldens exact; space hashes per fixture | PC: 6/6 on cdd5b0f4; v2 vs plain cdd5b0f4 (cloud): 5 SAME; boot_world moves by design (survpool6_v70, Spirit pool 4 -> 6, Costa 18:08Z). Space removals: all 6 fixture hashes identical before/after on cdd5b0f4 (cloud) |
| growscan / testskip / sound gate | no uncapped growth; no runner that can end green without its verdict; only approved sounds in v70 files | GREEN (integration check 2) |
| v70hdr / swdoc | every fps/v70 file header and docs/v70_switches.md match the data and the PLAY_SAFE bat | HDR GREEN 0/178 stale; SWDOC GREEN, 0 ON v70 switches without a PLAY_SAFE line (regenerated 20:45Z on e7219965 with v3/PLAY_SAFE_e7219965_full.bat, sha d48dca6a, which added the 5 drbc12*_v70 and the 3 rock lines). One file doc line (rockrange.gd) disagrees with the data: report only |

## 5. Gameplay changes in this stack (not just switches on)
- **J-97 gun binds (Costa 16:38Z), 11 binds.** These three change gameplay:
  - Warthog LRV chaingun takes LMB at 14 rounds/s (rotaryfire_v70).
  - Wolverine 12-rocket salvo replaces its AA cannon (salvofire_v70).
  - Warthog rocket pod becomes a salvo (salvofire_v70).
  - The other 8 binds are look-only. Handback: CRV04/D/OFF/tracers_v66/binds/HANDBACK_binds.md.
- **Killcredit:** the joiner gets kill feed lines and points (killcredit, Costa 11:49Z).
- **LAN authority:** host-side checks on joiner packets: airclaim, hitbudget, seatconfirm, driveseq, salvoclaim, plus netauth2 (10 rate and order checks) and lanbind. This is HIGH risk; see PREREVIEW_net_lan.md.
- **Space layer removals:** flak_v43, attack_land_v54, fire_lanes_v55, flux_charge, orbital_slots, in_system_jumps (+ the system map jump preview). Not in the demo path; Costa: "as long as they're in older builds for us to look back at, I'm good with that".
- **Warthog variants:** the Rocket Warthog salvo and Gauss/Rhino recoil now fire through hog_v58.gd (they were inert there).

## 6. What the cloud could not check (PC owed)
- The full list is QUEUE_NEXT/Q27/PC_ROWS_2026-12-14.md, plus the PC row named in each OFF/<switch>/STATUS.md.
- Main ones:
  - AIBUDGET-DESERT (100/200 soldiers) tonight
  - frame rows for rocks and draw-merge, Tue 15 Dec
  - LAN 3-peer seat race and Marines' follow walk
  - GUNLOOK-BINDS look/feel, Tue 15 Dec
  - real-art error sweep
- Cloud logs carry missing-art noise from stand-in models. A cloud PASS on a look or feel row is not a verdict.

## 7. Review focus by risk (merged 20:17Z from the FF2 thread's v2 of 20:16Z)
| area | what to read | where | risk |
|---|---|---|---|
| LAN host authority | U3 audit: 30 host handlers tabled, 10 gaps closed ON (rosteronly hellorate orderrate viewcap vfirecheck vhitbudget vboombudget geardead strikepay inputclamp) + squadowner_v70 | Q14R5/U3 | HIGH: unchecked joiner packet fields |
| Malformed packets | R2E fuzz: 2,000 packets each to host and joiner, no crash/hang; red = an unchecked index in survnet | QUEUE_NEXT/R2E | HIGH |
| Rejoin / seats | ff3mfix carry_by_name + carry_marines (Q6, R2F); U4 seat race 10/10 + real-ENet 6/6, c12safe_v70 | QUEUE_NEXT/Q6, R2F; Q14R5/U4 | HIGH |
| Respawn authority | CRV04 A rig fix 307e3b99; PC REALFALL still FAILs (joiner put back where he died) | CRV04/A; Q14R5/PC3 | MED |
| Memory | The host leak was the owned-squad sighting queue (squad.pending), not the Beetles. It is fixed by sharecap_v70 and verified on the PC (pending 141,701 -> 0; +111 vs +222 MB over 7.5 min). growcap_v70 (15 caps) and tilecap_v70 cover the rest | R3_17_HOSTMEM; Q14R4/T2 | MED |
| Flight / crash | stallpair (Trebuchet 150/40, Ballista 180/40), scrapecrash, gearlow, fallguard, spawnslide | QUEUE_NEXT/Q20, Q28, FALLGUARD; Q14R5/U1 | MED |
| World | rockall ON; #95 crash-site rear bay ON (pelsite wreck95/open95/rear95, PEL95 gauge); desfarcache ON | CRV04/D/OFF/<switch> | LOW |
| Cleanup | dead symbols (R3_1), warnings (V8), test-skip lint (T9), perf68 typed-array guard (T8), npc60 get_meta guard (R2D) | QUEUE_NEXT/R3_1, R2D; Q14R6/V8; Q14R4/T8, T9 | LOW |

## 8. Gemini CRV-03 areas: where the evidence is (D3, refill 14, 22:25Z)
CRV-03 (Gemini, build G19 da2ae5e8, 85/190) scored 19 areas. Each row names the strongest file to read on e7219965 + v3 + v4. Paths are tree paths, or CRV17C/... handover folders (README/HANDBACK inside). "Open" means it is not fixed in this cut, and the row says who owns it.

| # | area (CRV-03 score) | what CRV-03 flagged | strongest evidence now | open |
|---|---|---|---|---|
| 1 | Architecture (4) | soldier nodes own sim state; Spirit hangar built then buried; 2D client boot | docs/v70_architecture.md (module map, switch flow, net model); soldierstore_v66 ON (CRV04/D/OFF/soldierstore_v66: store A/B byte-identical); fps/v70/nospirit + QUEUE_NEXT/Q22, R2N (Spirit fold prepared) | 2D client boot and Spirit fold are post-demo (R2N diff prepared, not applied) |
| 2 | Code craft (4) | god-scripts; duplicate weapon runners; flyin copy-paste bug; .bak files | fps/v70/flyinflags (flyin bug fixed); v4 MON_1 splits; tools/v70/hdr + 178 file headers (T6); QUEUE_NEXT/R2I warnscan (v70 warnings 97 -> 31); QUEUE_NEXT/R3_1 dead symbols | the .bak files and junk files are deleted in v6 (Costa OK); weapon runner merge not attempted |
| 3 | Calls / hot paths (4) | load().new() per frame; per-frame raycasts; GDScript->C++ crossings per soldier | perfload_v70 (Q14R4/T4: 23+3 per-frame load() + json parse-once; scan gate PERFLOADT4); fps/v70/hudcache, raybudget, longray; QUEUE_NEXT/R2L tickcost (calls/s per v70 module ON vs off) | crossings per soldier: PC AIBUDGET row |
| 4 | Tuning in data (5) | 105 duplicate keys; 240+ bat overrides; hard-coded thresholds | tools/v70/dupkeys gate (GREEN, declared duplicates only); tools/v70/batenv readers + batdead gate (QUEUE_NEXT/C7_GEMINI: 11 dead launcher names, 16 dead PLAY_SAFE lines removed); QUEUE_NEXT/R2A flagdoc | - |
| 5 | Scale (3) | max_players 6; host-only distance checks | desfarall_v70 ON (far soldiers full rate); fps/v70/farsafe, farhitnow, remotewatch (LAN peers count as watchers) | max_players stays 6 in data/v67/net.json (cap 2..32 in session.gd): Costa's call for the LAN test |
| 6 | Performance (4) | ReachPose/Capsules uncalled; soldierstore and SIGHTNATIVE off; stale reach_sight 1.0 DLL | soldierstore_v66 ON; sightnative_v68 ON behind the reach_sight 1.2 gate + rebuilt DLLs (CRV17C/Q14/PCRED4, gauge tests/v70sightgate); sightcast 1.1 (CRV17B/1) | AIBUDGET-DESERT before/after on the PC; ReachPose/Capsules callers and SIMD: PC/C++ lane |
| 7 | Memory (4) | HitBox RID leak; uncapped error arrays; never-pruned dicts | QUEUE_NEXT/R3_17_HOSTMEM (squad.pending fixed by sharecap_v70, PC-verified 141,701 -> 0); growcap_v70 + growscan gate (Q14R4/T2); tilecap/netcap/reapcap; Q14R4/T3 soaks, T5 signal leaks, Q14R5/SOAK2. fps/v70/netcap: rid_allocate_id() is a counter with nothing to free (its gauge's RID row), so the HitBox "leak" is not one | Kerel +0.05 MB/s engine-side (PC row) |
| 8 | Threading (5) | 13 of 16 cores idle | tests/v70brainrace (TSan); brainsafe_v70 | more worker threads: post-demo (no change tonight) |
| 9 | Correctness (5) | ERROR R22 every boot; joiner weapons skip T_HIT; hidden host-disconnect; NaN yaw | QUEUE_NEXT/R2D error sweep (real error fixed); joinhit/killcredit/killfeednet (joiner damage + credit); fps/v70/hostlost; respawnauth (NaN yaw, self-heal); Q14R5/U6 (every v70 gauge + its red) | - |
| 10 | Determinism (5) | async brains in live play; _process projectiles | goldens 6/6 SAME vs e7219965 (REVIEW_STACK/v4/GATES_v4.md); QUEUE_NEXT/Q26 (same seed = same fight); replay determinism thread (U9) | live play stays async by design (lockstep only for goldens) |
| 11 | Networking (4) | max_players 6; no MTU chunking; unreplicated credits | snapchunk_v70 + vsnapchunk_v70 (QUEUE_NEXT/Q29, Q23 1,200 B budget); reqpoints/killcredit; heldtoken; beaconfirst | max_players (row 5) |
| 12 | Save safety (4) | save_settings wipes [feel]; non-atomic writes | settingsmerge_v70 (tests/v70settingsmerge); cfgmigrate_v70 ([meta] cfg_version, old files upgraded, newer-build files left read-only; gauge tests/v70savesafe/g_savesafe.gd 17/17, red REACH_CFGMIGRATE_V70=off FAILs: QUEUE_NEXT/D8_CRASHPEER/cfgmigrate_check); savesafe, saveblobsha, heldatomic, navbakesafe | - |
| 13 | Measuring (5) | no timers on render/hit hot paths | QUEUE_NEXT/R2L tickcost; fps3drec_v70; Q13 frame rows | render/hit timers: PC frame rows Tue 15 Dec |
| 14 | Logging / crash trail (6) | no native minidump; local timestamps; no peer_id | fps3drec_v70 (tests/v70fps3drec); crashpeer_v70 ON: crash JSON names the machine (peer_id, net_name, host_name; QUEUE_NEXT/D8_CRASHPEER, v5); UTC stamps via recutc (QUEUE_NEXT/A8_RECUTC, v4) | native SEH/minidump needs a Windows C++ build: laptop/PC owed |
| 15 | Testing (6) | LAN stops at 6; smoke ignores push_error | Q14R5/U6 (gauge + red sweep), Q14R5/X6 + Q14R4/T9 (test honesty, lint_skip gate), tests/golden self-test, QUEUE_NEXT/R2E + A6 + v4 fuzz tools (lenfuzz, netfuzz, churn), Q14R5/U4 (3-peer seat race 10/10) | 7+ peer test waits on row 5 |
| 16 | Dead code (2) | no owner/expiry; 112 control arms; ignored bat switches; tracked .bak | data/v70/swreg.json (every switch and control arm: owner, born, default, expiry; swreg gate GREEN); CRV04/D/OFF_BACKLOG.md (38 dead arms removed incl. the 6 space removals); QUEUE_NEXT/C7_GEMINI (ignored bat switches), C6, R3_1, Q14R5/U5_DEADCODE | ReachPose/Capsules C++ kept for the C++ lane; .bak deletes landed in v6 |
| 17 | Build and upkeep (4) | stale reach_sight 1.0 DLL shipped; hand-copied SURVIVAL_JOIN.bat; stale README | sightgate version gate + bin/DLL_SHA256.txt (CRV17C/Q14/PCRED4); nativestamp v2 (source sha + version string + every recorded build per DLL, QUEUE_NEXT/X8/nativestamp_v2); batenv write/check/readers (C7: SURVIVAL_JOIN rewritten from the list); docs/v70_ship_checklist.md (Q14R5/B9); this README | buildloop lives outside git (PC) |
| 18 | Net / cheat safety (5) | 0.0.0.0 bind; free REQBUY spam; 4x input speed; T_HIT headshots trusted; self-heal | lanbind_v70; Q14R5/U3 netauth2 (30 host handlers tabled, 10 gaps closed ON); W4 buycap/pktrate/joinrate; cmdbudget_v70 (move clamped to 1); headclaim_v70 (QUEUE_NEXT/B10_HEADCLAIM); respawnauth; tests/v70netauth2 | - |
| 19 | Files and secrets (6) | unsigned raw_bundle.pck; unpinned toolchain; personal paths | packsign_v70 + friendpack_v70 (tests/v70packsign, v70friendpack); PERSPATH gate (v5: no personal paths in launchers/tools) | packsign pin is held (D7) |
