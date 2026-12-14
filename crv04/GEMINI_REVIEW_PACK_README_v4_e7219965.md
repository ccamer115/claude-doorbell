# Gemini code review pack: Project Reach V70 on PC main e7219965 (v4, for CRV-04)
Version 4, written 20:50Z on 14 Dec. It corrects v3 (20:15Z, written for cdd5b0f4): the review commit is now **e7219965**, and the host memory leak is **FIXED**. Sections 2-6 are unchanged from v3 and describe the stack that landed. Fiction: a video game (Godot 4.7.2, GDScript). Older versions: _v3.md, _v2.md, _v1_1409Z.md.

## 0. Corrections in v4 (read first)
- **Review commit = e7219965** (PC integration main, local only, green 14 Dec ~20:25Z). It is cdd5b0f4 plus the REVIEW_STACK v2 landings described below, plus Costa's survival-wave answers (survpool6/survlegend/survpick), the new boulders and rock range, the Badger R10 model (badger_r9 ON), the Bastion switches, the LAN fixes and the AI reaction switches (timed on the PC: +0.09 to +0.21 ms, bar 0.5). **Not in e7219965:** the Drawbridge fans (drbfan_v70, built on an older base) and rock variety (rockvar_v70, its match check fails). Where sections 1-7 say cdd5b0f4 or "stack v2", read "in e7219965" except for those two.
- **Host memory leak: FIXED and verified on the PC.** Cause: fps/merge02/squad.gd tick() returned before deliver() for mind-owned squads, so squad.pending grew by every shared sighting (5.2 million entries in 10 min). Fix: **sharecap_v70**, default ON (data/v70/sharecap.json, fps/v70/sharecap/sharecap.gd, one line in squad.gd, gauge tests/v70sharecap/g_sharecap.gd; red arm FAIL). Cloud A/B host + joiner, 10 min: ON 797 -> 839 MB, OFF 829 -> 1,338 MB. PC check: +111 MB vs +222 MB over 7.5 min, squad pending 141,701 -> 0. PLAY_SAFE: REACH_SHARECAP_V70=off. Handback: QUEUE_NEXT/R3_17_HOSTMEM/HANDBACK.md. growcap_v70 (15 more caps) is also ON. What is still open on memory is smaller: a +10-15 MB/min residual, and R2H (+38 MB/min in ENDLESS with Titan Beetles).

## 1. What to review
- **Base (v3 text; the review commit is now e7219965, see section 0):** PC main cdd5b0f4 (pinned 18:50Z, all PC gates green: golden 6/6, swreg, dupkeys, flagdoc, rmflag, playsafe). It is fec5a422 plus FOLD1, FOLD2, FOLD3, the first REVIEW_STACK (136 commits, v1), growcap, fallguard and netauth. Source of truth: CRV17C/RED/in/MAIN_cdd5b0f4/README_MAIN_cdd5b0f4.md (diff 801163e7).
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
  - an off line in PLAY_SAFE_cdd5b0f4_full.bat (CRV17C/REVIEW_STACK/v2/, 201 switches, sha 21292b74), so PLAY_SAFE runs the old code;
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

Holds that stay OFF tonight with a written reason: rockpal_v70, badger_r9 (R10 glbs not on the PC), ffx02_movers_v66, tacmapreal; the Bastion trio is ON in v2 (PC5 landed with Rim rows).

Each row's folder is CRV04/D/OFF/<switch>/. It holds STATUS.md (first line dated), the diff, the gauge logs ON and red, and the PLAY_SAFE line.

## 4. Gates (each with a red seen failing)
| gate | what it checks | state on the stack |
|---|---|---|
| swreg (tools/v70 swreg) | every switch registered with reader, env, data and doc | GREEN on the v2 tree (v2/GATES_v2.md) |
| playsafe_gate.py | every ON switch has a PLAY_SAFE off line, and every line has a reader | GREEN on the v2 tree: 201 switches, 0 missing (v2/PLAY_SAFE_cdd5b0f4_full.bat) |
| dupkeys | one value, one home: duplicated data keys must be declared | GREEN after stack fixes RS 97 and RS 102 |
| exledger (QUEUE_NEXT/R3_3/v70_exemptions.md) | every exemption in every gate list has a written reason | 510 entries, 0 UNEXPLAINED (integration check 2) |
| warnscan (QUEUE_NEXT/R2I) | GDScript warnings in v70 files vs a tightened baseline | v70 warnings 97 to 31; 19 new from stacked files fixed in RS 98 |
| exit codes (QUEUE_NEXT/R3_2 + PREREVIEW.md section 3) | a gauge's verdict is its exit code (1 on FAIL), not only a printed line | 21 v70 tests fixed at R3_2, 2 more at pre-review; 3 FF3/net gauges print FAIL with exit 0, and their runners are being checked |
| goldens (tests/golden) | 6 FPS goldens exact; space hashes per fixture | PC: 6/6 on cdd5b0f4; v2 vs plain cdd5b0f4 (cloud): 5 SAME; boot_world moves by design (survpool6_v70, Spirit pool 4 -> 6, Costa 18:08Z). Space removals: all 6 fixture hashes identical before/after on cdd5b0f4 (cloud) |
| growscan / testskip / sound gate | no uncapped growth; no runner that can end green without its verdict; only approved sounds in v70 files | GREEN (integration check 2) |
| v70hdr / swdoc | every fps/v70 file header and docs/v70_switches.md match the data and the PLAY_SAFE bat | HDR GREEN 178/178 files; SWDOC GREEN (regenerated 20:15Z on the v2 tree with v2/PLAY_SAFE_cdd5b0f4_full.bat). The doc flags 5 drbc12*_v70 switches (data/v69/drbc12.json) with no PLAY_SAFE line, and 2 file headers whose own doc line disagrees with the data (rockpal held OFF; rockrange) |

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
| Memory | Host leak FIXED: sharecap_v70 ON (PC verified, see section 0); growcap_v70 (15 caps) ON; still OPEN: +10-15 MB/min residual and R2H +38 MB/min in ENDLESS with Titan Beetles | QUEUE_NEXT/R3_17_HOSTMEM; Q14R4/T2; QUEUE_NEXT/R2H | MED |
| Flight / crash | stallpair (Trebuchet 150/40, Ballista 180/40), scrapecrash, gearlow, fallguard, spawnslide | QUEUE_NEXT/Q20, Q28, FALLGUARD; Q14R5/U1 | MED |
| World | rockall ON; #95 crash-site rear bay ON (pelsite wreck95/open95/rear95, PEL95 gauge); desfarcache ON | CRV04/D/OFF/<switch> | LOW |
| Cleanup | dead symbols (R3_1), warnings (V8), test-skip lint (T9), perf68 typed-array guard (T8), npc60 get_meta guard (R2D) | QUEUE_NEXT/R3_1, R2D; Q14R6/V8; Q14R4/T8, T9 | LOW |
