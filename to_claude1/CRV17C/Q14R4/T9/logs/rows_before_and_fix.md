| rule | file:line (before) | what was done |
|---|---|---|
| FAILEXIT0 | tests/client/test_orders.gd:115 | fixed: `quit(0 if (failures.is_empty()) else 1)` |
| FAILEXIT0 | tests/client/test_playrules.gd:428 | fixed: `quit(0 if (failures.is_empty()) else 1)` |
| FAILEXIT0 | tests/client/test_recorder.gd:59 | fixed: `quit(0 if (failures.is_empty()) else 1)` |
| FAILEXIT0 | tests/client/test_threaded_scene.gd:257 | fixed: `quit(0 if (failures.is_empty()) else 1)` |
| FAILEXIT0 | tests/environment/test_env_assets.gd:97 | fixed: `quit(0 if (failures.is_empty()) else 1)` |
| FAILEXIT0 | tests/environment/test_env_field.gd:72 | fixed: `quit(0 if (failures.is_empty()) else 1)` |
| FAILEXIT0 | tests/environment/test_env_geography.gd:141 | fixed: `quit(0 if (failures.is_empty()) else 1)` |
| FAILEXIT0 | tests/environment/test_env_render.gd:99 | fixed: `quit(0 if (failures.is_empty()) else 1)` |
| FAILEXIT0 | tests/environment/test_env_schema.gd:58 | fixed: `quit(0 if (failures.is_empty()) else 1)` |
| FAILEXIT0 | tests/merge021/c1_slice_flight.gd:131 | fixed: `quit(0 if (fails == 0) else 1)` |
| FAILEXIT0 | tests/merge021/s2_lab.gd:103 | fixed: `quit(0 if bad == 0 else 1)` |
| FAILEXIT0 | tests/operational/test_coarse.gd:82 | fixed: `quit(0 if (failures.is_empty()) else 1)` |
| FAILEXIT0 | tests/operational/test_interleave.gd:114 | fixed: `quit(0 if (_failed == 0) else 1)` |
| FAILEXIT0 | tests/operational/test_ledger.gd:74 | fixed: `quit(0 if (failures.is_empty()) else 1)` |
| FAILEXIT0 | tests/strategic/test_development.gd:46 | fixed: `quit(0 if (failures.is_empty()) else 1)` |
| FAILEXIT0 | tests/strategic/test_economy.gd:37 | fixed: `quit(0 if (_fails == 0) else 1)` |
| FAILEXIT0 | tests/v47_1/test_shield_wall.gd:67 | fixed: `quit(0 if (failures.is_empty()) else 1)` |
| FAILEXIT0 | tests/v52/test_cis_peaks.gd:173 | fixed: `quit(0 if (fails.is_empty()) else 1)` |
| FAILEXIT0 | tests/v52/test_departure.gd:213 | fixed: `quit(0 if (fails.is_empty()) else 1)` |
| FAILEXIT0 | tests/v52/test_funstatscount.gd:86 | fixed: `quit(0 if (fails.is_empty()) else 1)` |
| FAILEXIT0 | tests/v52/test_funstatshash.gd:81 | fixed: `quit(0 if (fails.is_empty()) else 1)` |
| FAILEXIT0 | tests/v52/test_replay_wreckx.gd:137 | fixed: `quit(0 if (fails.is_empty()) else 1)` |
| FAILEXIT0 | tests/v53/test_dm27.gd:65 | fixed: `quit(0 if (fails.is_empty()) else 1)` |
| TAILEXIT | tests/v54/run_spots.sh:13 | opt-out: relay runner: prints each row's own verdict from its log (control rows are expected FAIL), |
| FAILEXIT0 | tests/v58/test_hashcap.gd:80 | fixed: `quit(0 if (fails.is_empty()) else 1)` |
| FAILEXIT0 | tests/v59/l4b/test_newshapes.gd:97 | fixed: `quit(0 if (fails > 0 if control != "" else fails == 0) else 1)` |
| FAILEXIT0 | tests/v59/l4b/test_onebuilder.gd:349 | fixed: `quit(0 if (fails > 0 if control != "" else fails == 0) else 1)` |
| FAILEXIT0 | tests/v59/l4b/test_samescenes.gd:85 | fixed: `quit(0 if (fails > 0 if control != "" else fails == 0) else 1)` |
| FAILEXIT0 | tests/v59/test_nostall.gd:125 | fixed: `quit(0 if (nf > 0 if control != "" else nf == 0) else 1)` |
| SILENTSKIP | tests/v59/test_npcdoors.gd:514 | fixed: `print("NPCDOORS: SKIP 0 checks judged (feel arm %s, %d runs)" % [arm, runs.size()])` |
| FAILEXIT0 | tests/v59/test_npcdoors.gd:517 | fixed: `print("NPCDOORS: SKIP 0 checks judged (feel arm %s, %d runs)" % [arm, runs.size()])` |
| SKIPUNCOUNTED | tests/v59/test_npcseats.gd:503 | fixed: `_skips += 1` |
| FAILEXIT0 | tests/v60/mapfix_a/test_mapfix.gd:229 | fixed: `quit(0 if (fails > 0 if control != "" else fails == 0) else 1)` |
| FAILEXIT0 | tests/v60/mapfix_b/test_bayopen.gd:197 | fixed: `quit(0 if (red if control != "" else fails == 0) else 1)` |
| FAILEXIT0 | tests/v60/mapfix_b/test_offfloor.gd:129 | fixed: `quit(0 if (red if control != "" else fails == 0) else 1)` |
| FAILEXIT0 | tests/v63/memory/memage.gd:49 | fixed: `quit(0 if (not fails.is_empty() if control != "" else fails.is_empty()) else 1)` |
| SILENTSKIP | tests/v64/chk_detfix/offs.gd:84 | opt-out: recorder: the normal end after 40 s of samples, no verdict |
| SILENTSKIP | tests/v64/detfix/offs_opt.gd:98 | opt-out: recorder: the normal end after 40 s of samples, no verdict |
| TAILEXIT | tests/v64/feel2r/run_one.sh:18 | opt-out: relay runner: prints each row's own verdict from its log (control rows are expected FAIL), |
| TAILEXIT | tests/v64/guns/run_arms.sh:12 | opt-out: relay runner: prints each row's own verdict from its log (control rows are expected FAIL), |
| TAILEXIT | tests/v65/vehc/run_vehc.sh:22 | fixed: `[ -z "$dfail$ffail" ] // exit 1` |
| SILENTSKIP | tests/v66/crash/bake_crash.gd:92 | opt-out: BAKE_SHAPES_ONLY is an info mode (prints the shape kinds), not a verdict run |
| TAILEXIT | tests/v66bfflight/run_unit.sh:9 | opt-out: relay runner: prints each row's own verdict from its log (control rows are expected FAIL), |
| TAILEXIT | tests/v66crash/crashcontact_gauge.sh:29 | fixed: `[ "$sl$sc$rk" = PASSPASSPASS ] // exit 1` |
| SILENTSKIP | tests/v66desert/crowd_still.gd:82 | opt-out: stills tool: the normal end after the last shot, no verdict |
| FAILEXIT0 | tests/v66desert/parse_check.gd:7 | fixed: `var bad := 0` |
| SILENTSKIP | tests/v66desert/probe_vulfly.gd:126 | opt-out: VULFLY_AB is an A/B readout mode, no verdict |
| FAILEXIT0 | tests/v66desert/rim_drives.gd:315 | fixed: `_row("RIMTN-REACH: %s (%d of %d vehicles not within 40 m of the far goal)%s" % ["PASS" if cross_bad == 0 and m` |
| TAILEXIT | tests/v66desert/run_all.sh:38 | fixed: `BAD=0` |
| SILENTSKIP | tests/v66desert/storm_game_frames.gd:51 | opt-out: frames tool: the storm-off arm saves the plain frame for the off-path comparison, no verdi |
| FAILEXIT0 | tests/v66desert/storm_sight.gd:160 | fixed: `quit(0 if fails == 0 else 1)` |
| SILENTSKIP | tests/v66desert/storm_timing2.gd:102 | opt-out: timing readout: the normal end after the last plan row, no verdict |
| SILENTSKIP | tests/v66desert/storm_timing2.gd:127 | opt-out: timing readout: the normal end after the last plan row, no verdict |
| FAILEXIT0 | tests/v66desert/test_epick.gd:58 | fixed: `quit(1); return` |
| FAILEXIT0 | tests/v66desert/test_tacorders.gd:136 | fixed: `quit(1)` |
| FAILEXIT0 | tests/v66desert/test_walldrop.gd:53 | fixed: `quit(1); return` |
| FAILEXIT0 | tests/v66deslight/test_deslight.gd:86 | fixed: `quit(0 if (judged_ok and ok_old and ok_back) else 1)` |
| SKIPUNCOUNTED | tests/v66gl/probe_gl.gd:780 | fixed: `_skips += 1` |
| SKIPUNCOUNTED | tests/v66l2/probe_l2.gd:232 | fixed: `print("L2PROBE SKIPS %d (rows not judged: see the SKIP lines; a PASS above covers only the judged rows)" % _sk` |
| SKIPUNCOUNTED | tests/v66rf/probe_rf.gd:145 | fixed: `_skips += 1` |
| FAILEXIT0 | tests/v66skin/probe_shadowlook.gd:152 | fixed: `quit(0 if ok else 1)` |
| SKIPUNCOUNTED | tests/v66tr/probe_tr.gd:139 | fixed: `_skips += 1` |
| TAILEXIT | tests/v66vehsweep/cpfollow_gauge.sh:24 | fixed: `[ "$ok" = PASS ] // exit 1` |
| SILENTSKIP | tests/v67net_core/net_core.gd:128 | fixed: `_row("NETCORE FAIL: net is off")` |
| FAILEXIT0 | tests/v67net_core/net_core.gd:185 | fixed: `_row("NETCORE FAIL: net is off")` |
| TAILEXIT | tests/v67s4_rim/run_rim.sh:17 | opt-out: relay runner: prints each row's own verdict from its log (control rows are expected FAIL), |
| SKIPUNCOUNTED | tests/v68/oldmodel/oldmodel_v68_probe.gd:58 | fixed: `_skips += 1` |
| SKIPUNCOUNTED | tests/v68elevup/elevup_clip.gd:69 | fixed: `_skips += 1` |
| SKIPUNCOUNTED | tests/v68elevup/elevup_gauge.gd:190 | fixed: `print("ELEVUP SKIPS %d (rows not judged: see the SKIP lines; a PASS above covers only the judged rows)" % _ski` |
| FAILEXIT0 | tests/v68labelfix/ri_labelfix.gd:40 | fixed: `quit(1)` |
| SKIPUNCOUNTED | tests/v68pelmerge/unit_pelmerge_hull.gd:177 | fixed: `_skips += 1` |
| SILENTSKIP | tests/v70deathsnd/probe_deathsnd.gd:299 | fixed: `_skips += 1` |
| SKIPUNCOUNTED | tests/v70deathsnd/probe_deathsnd.gd:238 | fixed: `_skips += 1` |
| SILENTSKIP | tests/v70gearlow/probe_gearlow.gd:262 | fixed: `print("GEARLOW: SKIP gauge not judged (GEARLOW_ONLYCRASH readout: 3 crash rows, 0 gauge rows)")` |
| SKIPUNCOUNTED | tests/v70hawkfix/probe_hawkfix.gd:212 | fixed: `_skips += 1` |
| SKIPUNCOUNTED | tests/v70holdwalk/hold_pair.gd:108 | fixed: `print("HOLDPAIR SKIPS %d (rows not judged: see the SKIP lines; run.sh reads the verdict rows)" % _skips)` |
| FAILEXIT0 | tests/v70i132bench/hookcost.gd:136 | fixed: `quit(0 if (dms < 0.5) else 1)` |
| TAILEXIT | tests/v70nospirit/run.sh:20 | fixed: `[ "$r22" = 0 ] // exit 1; exit $rc` |
| TAILEXIT | tests/v70offrows/lanflags.sh:28 | fixed: `[ "$n" = 3 ] // exit 1` |
| TAILEXIT | tests/v70perfload/run.sh:17 | fixed: `exit $bad` |
| SKIPUNCOUNTED | tests/v70ringcover/ri_ringcover.gd:44 | fixed: `_skips += 1` |
| FAILEXIT0 | tests/v70seatrole/g_seatrole.gd:98 | fixed: `quit(0 if (bad == 0) else 1)` |
| SILENTSKIP | tests/v70wreckdig/bounce_phys.gd:96 | opt-out: diag tool: the normal end after the last job, no verdict |
| FAILEXIT0 | tests/x20/test_doctrine.gd:94 | fixed: `quit(0 if (failures.is_empty()) else 1)` |
| FAILEXIT0 | tests/x20/test_sameseed.gd:70 | fixed: `quit(0 if (_fails == 0) else 1)` |
| FAILEXIT0 | tests/x20/test_stagger_range.gd:76 | fixed: `quit(0 if (failures.is_empty()) else 1)` |
| FAILEXIT0 | tests/x28i2/test_defpivot.gd:120 | fixed: `quit(0 if (failures.is_empty()) else 1)` |
