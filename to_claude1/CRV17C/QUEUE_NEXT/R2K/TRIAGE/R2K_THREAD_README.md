# R2K triage, thread "Clear red items: gameplay fixes" (cloud, base main fec5a422)
84 switches from OWN_TEST_RED_ON_MAIN.tsv (all rows the LAN thread did not take; its 21 are in triage_redthread/README.md).
One row per (switch, test) in R2K_THREAD_TABLE.tsv. Nothing hidden; nothing retired without a reason.

## Verdicts
- FIXED: a data or gauge defect fixed, gauge PASS, its own red control still FAILs.
- HARNESS: the baseline ran the file wrong (a library or fixture instead of the gauge, or no args/env). "-> PASS" = passes when run as documented.
- CLOUD-ONLY: the failure is the cloud rig: binary assets are gitignored (*.png *.glb *.wav: sha/bytes/sprite/canopy/seat checks), a file outside the repo, or headless drawing. PC row owed.
- PC-ONLY: desert/FPS probes (tests/v66..v70, engglow) that need the desert rig, real models or windowed timing. PC row owed.
- REAL (design question): a real mismatch that needs a numbers call (named in the row).
- NEEDS-DIAG: an old strategy-layer gauge (v49..v56) that fails on numbers in the cloud; the PC run of the tsv decides real vs rig, and the diag sweep below narrows the cause.
- NOT A TEST: fixture/arm/probe files with no verdict of their own; drop them from the table.

## Fixes (diffs here; stack on the R2K fold stack = fec5a422 + GATES + FOLD1 + fold_b2 on_fold1)
- tri01_testsmenu_data.diff (4215ee33): env03_bodies row had no "env" key in 9 tests_menu files (MENUROUTE DATA red on main); 3 tests_menu_v58 card lines were 98-116 characters (max 72; TESTSGROUPS DATA). MENUROUTE: all 6 passed.
- tri02_ttk_pin_3_gauges.diff (4802039f): test_lucrepop, test_uifixes, test_junkstn went green with REACH_TTK_V58=off: the later fight-length ladder (ttk_v58) pushes their fights past the gauge window. Pinned off inside the gauge, as test_shield_pool / test_sdvmirror / test_subjblast already do (D-V58-TTK-17..19). PASS 4/4, 5/5, 29/29; reds (v49shot, old, ship_only) FAIL.
- tri_ALL_on_r2k_fold1_stack.diff (ee417803) = tri01 + tri02.

## Harness notes for the PC run
- tests/v59/arrivalmove_lib.gd is a library: run tests/v59/test_arrivalmove.gd -- --scenario=reach_v58 --arm=... (tools/v59/frigates/run_arms.sh). Timed out at 400 s in the cloud.
- tests/v49/test_tugs.gd needs -- --gauge=NOPLANETRAM|NOWANDER|TUGSEND|SALSNAP (all 4 PASS in the cloud).
- tests/v64/guns/guns_gauge.gd, tests/v65/hud2/*.gd need REACH_SETTINGS_DIR set (they refuse to write the player's settings). hud2/toggle then PASSES.
- tests/v58/test_coveruse.gd needs --fixed-fps 60 (before --script).
- The v58+ hangar rows need -- --scenario=merge02_reach and the LAN thread's chain 11 (hangar pin).

## Diag sweep on the NEEDS-DIAG rows (cloud, 17:05Z)
20 old strategy gauges re-run with REACH_TTK_V58=off, then with ttk_v58 + 21 later v55..v60 combat switches all off
(cis_pd_hull, hit_shape, range_x2_launchers, roles, sdv_mirror, shield_hit, shield_two_rate, siege_range, fire_lines, coarse_types,
archer_pd, ion_broadside, shots_k, shots_live, hitfx, hitshape_craft, hull_blocks, colliders_n01, bench_battle, pulse_pd): only the 3
fixed above turned green. The rest are not stale against those switches; several read art (canopy rims, sprites, hull outlines) that is
not in the cloud. The PC run of the tsv decides them; any that stay red on the PC come back here as real.

## Edge rows closed (17:02Z)
Re-ran every non-old NEEDS-DIAG / NOT RUN row with its documented args (logs /tmp only; verdicts in the table):
- fleetpick: HARNESS -> PASS (run the .tscn with --scenario=merge02_reach: FLEETPICK 3/3).
- test_world (6 arms), test_arms (5), test_kerel (6), test_bounce, x14_shields, test_nolegs, test_mapspirit LAYOUT, riflush65: CLOUD-ONLY (every fail traces to gitignored art/sound/.so) -> PC rows.
- breakup (600 s), r7contact (520 s), boltrate: NEEDS-PC (too long for the cloud cap, no fail seen).
- flyfeel: HARNESS (needs --arm=); probe_compare, print_coarsefit: NOT A TEST.
Left NEEDS-DIAG: only the 20 old v49-v56 combat gauges (still red with ttk_v58 + 21 later combat switches off; see Diag sweep) = PC tsv run decides fix vs retire.
Table sha256 8c17f4fb. Counts:  PC-ONLY 49, CLOUD-ONLY 41, NEEDS-DIAG 25, NOT A TEST 8, FIXED 5, NEEDS-PC 4, HARNESS 4, REAL (design question) 3, HARNESS -> PASS 3, PASS-NOW 2, FIXED (DATA) + CLOUD/PC 1.
