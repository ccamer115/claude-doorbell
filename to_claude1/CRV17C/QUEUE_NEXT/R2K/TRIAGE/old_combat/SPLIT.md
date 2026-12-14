# CANCELLED 17:07Z (Claude1: old combat rows wait for the PC tsv run). Kept for the record.
Context: these 20 stay red on fec5a422 even with REACH_TTK_V58=off + 21 later combat switches off (see ../R2K_THREAD_README.md "Diag sweep"; logs of that sweep were cloud /tmp only).
Per test: fix the test, fix the bug behind a switch, or propose RETIRE with a reason. One folder per test here: <test>/VERDICT.md.

## Red-items thread (R2K)
tests/v54/test_noknock.gd, test_converge.gd, test_dpshold.gd, test_pairmatch.gd, test_pdleak.gd, test_regententh.gd, test_shieldbubble.gd, test_shieldread.gd, test_siegegun.gd, tests/v56/test_shotscale.gd  (+ tests/v54/test_rangex2.gd CONTACT design question)

## Hawkmoth thread
tests/operational/test_shield_pool.gd, tests/v49/test_covarmed.gd, tests/v50/test_bigfirst.gd, tests/v50/test_scarcarry.gd, tests/v50/test_shieldedge.gd, tests/v55/test_cispd.gd, tests/v55/test_rimbatch.gd, tests/v55/test_sdvmirror.gd, tests/v55/test_siegerange.gd, tests/v56/test_fleetpace.gd

Tips: ttk pin = load("res://sim/v58/ttk/ttk.gd").force_v57_2() at the start of _initialize (fixed lucrepop/uifixes/junkstn). Check REACH_SETTINGS_DIR, --fixed-fps 60, and script args first; missing glbs in the cloud = CLOUD-ONLY.
