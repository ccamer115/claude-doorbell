| Item | Patch | Apply on 8d973774 (landing order) | Own gauge on the v3 tree (cloud) |
|---|---|---|---|
| FLYIN_HITCH | flyhitch_on_ac57a0e2.diff | clean -p1 | PASS (--row=start): RI-FLYHITCH pairs max 152, base row ok |
| CRV17/00_switches | crv17_00_switches.diff | clean -p1 | no gauge in patch |
| CRV17/1 | survremote_v70_on_8d973774.diff | clean -p1 | PASS: RI-SURVREMOTE: PASS switch true control '' / beetle(walk off) 0 m, beetle(walk on) 0 m, bo |
| CRV17/2 | aatgt_v70_on_8d973774_plus_item1.diff | clean -p1 | PASS: RI-AATGT: PASS switch true, rows 1, tgt on joiner true, turned 23.3 deg in 10 ticks |
| CRV17/3 | 3_reapcap_v70.patch | clean -p1 | PASS: REAPCAP RESULT PASS  |
| CRV17/4 |  | NO PATCH | - |
| CRV17/5 | 5_seatshadow_v70.patch | clean -p1 | PASS: SEATSHADOW RESULT PASS |
| CRV17/6 | 6_heli2once_v70.patch | clean -p1 | PASS: HELI2ONCE RESULT PASS |
| CRV17/7 |  | NO PATCH | - |
| CRV17/8 | 8_deadstop_v70.patch | clean -p1 | PASS: DEADSTOP RESULT PASS |
| CRV17/9 | 9_lancetick_v70.patch | clean -p1 | PASS: LANCETICK RESULT PASS |
| CRV17/10 | crv17_10_reach_ai_release.diff | clean -p1 | PASS: G10 PASS: 13 library entries checked; wrong build: [] |
| CRV17/11 | crv17_11_safecfg.diff | clean -p1 | PASS: G11 PASS (A true, B true) |
| CRV17/12 | noguns_v70_on_8d973774_plus_items1_2.diff | clean -p1 | PASS: RI-NOGUNS: PASS switch true, _guns() null, code that makes the node 0 |
| CRV17/13 | 13_edgecapsbuilt_v70.diff | clean -p1 | NOT RUN HERE: needs the 25 one-triangle Anvil stand-in GLBs (art); default run FAIL added 0/10 is the art gap. Item own cloud run PASS 10/10 |
| CRV17/14 | 14_fps3drec_v70.diff | clean -p1 | PASS (REACH_FPS3DREC_V70=on REACH_SEED=424242, as its README) |
| CRV17/15 | 15_cutsync_v70.diff | clean -p1 | PASS (--row=off): RI-CUTHITCH pairs max 57, cutsync on |
| CRV17/16 | crv17_16_desert_route.diff | clean -p1 | PASS: G16 PASS: DESERT route_info { "ok": true, "pts": [(2.0, 0.0, 2.0), (16.0, 0.0, 16.0), (30. |
| CRV17/17 | crv17_17_gm_password.diff | clean -p1 | PASS: G17 PASS: gm_password in roles.json false; files holding 'reach-dev' []; no env: locked tr |
| CRV17B/00_c2_switches | c2b_00_switches.diff | clean -p1 | no gauge in patch |
| CRV17B/1 | sightcast_v70_on_8d973774.diff | clean -p1 | NOT RUN HERE: needs the native reach_sight library (.so/.dll); library MISSING in this tree. Windows DLL build owed (item README) |
| CRV17B/2 | 2_poseguard_v70_on_8d973774.diff | clean -p1 | NOT RUN HERE: needs the native reach_soldier library; NOCLASS. Windows DLL build owed |
| CRV17B/3 | 3_mergecap_v70.patch | clean -p1 | PASS: MERGECAP RESULT PASS |
| CRV17B/4 | 4_poseskip_v70.patch | clean -p1 | PASS: POSESKIP RESULT PASS |
| CRV17B/5 | 5_blastq_v70.patch | clean -p1 | PASS: BLASTQ RESULT PASS |
| CRV17B/6 | 6_desfarall_v70.patch | clean -p1 | PASS: DESFARALL RESULT PASS |
| CRV17B/9 | drivetop_v70_on_8d973774_plus_CRV17.diff | clean -p1 | PASS: RI-DRIVETOP: PASS switch true / pelican hover 60 flight 225: legal ok, 247 m skip refused; |
| CRV17B/7 | vstate_vsync8_v70_on_8d973774_plus_CRV17_plus_B9.diff | clean -p1 | PASS (RI-VSYNC; Godot aborts at quit, rc 134, after the verdict) |
| CRV17B/8 | vstate_vsync8_v70_on_8d973774_plus_CRV17_plus_B9.diff | SAME AS EARLIER (skipped) | no gauge in patch |
| CRV17B/11 | 11_sootshare_v70.diff | clean -p1 | PASS: SOOTSHARE: PASS (0) switch  |
| CRV17B/12 | 12_stormwarm_v70.diff | clean -p1 | PASS: STORMWARM_PROBE worst_before 0.3 ms, worst_after_strike 17.8 ms, frames_over_50 0, strikes |
| CRV17B/13 | crv17b_13_hangarstrip.diff | clean -p1 | PASS: G13 PASS |
| CRV17B/14 | 14_coyoteboard_v70.diff | clean -p1 | ART: seats come from the vehicle model; FAIL in cloud as the item README says (owed on laptop/PC) |
| CRV17B/14 | 14b_famboard_exitfix.diff | clean -p1 | ART: seats come from the vehicle model; FAIL in cloud as the item README says (owed on laptop/PC) |
| CRV17B/14 | 14c_famboard_hold_roles_why.diff | clean -p1 | ART: seats come from the vehicle model; FAIL in cloud as the item README says (owed on laptop/PC) |
| CRV17B/15 | 15_boostfx_v70.diff | clean -p1 | PASS: BOOSTFX: PASS (0) switch  |
| CRV17B/16 |  | NO PATCH | - |
| CRV17B/17 | crv17b_17_precut.diff | clean -p1 | no gauge in patch |
| CRV17C/A1 | A1_remotewatch_v70.diff | clean -p1 | PASS: REMOTEWATCH RESULT PASS |
| CRV17C/A2 | A2_beaconfirst_v70_on_8d973774.diff | clean -p1 | PASS: BEACONFIRST RESULT PASS |
| CRV17C/A3 | A3_heldtoken_v70_on_8d973774.diff | clean -p1 | PASS: HELDTOKEN RESULT PASS |
| CRV17C/A4 | A4_frozenfix_v70.patch | clean -p1 | PASS: FROZENFIX RESULT PASS |
| CRV17C/A5 |  | NOT IN TREE | - |
| CRV17C/A6 | A6_a6fix_v70.diff | clean -p1 | PASS: A6FIX RESULT PASS |
| CRV17C/B1 |  | NO PATCH | - |
| CRV17C/B2 | B2_respawnsync_v70_on_8d973774.diff | clean -p1 | PASS (run_pair.sh, without flat stand-in .r16 heights; red off FAIL LOCAL). With the stand-in heights it FAILs on spawn distance, a cloud setup artifact |
| CRV17C/B3 | B3_lanhog_gauge.patch | clean -p1 | PASS: LANHOG RESULT PASS |
| CRV17C/B4 |  | NO PATCH | - |
| CRV17C/B5 | B5_stall50_with_gauge_on_8d973774.diff | clean -p1 | PASS (--arm=slowlevel --control=stall50: stall 50.0, lowest 57 m/s). regpack keep_climb PASS with the KEEPCLIMB pilot gauge (9cdeed6c) |
| CRV17C/B6 | crv17c_b6_gauge.diff | clean -p1 | FAIL on 8d973774+v3 (needs shellair_v70 from main 895bbfae); PASS on 895bbfae+v3 |
| CRV17C/B7 |  | NOT IN TREE | - |
| CRV17C/C1 |  | NO PATCH | - |
| CRV17C/C2 | C2_swgap_gauges_part1.patch | clean -p1 | PASS: HOVERTRIM RESULT PASS / LABELFIX RESULT PASS / ONEGEE RESULT PASS / SHIPCOLL RESULT PASS / TANKFOLLOW RESULT PASS / DESSPLIT2 RESULT PASS |
| CRV17C/C2 | C2_swgap_gauges_part2.patch | clean -p1 | PASS: HOVERTRIM RESULT PASS / LABELFIX RESULT PASS / ONEGEE RESULT PASS / SHIPCOLL RESULT PASS / TANKFOLLOW RESULT PASS / DESSPLIT2 RESULT PASS |
| CRV17C/E1 | E1_drivewall_v70_on_8d973774.diff | 3way | PASS: DRIVEWALL RESULT PASS rows=6 |
| CRV17C/E2 | crv17c_e2_airhit.diff | clean -p1 | FAIL on 8d973774+v3 (bull, spoof_heavy need shellair_v70); PASS on 895bbfae+v3 |
| CRV17C/E2 | crv17c_e2_crv17json_doc.diff | clean -p1 | FAIL on 8d973774+v3 (bull, spoof_heavy need shellair_v70); PASS on 895bbfae+v3 |
| CRV17C/E3 | E3_navbakesafe_v70_on_8d973774.diff | clean -p1 | PASS: NAVBAKESAFE RESULT PASS |
| CRV17C/E4 | E4_seatrace_v70.patch | clean -p1 | PASS: SEATRACE RESULT PASS |
| CRV17C/E5 | E5_corrloss_gauge_only.diff | clean -p1 | PASS: CORRLOSS RESULT PASS |
| CRV17C/E6 | E6_gauge_on_A6.diff | clean -p1 | PASS: SNAPPREV-GAUGE PASS (5/5 rows) switch netlast_v70 on |
| CRV17C/E7 | crv17c_e7_crv17json_doc.diff | clean -p1 | PASS: E7_RESULT PASS |
| CRV17C/E7 | crv17c_e7_snaponce.diff | clean -p1 | PASS: E7_RESULT PASS |
| CRV17C/E8 | E8_friendpack_v70_on_8d973774.diff | clean -p1 | PASS (FP_ROW=noreplace) |
| CRV17C/E9 | E9_saveblobsha_v70.patch | clean -p1 | PASS: SAVEBLOBSHA RESULT PASS |
| CRV17C/F1 | crv17c_f1_crv17json_doc.diff | clean -p1 | PASS: F1_RESULT PASS |
| CRV17C/F1 | crv17c_f1_stalecap.diff | clean -p1 | PASS: F1_RESULT PASS |
| CRV17C/F2 | F2_loadgate_v70_on_8d973774.diff | clean -p1 | PASS (rows=4, with the README env: preload/warmsweep/firstshot/wfxwarm off) |
| CRV17C/F3 | F3_tacsort_v70_on_8d973774.diff | clean -p1 | PASS: TACSORT RESULT PASS |
| CRV17C/F4 | F4_farhitnow_v70_on_8d973774.diff | clean -p1 | PASS: FARHITNOW-GAUGE PASS (3/3 rows) switch on |
| CRV17C/F5 | F5_camcast_v70_on_8d973774.diff | clean -p1 | PASS: CAMCAST RESULT PASS |
| CRV17C/F6 | crv17c_f6_crv17json_doc.diff | clean -p1 | PASS: F6_RESULT PASS |
| CRV17C/F6 | crv17c_f6_sweepfast.diff | clean -p1 | PASS: F6_RESULT PASS |
| CRV17C/F7 | F7_longray_v70_on_8d973774.diff | clean -p1 | PASS: LONGRAY verdict=PASS |
| CRV17C/F8 | F8_brainrace_gauge.patch | clean -p1 | no gauge in patch |
| CRV17C/F9 | foldforce_v70.diff | clean -p1 | PASS: FOLDFORCE PASS (0 bad) |
| CRV17C/F10 | perid_v70.diff | clean, crv17b_c2.json excluded + perid_v70 flag added (I2 rule) | PASS: PERID PASS (0 bad) |
| CRV17C/F11 | F11_jetkeep_v70_veltrace_on_8d973774.diff | clean -p1 | PASS (REACH_VELTRACE=1 --arm=vt_demo --craft=sabre: 0 clobbers) |
| CRV17C/G1 |  | NOT IN TREE | - |
| CRV17C/G2 | G2_testexit_on_8d973774.diff | clean -p1 | no gauge in patch |
| CRV17C/G3 |  | NOT IN TREE | - |
| CRV17C/I1 |  | NO PATCH | - |
| CRV17C/I2 |  | NOT IN TREE | - |
| CRV17C/I3 | crv17c_i3_envgate.diff | clean -p1 (NOT in v3: tooling only, tools/v70/cut/envgate.py + tests/crv17c/i3_envgate.py) | no gauge in patch |
| CRV17C/I4 | I4_opclash_gate.patch | clean -p1 | no gauge in patch |
| CRV17C/I5 | (the whole stack itself, v3 61f92b37) | checked as the tree under test: = this per-item stack | see top |
| CRV17C/I6 |  | NO PATCH | - |
| CRV17C/I7 |  | NO PATCH | - |
| CRV17C/I8 |  | NO PATCH | - |
| CRV17C/I9 | I9_oldsave_gauge_on_8d973774.diff | clean -p1 | NOT RUN HERE: needs saves written by the old trees first (write_old.gd); item own run PASS 8/8 |
| CRV17C/I10 |  | NO PATCH | - |
| CRV17C/I11 |  | NO PATCH | - |
| CRV17C/I12 |  | NO PATCH | - |
| CRV17C/I13 | I13_errpath_scan_on_8d973774.diff | clean -p1 | no gauge in patch |
| CRV17C/I14 |  | NO PATCH | - |
| CRV17C/J1 |  | NO PATCH | - |
| CRV17C/J2 |  | NO PATCH | - |
| CRV17C/J3 |  | NO PATCH | - |
| CRV17C/J4 |  | NO PATCH | - |
| CRV17C/J7 |  | NO PATCH | - |
| CRV17C/J10 |  | NO PATCH | - |
| CRV17C/J11 |  | NO PATCH | - |
