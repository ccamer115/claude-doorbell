# Gemini code review pack: Project Reach V70 on PC head e7219965 (v3)
> This file is a copy of GEMINI_REVIEW_PACK_README_v3.md (the one live version). Older: _v2.md (16:46Z), _v1_1409Z.md, _c2rocks_2016Z_merged_into_v3.md.
Version 3, written 20:15Z and updated 20:55Z on 14 Dec (date -u), for HEAD e7219965; it replaces v2 (16:46Z, on fec5a422). Fiction: a video game (Godot 4.7.2, GDScript). Every count below is copied from the file it names, with that file's own time.

## 1. What to review
- **The review cut is v3:** PC head e7219965 (~20:30Z; cdd5b0f4 + all of REVIEW_STACK v2 below + rock flips: ftkkit, rockpal, rockrange ON; diff CRV17C/RED/in/MAIN_e7219965/, 2d9865d3) + the v3 diff CRV17C/REVIEW_STACK/v3/ (sha d00250ba, 251 files; order in v3/STACK_ORDER_v3.md) that adds rockvar ON (X2), seatcap + nativestamp (X8), comment-drift fixes (Y8) and U8; hdr/swdoc GREEN with the v3 bat (207 switches, 0 missing). PLAY_SAFE: v3/PLAY_SAFE_e7219965_full.bat. sightnative_v68 and the Bastion trio are ON in it.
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

Holds that stay OFF tonight with a written reason: ffx02_movers_v66, tacmapreal (rockpal, rockvar and Badger R10 are ON in e7219965 + v3); sightnative_v68 (reach_sight 1.2 gate) and the Bastion trio (PC5 Rim rows) are ON in e7219965.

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
