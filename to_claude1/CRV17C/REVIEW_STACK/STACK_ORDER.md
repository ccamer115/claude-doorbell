# REVIEW STACK on PC main fec5a422 (Claude2, every diff delivered today) - order, sha, owner, switches

Tree: clean fec5a422 (cloud commit 9bf6f076) + the commits below in order. Combined diff: REVIEW_STACK_on_fec5a422.diff. Gates: GATES.md.
Result: APPLIED (git apply clean), APPLIED_3WAY, MERGED (hand merge: the source diff conflicts after earlier items; the commit is the merged form), STACK FIX (gate fixes made here), REVERTED.

| # | commit | item (owner) | result | src sha | switches ON | switches OFF | flags removed | size | source diff |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 41634dff | RS 1 Harden network play (DUPKEYS) (d2af2ceb) | APPLIED | d2af2ceb |  |  |  | 2f, 165, 16 | DUPKEYS/fec5a422/DUPKEYS_green_on_main_fec5a422.diff |
| 2 | 5cfe346a | RS 2 Stack thread (GATES 1) (8fe20395) | APPLIED | 8fe20395 |  |  |  | 1f, 216 | CRV04/D/GATES_fec5a422/1_swreg_24_entries_on_fec5a422.diff |
| 3 | 442ecd9e | RS 3 Stack thread (GATES 2) (e498d54f) | APPLIED | e498d54f |  |  |  | 1f, 22, 1 | CRV04/D/GATES_fec5a422/2_playsafe_savesafe_readers_on_fec5a422.diff |
| 4 | 25f21db7 | RS 4 Q8 05 seatrole (1d6ce854) | APPLIED | 1d6ce854 | seatrole_v70 |  |  | 7f, 201 | QUEUE_NEXT/Q8/rebase_fec5a422/05_seatrole_v70_on_fec5a422.diff |
| 5 | 8faa593b | RS 5 Q13 01 aidiff (0e7ca114) | APPLIED | 0e7ca114 | aidiff_v70 |  |  | 5f, 289, 5 | QUEUE_NEXT/Q13/01_aidiff_v70_on_3b73c817.diff |
| 6 | 29da7eb9 | RS 6 Q13 02 aipulse (24340766) | APPLIED | 24340766 | aipulse_v70 |  |  | 4f, 244, 1 | QUEUE_NEXT/Q13/rebase_fec5a422/02_aipulse_v70_on_fec5a422_01.diff |
| 7 | 4a2f1e0d | RS 7 Q13 03 aitells (8175e9d5) | APPLIED | 8175e9d5 | aitells_v70 |  |  | 6f, 286, 2 | QUEUE_NEXT/Q13/03_aitells_v70_on_02.diff |
| 8 | 64c92f7c | RS 8 Q13 04 bench (14514b39) | APPLIED | 14514b39 |  |  |  | 1f, 84 | QUEUE_NEXT/Q13/04_q13_micro_bench_tests_only.diff |
| 9 | d908610e | RS 9 Q29 vsnapchunk (592d95f6) | APPLIED | 592d95f6 | vsnapchunk_v70 |  |  | 4f, 185, 10 | QUEUE_NEXT/Q29/Q29_vsnapchunk_v70_on_3b73c817.diff |
| 10 | ce509e03 | RS 10 R9 (i132/i135 AI) (11641128) | APPLIED_3WAY | 11641128 | fogdark_v70, friendreact_v70, heatmap_v70, hurtswing_v70, moralebreak_v70, nearmiss_v70, ridgeline_v70, tacflyer_v70, tackey_v70, widefront_v70 |  |  | 42f, 2428, 2 | RED/R9/rebase_fec5a422/R9_ALL_no_i115_on_main_fec5a422.diff |
| 11 | ba8d9fc1 | RS 11 Stack thread FOLD1 (5cd924e9) | APPLIED | 5cd924e9 |  |  | astra_craft_i2_v58, astra_trails3d_v58, choppergrip_v66, citysmall_v66, desfarhit_v66, dessplit2_v66, feelbloom_v64, groundskin_v66, guns_v64, headref_v572, hitmark_all_v58, hulls_i2_v58, nearhangar_v571, night_loss_v58, night_pace_v58, npc_fight_v58, outpost_l1_fit_v58, pelsite_walk56_v66, pelsitepaint_v66, platforms_i2_v58, raids_v58, reach_map_v58, reaim_v572, reloadfill_v64, riflush_v65, sabre_trailpos_v58, strip_refusal_v53, unsc_stations_add_v49, veh2_rounds_v58, vehsweep_trail_v66, wave_fallback_target_v58, wave_scale_v58, weave_v58 | 53f, 64, 538 | CRV04/D/FOLD1/FOLD1_33_on_fec5a422_gates.diff |
| 12 | 41b8fade | RS 12 red thread CHAIN 1 (abf7168f) | APPLIED | abf7168f |  |  |  | 1f, 26 | QUEUE_NEXT/R3_5/R3_5_bench_tests_on_main_fec5a422.diff |
| 13 | 3b33631f | RS 13 red thread CHAIN 2 perfload (611c3007) | APPLIED | 611c3007 | perfload_v70 |  |  | 38f, 236, 72 | QUEUE_NEXT/R3_5/perfload/perfload_v70_on_main_fec5a422.diff |
| 14 | dcaa2029 | RS 14 red thread CHAIN 3 (e3eadb49) | APPLIED | e3eadb49 |  |  | net_v67 | 3f, 23, 12 | CRV04/D/OFF/net_v67/net_v67_remove_deadflag_on_fec5a422+perfload.diff |
| 15 | a4db5068 | RS 15 red thread CHAIN 4 (3415380b) | APPLIED | 3415380b | default, survnet_v68, vehnet_v67 |  |  | 4f, 32, 4 | CRV04/D/OFF/vehnet_v67/vehnet_survnet_ON_on_fec5a422+perfload+net_v67.diff |
| 16 | 522b4f11 | RS 16 red thread CHAIN 5 (38e43388) | APPLIED | 38e43388 |  |  | dev_stutter_v60, restamp_v66, spawnsnap_v66, vehfoot_v66 | 4f, 26, 43 | CRV04/D/OFF/dev_stutter_v60/remove_dead4_on_fec5a422+perfload+net_v67+vehnet_survnet.diff |
| 17 | c4c913da | RS 17 red thread CHAIN 6 (7d0ac296) | APPLIED | 7d0ac296 | clearray_v68, default |  |  | 4f, 61, 3 | CRV04/D/OFF/clearray_v68/clearray_v68_ON_on_fec5a422+chain.diff |
| 18 | 61592f14 | RS 18 red thread CHAIN 7 (5a2050a3) | APPLIED | 5a2050a3 |  |  | helischeme_v2_v66 | 3f, 128, 12 | CRV04/D/OFF/helischeme_v2_v66/helischeme_v2_RETIRE_on_fec5a422+chain.diff |
| 19 | 772c4bb0 | RS 19 red thread CHAIN 8 (f8f26f48) | APPLIED | f8f26f48 |  |  |  | 1f, 22 | CRV04/D/OFF/hourtwo_v58/hourtwo_deadproof_gauge_on_fec5a422+chain.diff |
| 20 | 1bc29d83 | RS 20 red thread CHAIN 9 (a365a9b5) | APPLIED | a365a9b5 |  |  |  | 3f, 51, 1 | QUEUE_NEXT/R2K/triage_redthread/radarseat_on_fec5a422_chain09.diff |
| 21 | ed5a03ca | RS 21 red thread CHAIN 10 (cda231f8) | APPLIED | cda231f8 | hovercamlock_v70 |  |  | 4f, 40, 1 | CRV04/D/OFF/helischeme_v2_v66/hovercamlock/hovercamlock_v70_on_fec5a422_chain10.diff |
| 22 | 2fc83601 | RS 22 R3_1 deadcode (7807a1f9) | APPLIED | 7807a1f9 |  |  |  | 14f, 91, 93 | QUEUE_NEXT/R3_1/DEADCODE_R1_on_fec5a422.diff |
| 23 | 56bdca38 | RS 23 OFF desfront remove (e01e59c0) | APPLIED | e01e59c0 |  |  | desfront_v66 | 5f, 6, 98 | CRV04/D/OFF/desfront_v66/DESFRONT_REMOVE_on_fec5a422_after_R3_1.diff |
| 24 | 4e056dd2 | RS 25 R2I warnscan (413ceb04) | APPLIED | 413ceb04 |  |  |  | 2f, 645 | QUEUE_NEXT/R2I/R2I_warnscan_on_main_fec5a422.diff |
| 25 | b29da498 | RS 26 R2I fix 1 (4fb651e2) | APPLIED_3WAY | 4fb651e2 |  |  |  | 6f, 23, 19 | QUEUE_NEXT/R2I/fix/01_R2I-fix-1-fps-v70-warnings-shadowing-ren.diff |
| 26 | 2428163a | RS 27 R2I fix 2 (ffe662d3) | APPLIED | ffe662d3 |  |  |  | 27f, 29, 36 | QUEUE_NEXT/R2I/fix/02_R2I-fix-2-tests-v70-unused-vars-params-c.diff |
| 27 | cbf7571c | RS 28 R2I fix 3 (556ef4bd) | APPLIED | 556ef4bd |  |  |  | 16f, 54, 36 | QUEUE_NEXT/R2I/fix/03_R2I-fix-3-tests-v70-shadowing-renames-te.diff |
| 28 | 4aa0ebdf | RS 29 R2I fix 4 (5a13eb72) | APPLIED | 5a13eb72 |  |  |  | 1f, 330 | QUEUE_NEXT/R2I/fix/04_R2I-fix-4-warnscan-baseline-tightened-to.diff |
| 29 | 4ebe185b | RS 30 R3_2 exit codes (d6745eed) | APPLIED | d6745eed |  |  |  | 21f, 25, 18 | QUEUE_NEXT/R3_2/R3_2_test_exit_codes_on_main_fec5a422.diff |
| 30 | ca3dfa09 | RS 31 R2D (2e4d9ac0) | APPLIED | 2e4d9ac0 |  |  |  | 1f, 1, 1 | QUEUE_NEXT/R2D/r2d_npc60_has_meta_on_main_fec5a422.diff |
| 31 | 298e5a76 | RS 32 R2J swdoc (27c92359) | APPLIED | 27c92359 |  |  |  | 2f, 1523 | QUEUE_NEXT/R2J/R2J_swdoc_on_fec5a422.diff |
| 32 | 3fdbebd3 | RS 33 R2L tools (8453e749) | APPLIED | 8453e749 |  |  |  | 4f, 130 | QUEUE_NEXT/R2L/R2L_tickcost_tools_on_fec5a422.diff |
| 33 | 3d270b4c | RS 34 R2M wavesane (517875e9) | APPLIED | 517875e9 |  |  |  | 1f, 435 | QUEUE_NEXT/R2M/WAVESANE_on_fec5a422.diff |
| 34 | 862c0e7f | RS 35 R3_3 (480321df) | APPLIED | 480321df |  |  |  | 2f, 807 | QUEUE_NEXT/R3_3/R3_3_exledger_on_fec5a422.diff |
| 35 | 8bc4b5f6 | RS 36 R3_4 (7b762d0b) | APPLIED | 7b762d0b |  |  |  | 1f, 1, 1 | QUEUE_NEXT/R3_4/R3_4_ringstrip_comment_on_fec5a422.diff |
| 36 | 0834db7d | RS 37 R3_6 (105d312a) | APPLIED | 105d312a |  |  |  | 10f, 51, 82 | QUEUE_NEXT/R3_6/R3_6_fold_tokenbucket_netseat_on_fec5a422.diff |
| 37 | 092b3221 | RS 38 R3_8 (85d77b74) | APPLIED | 85d77b74 |  |  |  | 2f, 3, 3 | QUEUE_NEXT/R3_8/R3_8_comment_drift_on_fec5a422.diff |
| 38 | 53f3cfea | RS 39 Q6+R2F ff3mfix carry (d5b24ca3) | APPLIED | d5b24ca3 |  |  |  | 8f, 891, 4 | QUEUE_NEXT/R2F/ff3mfix_q6_r2f_cumulative_on_fec5a422.diff |
| 39 | 50daeb7e | RS 40 hudpolish (cce55a99) | APPLIED | cce55a99 | hudpolish_v70 |  |  | 6f, 280, 11 | QUEUE_NEXT/R3_14/build/hudpolish_v70_on_fec5a422.diff |
| 40 | 30741fd6 | RS 41 stallpair (5d8f92c2) | APPLIED | 5d8f92c2 | stallpair_v70 |  |  | 8f, 127, 1 | QUEUE_NEXT/Q20/stallpair/stallpair_v70_on_main_fec5a422.diff |
| 41 | ac730eea | RS 42 beetlewalk (336b162d) | APPLIED | 336b162d | beetlewalk_v70 |  |  | 7f, 682, 6 | HAWKBEETLE/BEETLE/BEETLEWALK_v70_on_main_fec5a422.diff |
| 42 | 99b15ce3 | RS 43 hawkfloat (8dea04d4) | APPLIED | 8dea04d4 | hawkfloat_v70 |  |  | 6f, 770, 1 | HAWKBEETLE/HAWK/HAWKFLOAT_on_fec5a422.diff |
| 43 | 6f8c18ab | RS 44 hawk J30 flip (7a4d1c05) | APPLIED | 7a4d1c05 | hawkfix_v70, mothfx_v70 |  |  | 3f, 160, 5 | HAWKBEETLE/HAWK/J30_FLIP_hawkfix_all_mothfx_on_fec5a422.diff |
| 44 | 096d8915 | RS 46 hawkfloat v2 (0688c836) | APPLIED | 0688c836 |  |  |  | 1f, 94, 4 | HAWKBEETLE/HAWK/laptop_triage/PROBE_V2_focus_spot_wire_diag_after_HAWKFLOAT.diff |
| 45 | 062eb68c | RS 48 OFF blindarms3 (e283e003) | APPLIED | e283e003 |  |  |  | 5f, 12, 20 | CRV04/D/OFF/DEADFLAGS_v58/blindarms3_after_deadflags6.diff |
| 46 | 4c431637 | RS 49 OFF aaridge (95e01934) | APPLIED | 95e01934 | aaridge_v68 |  |  | 1f, 2, 2 | CRV04/D/OFF/aaridge_v68/aaridge_v68_ON_on_fec5a422.diff |
| 47 | ab4acb8e | RS 51 OFF badger_r9 (6db45ad8) | APPLIED | 6db45ad8 | badger_r9_v68 |  |  | 8f, 279, 13 | CRV04/D/OFF/badger_r9_v68/badger_r9_v68_ON_R10_on_fec5a422.diff |
| 48 | 803ff9cc | RS 52 OFF bastion (b545e586) | APPLIED | b545e586 | bastionaa_v70, bastiondrive_v70, bastionnav_v70, default |  |  | 2f, 9, 9 | CRV04/D/OFF/bastiondrive_v70/BASTION_ON_on_fec5a422.diff |
| 49 | 8a43e753 | RS 53 OFF beamlook remove (e5e56609) | APPLIED | e5e56609 |  |  | beamlook_v66 | 4f, 3, 21 | CRV04/D/OFF/beamlook_v66/beamlook_v66_REMOVE_on_fec5a422.diff |
| 50 | 978ab3e2 | RS 54 OFF bfinterp retire (484a989d) | APPLIED | 484a989d |  |  | bfinterp_v66 | 7f, 2, 29 | CRV04/D/OFF/bfinterp_v66/retire/bfinterp_v66_RETIRE_on_main_fec5a422.diff |
| 51 | 5267c5b6 | RS 57 OFF J-80 (b26551e5) | APPLIED | b26551e5 | boltspeed_j80, boltspeed_r2, firerate_r2, lightbolt_j80 |  |  | 6f, 84, 6 | CRV04/D/OFF/boltspeed_j80/j80_all4_ON_on_fec5a422.diff |
| 52 | b279c651 | RS 58 OFF desert4 (d7b0a51c) | APPLIED_3WAY | d7b0a51c | desert_v66, desfarcache_v66, desnav_v66, deswalk_v66 |  |  | 1f, 4, 4 | CRV04/D/OFF/desert_v66/DESERT4_ON_on_main_fec5a422.diff |
| 53 | 7292f044 | RS 59 OFF desfarall (4152e5a6) | APPLIED | 4152e5a6 | desfarall_v70 |  |  | 1f, 2, 2 | CRV04/D/OFF/desfarall_v70/desfarall_v70_ON_on_fec5a422.diff |
| 54 | 1f8e6b4e | RS 60 OFF engglow_sockets (6cd5b26b) | APPLIED | 6cd5b26b | engglow_sockets_v68 |  |  | 3f, 56, 2 | CRV04/D/OFF/engglow_sockets_v68/engglow_sockets_v68_ON_on_main_fec5a422.diff |
| 55 | 9d2ae0c0 | RS 61 OFF enginehold (5c053fb8) | APPLIED | 5c053fb8 | default, enginehold_v67 |  |  | 2f, 3, 3 | CRV04/D/OFF/enginehold_v67/ENGINEHOLD_ON_on_main_fec5a422.diff |
| 56 | 68fa7028 | RS 62 OFF bombard_fx (2254123a) | APPLIED | 2254123a | ffx02_bombard_fx_v66 |  |  | 3f, 50, 1 | CRV04/D/OFF/ffx02_bombard_fx_v66/ffx02_bombard_fx_v66_ON_on_main_fec5a422.diff |
| 57 | e02a9f23 | RS 63 OFF drawbridge_fx remove (f86fe5f5) | APPLIED | f86fe5f5 |  |  | ffx02_drawbridge_fx_v66 | 3f, 1, 12 | CRV04/D/OFF/ffx02_drawbridge_fx_v66/REMOVE_ffx02_drawbridge_fx_v66_on_main_fec5a422.diff |
| 58 | cddcdc0f | RS 64 OFF ffx02_movers (7d698351) | REVERTED(stays OFF till PC row Tue 15 Dec) | 7d698351 | ffx02_movers_v66 |  |  | 1f, 1, 1 | CRV04/D/OFF/ffx02_movers_v66/ffx02_movers_v66_ON_dataflip_on_main_fec5a422.diff |
| 59 | 364413ec | RS 65 OFF trebuchet_merge remove (dc6bd071) | MERGED | dc6bd071 |  |  | ffx02_trebuchet_merge_v66 | 3f, 2, 12 | CRV04/D/OFF/ffx02_trebuchet_merge_v66/REMOVE_ffx02_trebuchet_merge_v66_on_main_fec5a422.diff |
| 60 | dbeafdbe | RS 66 OFF friendline (1fc96511) | APPLIED | 1fc96511 | friendline_v70 |  |  | 2f, 77, 2 | CRV04/D/OFF/friendline_v70/FRIENDLINE_ON_on_fec5a422.diff |
| 61 | 62166074 | RS 67 OFF g5rifles (ba496495) | APPLIED | ba496495 | g5rifles_v68 |  |  | 1f, 2, 2 | CRV04/D/OFF/g5rifles_v68/g5rifles_v68_ON_on_fec5a422.diff |
| 62 | b967b139 | RS 68 OFF gearself (e58c4c39) | APPLIED | e58c4c39 | default, gearself_v66 |  |  | 4f, 69, 4 | CRV04/D/OFF/gearself_v66/GEARSELF_ON_on_main_fec5a422.diff |
| 63 | 2496df11 | RS 69 OFF hudcentre (93db1363) | APPLIED | 93db1363 | hudcentre_v66 |  |  | 1f, 14, 14 | CRV04/D/OFF/hudcentre_v66/hudcentre_v66_ON_on_fec5a422.diff |
| 64 | a93c1d21 | RS 71 OFF jets_nohandover retire (c41523c8) | APPLIED | c41523c8 |  |  | jets_nohandover_v68 | 5f, 7, 21 | CRV04/D/OFF/jets_nohandover_v68/retire/jets_nohandover_v68_RETIRE_on_main_fec5a422.diff |
| 65 | 011e5c25 | RS 74 OFF netcap (aeb7758a) | APPLIED | aeb7758a | default, netcap_v70 |  |  | 2f, 3, 3 | CRV04/D/OFF/netcap_v70/NETCAP_ON_on_main_fec5a422.diff |
| 66 | af87ee94 | RS 77 OFF rockall (5c4ea4d6) | APPLIED | 5c4ea4d6 | rockall_v70 |  |  | 1f, 2, 2 | CRV04/D/OFF/rockall_v70/rockall_v70_ON_on_main_fec5a422.diff |
| 67 | c953d937 | RS 78 OFF seatshadow (e99229ad) | APPLIED | e99229ad | seatshadow_v70 |  |  | 1f, 2, 2 | CRV04/D/OFF/seatshadow_v70/seatshadow_v70_ON_on_fec5a422.diff |
| 68 | 79b2c3b4 | RS 79 OFF shadowgun retire (667a2bf8) | APPLIED | 667a2bf8 |  |  | shadowgun_v66 | 9f, 3, 449 | CRV04/D/OFF/shadowgun_v66/retire/shadowgun_v66_RETIRE_on_main_fec5a422.diff |
| 69 | 85872f77 | RS 80 OFF soldierstore+hitcache (076fa2bb) | APPLIED | 076fa2bb | hitcache_v66, soldierstore_v66 |  |  | 4f, 200, 6 | CRV04/D/OFF/soldierstore_v66/soldierstore_hitcache_ON_on_fec5a422.diff |
| 70 | 75fb79b1 | RS 81 OFF splashup retire (1f2222f2) | APPLIED | 1f2222f2 |  |  | splashup_v66 | 9f, 3, 314 | CRV04/D/OFF/splashup_v66/retire/splashup_v66_RETIRE_on_main_fec5a422.diff |
| 71 | 8f1e9386 | RS 82 OFF strike (983c021a) | APPLIED | 983c021a | strike_v69 |  |  | 1f, 2, 2 | CRV04/D/OFF/strike_v69/strike_v69_ON_on_fec5a422.diff |
| 72 | cfa23e97 | RS 83 OFF tacboard+tacpilot (f154be4a) | APPLIED | f154be4a | default, tacboard_v68, tacpilot_v68 |  |  | 3f, 71, 6 | CRV04/D/OFF/tacboard_v68/TACBOARD_TACPILOT_ON_on_main_fec5a422.diff |
| 73 | a178c8e7 | RS 84 OFF tacbox (1d125204) | APPLIED | 1d125204 | default, tacbox_v67 |  |  | 3f, 43, 3 | CRV04/D/OFF/tacbox_v67/TACBOX_ON_on_main_fec5a422.diff |
| 74 | 1bd2a541 | RS 85 OFF tracer_r2 (ad598c72) | APPLIED | ad598c72 | default, tracer_r2 |  |  | 2f, 3, 3 | CRV04/D/OFF/tracer_r2/TRACER_R2_ON_on_main_fec5a422.diff |
| 75 | 5edcef60 | RS 86 OFF gunlook4 (5e381ec8) | APPLIED | 5e381ec8 | recoilfeel_v66, rotary_v66, salvo_v66, tracers_v66 |  |  | 2f, 8, 7 | CRV04/D/OFF/tracers_v66/gunlook4_ON_on_fec5a422.diff |
| 76 | fd994049 | RS 87 OFF unpausecap (eeeece5a) | APPLIED | eeeece5a | default, unpausecap_v66 |  |  | 2f, 3, 3 | CRV04/D/OFF/unpausecap_v66/UNPAUSECAP_ON_on_main_fec5a422.diff |
| 77 | 68af91d9 | RS 88 OFF shadowcut+visrange (9b65fdc0) | APPLIED | 9b65fdc0 | shadowcut_v68, visrange_v68 |  |  | 2f, 97, 3 | CRV04/D/OFF/visrange_v68/perf68_shadowcut_visrange_ON_on_fec5a422.diff |
| 78 | 6ea4a27e | RS 89 OFF walkerfeet retire (ab9f6458) | APPLIED | ab9f6458 |  |  | walkerfeet_nomerge_v66 | 5f, 62, 18 | CRV04/D/OFF/walkerfeet_nomerge_v66/WFNOMERGE_RETIRE_on_main_fec5a422.diff |
| 79 | ed29a8eb | RS 92 OFF aifiremove+aigren (AIBUDGET row tonight) (6d0cf003) | APPLIED | 6d0cf003 | aifiremove_v70, aigren_v70, default |  |  | 3f, 6, 6 | CRV04/D/OFF/aifiremove_v70/AIFIREMOVE_AIGREN_ON_on_main_fec5a422.diff |
| 80 | 7da8a7c8 | RS 93 OFF squadbrain+squaddecide (AIBUDGET row tonight) (e90c5ff2) | APPLIED | e90c5ff2 | default, squadbrain_v66, squaddecide_v66 |  |  | 3f, 8, 6 | CRV04/D/OFF/squadbrain_v66/SQUADBRAIN_SQUADDECIDE_ON_on_main_fec5a422.diff |
| 81 | c9720123 | RS 24 R3_1 hooks (patch fuzz, conflict fix) | MERGED | c8631118 | ftendline_v70, wreckaboard_v70 |  |  | 8f, 161, 20 | QUEUE_NEXT/R3_1/hooks/HOOKWIRE_on_fec5a422_after_R3_1_desfront.diff |
| 82 | f5f25eba | RS 45 hawk swreg (patch fuzz, conflict fix) | MERGED | b41f6ce1 |  |  |  | 1f, 9 | HAWKBEETLE/HAWK/SWREG_hawkfloat_entry_on_fec5a422.diff |
| 83 | 9f467330 | RS 91 OFF beamlock remove (Costa 14:56Z) (patch fuzz, conflict fix) | MERGED | 59078ab0 |  |  | beamlock_v67 | 4f, 12, 82 | CRV04/D/OFF/beamlock_v67/BEAMLOCK_REMOVE_on_main_fec5a422.diff |
| 84 | 73a19a84 | RS 75 OFF pel95 (patch fuzz, conflict fix) | MERGED | 3fabbeaa | pelsite_open95_v66, pelsite_rear95_v68, pelsite_wreck95_v66 |  |  | 2f, 46, 3 | CRV04/D/OFF/pelsite_rear95_v68/PEL95_wreck95_open95_rear95_ON_on_main_fec5a422.diff |
| 85 | 121dcafe | RS 50 OFF aggro_air (merge: comment moved by desfront removal) | MERGED | db8e32a0 | aggro_air_v66 |  |  | 3f, 31, 2 | CRV04/D/OFF/aggro_air_v66/aggro_air_v66_ON_on_main_fec5a422.diff |
| 86 | 6d02b269 | RS bfinvert (merge: _flags_doc edited by bfinterp retire) | MERGED |  | bfinvert_v66 |  |  | 2f, 46, 2 |  |
| 87 | 1c1508f5 | RS bframpfit (merge: _flags_doc edited by bfinterp retire) | MERGED |  | bframpfit_v66 |  |  | 2f, 66, 2 |  |
| 88 | 65424a7c | RS 70 OFF interpvis (merge: desload.gd gate line now goes through PerfLoadV70.ld) | MERGED | 8cfcacf8 | default, interpvis_v66 |  |  | 4f, 50, 4 | CRV04/D/OFF/interpvis_v66/INTERPVIS_ON_on_main_fec5a422.diff |
| 89 | f2509d40 | RS 72 OFF lancefx_r3 remove (merge: engines.gd had perfload lines; deleted whole) | MERGED | 4a4028a5 |  |  | lancefx_r3_v66 | 8f, 11, 69 | CRV04/D/OFF/lancefx_r3_v66/lancefx_r3_v66_REMOVE_on_fec5a422.diff |
| 90 | 1e9e4aac | RS 76 OFF raider_retask remove (merge: night_loss folded by FOLD1 first) | MERGED | f7952762 |  |  | raider_retask_v58 | 5f, 5, 77 | CRV04/D/OFF/raider_retask_v58/REMOVE_raider_retask_v58_on_main_fec5a422.diff |
| 91 | 926c9ed8 | RS 90 OFF zkeep retire (merge: swreg/OLDMODEL context moved) | MERGED | 4ea0b0af |  |  | zkeep_v67 | 5f, 4, 23 | CRV04/D/OFF/zkeep_v67/retire/zkeep_v67_RETIRE_on_main_fec5a422.diff |
| 92 | aefeb670 | RS 47 OFF deadflags6 remove (merge: FOLD1 had touched the same rows) | MERGED | d039d56e |  |  | econ_slot_v58, encounters_v58, motion_cache_v572, sins_picks_v58, upright_exit_v58, wave_depart_v58 | 8f, 2, 62 | CRV04/D/OFF/DEADFLAGS_v58/deadflags6_REMOVE_on_fec5a422.diff |
| 93 | 88968eab | RS 47b deadflags6: OLDMODEL rows finished | MERGED | d039d56e |  |  |  | 1f, 7, 7 | CRV04/D/OFF/DEADFLAGS_v58/deadflags6_REMOVE_on_fec5a422.diff |
| 94 | c08aa3e5 | RS late sightnative_ON_on_fec5a422.diff |  |  | sightnative_v68 |  |  | 1f, 1, 1 |  |
| 95 | 2d932ae9 | RS late simlod_REMOVE_on_fec5a422.diff |  |  |  |  | simlod_v65 | 12f, 5, 470 |  |
| 96 | 9fcd5cfd | RS gate fix: swreg entries for the 15 v70 switches Q8/Q13/Q29/R9 landed without one (owner | STACK FIX |  |  |  |  | 1f, 135 |  |
| 97 | 6bfd2010 | RS gate fix: dupkeys 13 new groups + 5 file-list updates from the stacked items (GREEN) | STACK FIX |  |  |  |  | 1f, 121, 10 |  |
| 98 | c07e6e1b | RS gate fix: warnscan 19 new warnings in stacked v70 files (tacflyer tr->trk rename, @warn | STACK FIX |  |  |  |  | 11f, 27, 18 |  |
| 99 | f35d33f0 | RS 96 OFF perf_v61 (b4a64cb7) | APPLIED | b4a64cb7 | perf_v61 |  |  | 2f, 73, 1 | CRV04/D/OFF/perf_v61/perf61_ON_on_fec5a422.diff |
| 100 | b58bc49f | RS 97 OFF crashbake (e36aa039) | APPLIED | e36aa039 | crashbake_v66 |  |  | 1f, 1, 1 | CRV04/D/OFF/crashbake_v66/crashbake_ON_on_fec5a422.diff |
| 101 | f59d6714 | RS 98 Q28 n50 dbmissilefx (patch fuzz: swreg context) | MERGED | dae2c5f1 | dbmissilefx_v70 |  |  | 6f, 432 | QUEUE_NEXT/Q28/n50/DBMISSILEFX_on_fec5a422.diff |
| 102 | 0698c429 | RS gate fix: dupkeys 2 groups for dbmissilefx (light_energy, light_range_m) | STACK FIX |  |  |  |  | 1f, 16 |  |
| 103 | 82eb52cb | RS 99 Q28 n48 sootshare lineage (Hawkmoth thread) (cc02a88a) | APPLIED | cc02a88a |  |  |  | 5f, 207, 2 | QUEUE_NEXT/Q28/n48/SOOTSHARE_LINEAGE_on_fec5a422.diff |
| 104 | d801b014 | Revert "RS 64 OFF ffx02_movers (7d698351)" | REVERTED |  |  | ffx02_movers_v66 |  | 1f, 1, 1 |  |
| 105 | 0d3708f3 | Revert "RS 19 red thread CHAIN 8 (f8f26f48)" | REVERTED |  |  |  |  | 1f, 22 |  |
| 106 | 979415a7 | RS 101 OFF J-97 gun-look binds (Costa 16:18Z) (cc5dce2b) | REVERTED | SUPERSEDED |  |  |  | 4f, 171, 11 | CRV04/D/OFF/tracers_v66/binds/gunlook_binds_on_top_of_gunlook4.diff |
| 107 | a0119a45 | RS 100 OFF hourtwo_v58 retire (merge) | MERGED | MERGED |  |  | hourtwo_countdown_v58, hourtwo_kit_v58, hourtwo_payer_v58, hourtwo_reflex_v58, hourtwo_v58 | 36f, 21, 5362 | CRV04/D/OFF/hourtwo_v58/retire/hourtwo_v58_RETIRE_on_main_fec5a422.diff |
| 108 | 334e97b0 | RS 102 R7 padbuy gauge (test only) (ee36bee7) | APPLIED | ee36bee7 |  |  |  | 2f, 179 | RED/R7/padbuy/padbuy_gauge_on_main_3b73c817.diff |
| 109 | ca740cb4 | RS 103 net_fix 01 radarseat assert (fa16f3b9) | APPLIED | fa16f3b9 |  |  |  | 3f, 13, 16 | REVIEW_STACK/net_fix/01_radarseat_RS2_assert_radarriders_deadcfg_after_RS20.diff |
| 110 | 47becc17 | RS 104 net_fix 02 seatrole consts (87335169) | APPLIED | 87335169 |  |  |  | 2f, 4, 3 | REVIEW_STACK/net_fix/02_seatrole_wire_consts_after_RS4.diff |
| 111 | 3088bb09 | RS 105 net_fix 03 tokenbucket test (1d541645) | APPLIED | 1d541645 |  |  |  | 1f, 55 | REVIEW_STACK/net_fix/03_tokenbucket_netseat_unit_test_after_RS36.diff |
| 112 | e352d761 | RS 106 net_fix 04 stallpair gauge (a8db0097) | APPLIED | a8db0097 |  |  |  | 1f, 3, 2 | REVIEW_STACK/net_fix/04_stallpair_gauge_reads_game_numbers_after_RS41.diff |
| 113 | a4272a0f | RS 107 net_fix 05 killcredit header (a4921f46) | APPLIED | a4921f46 |  |  |  | 1f, 1, 1 | REVIEW_STACK/net_fix/05_killcredit_header_default_on.diff |
| 114 | 13d40e13 | RS gate fix: warnscan 2 new warnings in late test files (cb.gd int division, pb.gd unused  | STACK FIX |  |  |  |  | 2f, 2, 2 |  |
| 115 | cfddeb9e | Revert "RS 101 OFF J-97 gun-look binds (Costa 16:18Z) (cc5dce2b)" | REVERTED |  |  |  |  | 4f, 11, 171 |  |
| 116 | e3f6ba30 | RS 108 OFF J-97 gun-look binds LOOK-ONLY (Claude1 16:32Z) (de045b3f) | APPLIED | de045b3f |  |  |  | 6f, 206, 14 | CRV04/D/OFF/tracers_v66/binds/gunlook_binds_LOOKONLY_on_top_of_gunlook4.diff |
| 117 | d2f88d3f | RS 109 OFF J-97 gun-look binds FULL (Costa 16:38Z) (12b80d97) | APPLIED | 12b80d97 | rotaryfire_v70, salvofire_v70 |  |  | 6f, 140, 60 | CRV04/D/OFF/tracers_v66/binds/gunlook_binds_FULL_on_top_of_LOOKONLY.diff |
| 118 | 8ad23304 | RS 110 Q28 n51 trebmissile (Hawkmoth thread) (d2db2fac) | APPLIED | d2db2fac | trebmissile_v70 |  |  | 8f, 579, 8 | QUEUE_NEXT/Q28/n51/TREBMISSILE_on_fec5a422_after_n50.diff |
| 119 | aa5fda03 | RS 111 prereview_fix 02 store hangar exit code (24eaf07b) | APPLIED | 24eaf07b |  |  |  | 1f, 2 | REVIEW_STACK/prereview_fix/02_store_hangar_exitcode_after_soldierstore.diff |
| 120 | a0a50230 | RS 112 Q28 n60 basegunsnd (6c5e8a74) | APPLIED | 6c5e8a74 | basegunsnd_v70 |  |  | 9f, 270, 8 | QUEUE_NEXT/Q28/n60/basegunsnd_v70_on_3b73c817.diff |
| 121 | f1dd5508 | RS 113 Q28 n57 deathsnd (7cdc66de) | APPLIED | 7cdc66de | deathsnd_v70 |  |  | 5f, 493, 3 | QUEUE_NEXT/Q28/n57/deathsnd_v70_on_3b73c817.diff |
| 122 | 38932734 | RS 118 R2N tier 1 spirit fold (0a494fbe) | APPLIED | 0a494fbe |  |  |  | 5f, 15, 5 | QUEUE_NEXT/R2N/r2n_spirit_fold_on_main_fec5a422.diff |
| 123 | 79b04d91 | RS 119 R2N tier 2 all (ba52cc47) | APPLIED | ba52cc47 |  |  | onebuilder_v59 | 57f, 416, 2574 | QUEUE_NEXT/R2N/tier2/r2n_tier2_all_on_tier1_fec5a422.diff |
| 124 | 73fa90bc | RS 114-117 craftgunsnd, gearlow, scrapecrash, bfland i71 (3-way; bfflight.json flags merge | MERGED | 5a0ee711 | bfland_terrain_v66, craftgunsnd_v70, gearlow_v70, scrapecrash_v70 |  |  | 22f, 1018, 15 | QUEUE_NEXT/Q28/craftgunsnd/craftgunsnd_v70_on_basegunsnd_fec5a422.diff |
| 125 | 32be7322 | RS gate fix: swreg entries for basegunsnd/craftgunsnd/deathsnd/rotaryfire/salvofire/scrape | STACK FIX |  |  |  |  | 2f, 140, 10 |  |
| 126 | a4cf650a | RS gate fix: warnscan 5 new warnings (trebmissile int division + tan->tang, floor->flr in  | STACK FIX |  |  |  |  | 4f, 13, 13 |  |
| 127 | d6a07ac4 | RS 120+123 merge: FF3 gauges exit code (seatrole only; driveseq/ff3m already exit by verdi | MERGED | 478282bf | sharecap_v70 |  |  | 5f, 107, 1 | REVIEW_STACK/ff3_exitcode/ff3net_gauges_exitcode_on_fec5a422.diff |
| 128 | 45d97420 | RS 127 vff_fix 01 doc text (3bef1bb3) | APPLIED | 3bef1bb3 |  |  |  | 10f, 13, 11 | REVIEW_STACK/vff_fix/01_headers_data_docs_on_fec5a422.diff |
| 129 | f7f8cdda | RS 128 vff_fix 02 beetlewalk exit code (120b82bb) | APPLIED | 120b82bb |  |  |  | 1f, 7, 1 | REVIEW_STACK/vff_fix/02_beetlewalk_gauge_exit_code_after_RS42.diff |
| 130 | 227927f6 | RS 129 vff_fix 03 named constants (b3c79b0b) | APPLIED | b3c79b0b |  |  |  | 2f, 18, 12 | REVIEW_STACK/vff_fix/03_named_consts_dbmissilefx_hawkfloat_after_RS99.diff |
| 131 | 8c0b61b9 | RS gate fix: sharecap swreg entry + g_sharecap warnings (Squad->SquadScript, unused learne | STACK FIX |  |  |  |  | 2f, 13, 4 |  |
| 132 | d4a4cf1b | RS 131 OFF turnhold_post_holders to control (Claude1 ruling) (ced75573) | APPLIED | ced75573 |  |  | turnhold_post_holders_v63 | 6f, 50, 16 | CRV04/D/OFF/turnhold_post_holders_v63/turnhold_post_holders_TO_CONTROL_on_fec5a422.diff |
| 133 | 4a98326f | RS 132 OFF squadmind_v59 proof remove (Claude1 ruling) (bc1a41e4) | APPLIED | bc1a41e4 |  |  | squadmind_v59 | 35f, 44, 2378 | CRV04/D/OFF/squadmind_v59/squadmind_v59_PROOF_REMOVE_on_fec5a422.diff |
| 134 | 7193d1e7 | RS gate fix: swreg control entry REACH_TURNHOLD_CONTROL; dupkeys file lists after squadmin | STACK FIX |  |  |  |  | 2f, 11, 2 |  |
| 135 | 16fde813 | RS 133 vff_fix 05 gauge exit codes (merge: deathsnd _row already renamed by stack gate fix | MERGED | c1130d0c |  |  |  | 3f, 23, 5 | REVIEW_STACK/vff_fix/05_gauge_exitcodes_sound_scrape_deathsnd_after_RS125.diff |
| 136 | 04d63fac | RS 134 R2K rangex2 skip (Claude1 ruling 17:07Z) (1923d756) | APPLIED | 1923d756 |  |  |  | 4f, 61, 10 | QUEUE_NEXT/R2K/TRIAGE/rangex2/rangex2_skip_on_exledger_R3_3.diff |
