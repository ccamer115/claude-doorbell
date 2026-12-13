| switch | area | status after I12 | where exercised today (C2) |
|---|---|---|---|
| aggro_squad_v66 | damage | bulk sweep only | tests/v66aggro/fold_gate_j96.gd tools/fold_j96_v66.py |
| aibudget_rays_v66 | damage | bulk sweep only | tests/v66aggro/fold_gate_j96.gd |
| bfboard_v66 | flight | bulk sweep only | tests/v66bfflight/probe_v8.gd tests/v66bfflight/run_bfflight_tests.gd |
| bfcamlag_v66 | flight | GAUGE I12 tests/v70swgap2/bfcamlag.gd (ON 0.00 m swing PASS; --control=off 1.97 m FAIL) |  |
| bfground_v66 | flight | bulk sweep only | tests/golden/data/wave_schedule.json tests/v66bfflight/run_bfflight_tests.gd tools/patch_g |
| bfwalkin_v66 | flight | bulk sweep only | tests/v66bfflight/probe_v8.gd tests/v66bfflight/run_bfflight_tests.gd |
| bfwalkinpilot_v66 | flight | bulk sweep only | tests/v66bfflight/probe_v8.gd tests/v66bfflight/run_bfflight_tests.gd |
| cobraground_v66 | damage | NO TEST |  |
| cobralock_v66 | damage | bulk sweep only | tests/v66deslight/row_env.sh |
| cpwarm_v66 | other | bulk sweep only | tests/v66deslight/row_env.sh |
| craftground_v66 | flight | probe_l2 --only=ground: art-gated like lean: PC row | tests/v66l2/probe_l2.gd |
| craftguns_v66 | flight | probe_l2 --only=craftgun: art-gated: PC row | tests/v66l2/probe_l2.gd |
| crashctl_v66 | flight | GAUGE I12 tests/v70swgap2/crashctl.gd (ON PASS 6/6; env off FAIL: Pelican holds height with S, Sabre W no faster) | tests/v66bfflight/run_bfflight_tests.gd |
| crashfx_v66 | flight | fire/smoke stamps: needs a renderer/eye check (PC clip) |  |
| crashsurv_v66 | flight | test_crash arms rule/wreck read FAIL even ON in the cloud (stale vs later crash rules + no art): owed a fresh gauge on the PC |  |
| crashwarm_v66 | flight | NO TEST |  |
| desfarhit_v66 | damage | bulk sweep only | tests/v66/crash/clip_desert.gd tests/v66/crash/pattern_desert.gd tests/v66/crash/repro_exi |
| desfps_v66 | other | NO TEST |  |
| desscale_v66 | other | bulk sweep only | tests/v66desert/hills_all.sh tests/v66desert/hills_perf.sh tests/v66desert/hills_runs.sh t |
| dessplit2_v66 | other | NO TEST |  |
| desstorm_calm_v66 | other | NO TEST |  |
| deswarm_v66 | other | bulk sweep only | tests/v66desert/c2_anvil_perf.gd tests/v66desert/hills_all.sh tests/v66desert/hills_perf.s |
| fallfix_v64 | flight | ci row / old probe only | ci/verify.sh tests/operational/test_old_model.gd tools/v61/squad/p607.gd |
| ffx02_trebuchet_e2_merge_v66 | other | no literal reader in any .gd (may be composed; I3 envgate saw it as read): check by hand | tests/operational/test_old_model.gd |
| hovertrim_v68 | flight | C2 gauge added; on() folded true (I3): data flag inert |  |
| insideboard_v66 | damage | NO TEST |  |
| jetstall_onegee_v68 | flight | GAUGE ADDED (C2) |  |
| kpost_v63 | flight | ci row / old probe only | ci/v63_rows/kpost.txt ci/verify.sh tests/operational/test_old_model.gd |
| labelfix_v68 | other | GAUGE ADDED (C2) |  |
| leanacc_v66 | flight | probe_l2 --only=lean has the env red, but craft never seat in the cloud (no art): PC row | tests/v66l2/probe_l2.gd |
| lightdoor_v61 | other | ci row / old probe only | ci/v61_rows/lightdoor-a.txt ci/v61_rows/ship-a.txt ci/verify.sh tests/operational/test_old |
| livemerge_v66 | other | bulk sweep only | tools/fold_ffx02_v66.py |
| lsstrip_v66 | other | NO TEST |  |
| navguard_v60 | other | ci row / old probe only | ci/core_sections_v551.txt ci/v60_rows/fix1.txt ci/v60_rows/squad.txt ci/verify.sh ... |
| onereticle_v67 | other | bulk sweep only | tests/operational/test_old_model.gd |
| pathstep_v63 | other | bulk sweep only | tests/operational/test_old_model.gd tools/diag/r7wave.gd tools/v63/r7hidden.gd tools/v63/r |
| pelcrab_v66 | flight | probe_l2 --only=crab: art-gated: PC row | tests/v66l2/probe_l2.gd |
| plasmaflip_v67 | damage | bulk sweep only | tests/operational/test_old_model.gd |
| playerbody_v66 | other | NO TEST |  |
| requisition_v65 | other | ci row / old probe only | ci/verify.sh tools/v65/vehu/run_final.sh tools/v65/vehu/run_regress.sh |
| rmfix_v65 | other | ci row / old probe only | ci/verify.sh |
| s4gplate_v67 | other | bulk sweep only | tests/operational/test_old_model.gd |
| s4grim_v67 | other | bulk sweep only | tests/operational/test_old_model.gd |
| s4gskip_v67 | other | bulk sweep only | tests/operational/test_old_model.gd |
| s4gsquads_v67 | other | bulk sweep only | tests/operational/test_old_model.gd |
| s4gstart_v67 | other | bulk sweep only | tests/golden/g_flight_tape.gd tests/operational/test_old_model.gd |
| shipcoll_v68 | damage | GAUGE ADDED (C2) |  |
| spbpaint_v66 | other | bulk sweep only | tests/v66deslight/row_env.sh |
| survpad_v67 | other | bulk sweep only | tests/operational/test_old_model.gd |
| tankfollow_v68 | other | GAUGE ADDED (C2) |  |
| tilefast_v66 | other | plain code since 12 Dec (I3): data flag inert |  |
| towercoll_v68 | damage | bulk sweep only | tests/v68groundsweep/gsweep.gd tools/v68/towercoll/towercoll_fit.py |
| turnhold_route_cause_v63 | flight | bulk sweep only | tests/operational/test_old_model.gd |
| turnhold_v63 | flight | bulk sweep only | tests/operational/test_old_model.gd tools/diag/r7wave.gd tools/v63/r7hidden.gd tools/v63/r |
| vehflat_v66 | other | bulk sweep only | tests/v66desert/probe_ghost.gd tests/v66desert/probe_vulfly.gd tests/v66desert/probe_vullo |
| vehsweep_edge_v66 | other | bulk sweep only | tests/v66deslight/row_env.sh tests/v66vehsweep/vehsweep_check.gd |
| vehsweep_exit_v66 | other | bulk sweep only | tests/v66deslight/row_env.sh tests/v66vehsweep/clip_sweep.gd |
| vehsweep_speed_v66 | flight | GAUGE I12 tests/v70swgap2/vehspeed.gd (ON 9/9 at Costa speeds PASS; env off 9/9 FAIL) | tests/v66deslight/row_env.sh tests/v66vehsweep/clip_speed.gd |
| vehsweep_susp_v66 | other | bulk sweep only | tests/v66deslight/row_env.sh tests/v66vehsweep/clip_sweep.gd |
| vehsweep_torch_v66 | other | bulk sweep only | tests/v66deslight/row_env.sh |
| vehsweep_trail_v66 | other | bulk sweep only | tests/v66vehsweep/vehsweep_check.gd |
| wfxshare_v66 | damage | bulk sweep only | tests/v66desert/probe_ghost.gd tests/v66desert/probe_vulfly.gd tests/v66desert/probe_vullo |
| wrecknav_v66 | damage | GAUGE I12 = test_crash.gd --arm=nav, red env REACH_WRECKNAV_V66=off (ON PASS; off FAIL NAV-ADD, NAV-REMOVE) |  |
| zkeep2_v67 | flight | FOLDED: s4fix.gd FOLDED const, no env, no data flag (Step 6d). Not a switch any more: drop from the list | tests/operational/test_old_model.gd tests/v68/ri_flight/README.md tests/v68/ri_flight/ri_f |
