# U10 fold batch 4: 7 more LOW switches folded ON, each with a red (NOT LANDED, needs Costa fold OK like batches 2 and 3)

Thread: "Harden network play for code review" (cloud). Stacks after R2K fold batch 3 (CRV17C/QUEUE_NEXT/R2K/folds/b3_rebuilt).

## Stack order
fec5a422 + GATES1 + GATES2 + FOLD1 + fold_b2_ALL (b331d28c) + b3_rebuilt/fold_b3_20 + gameplay tri01 + b3_rebuilt/fold_b3_tests_menu_v52
+ gameplay tri02_ttk_pin_3_gauges.diff (needed by the weapon_table/bench gauges) + **fold_b4_7_on_b3_tri02.diff** (30 files; also applies without tri02).

## Folded (FOLD_LOG.tsv)
bench_clean_v52, over_command_pause_v52, weapon_table_v50, junk_station_v54, tugs_home_v51, tests_menu_v51, hud2_v65.
Pool: the LOW switches whose own test passes after batch 3 = gameplay triage rows FIXED/PASS-NOW/HARNESS->PASS, plus a re-screen
(screen.py on the batch-3 tree) of the 30 fixture skips. Each loader read its data flag with a default of false, so the fold
sets the default/answer to ON in code (else removing the data flag would have turned the switch OFF). Gauge put-backs
(force_v51 / force_v49 / force_v50 / force_v54 / control_off) stay as test-only controls, never set in the game.

## Held (with reason)
- fleet_pick_v60: folding it turns FLEETPICK SELECT red in the cloud (2 of 2 runs); with the data flag put back it passes (2 of 2). No second reader found by grep. Needs a diagnosis; not folded.
- jump_refill_v561: own tests pass but 6 test lines still turn it off outside a --control arm (needs the batch-3 style rebuild).
- The other 28 fixture skips: still pinned by another test's OFF path (re-screen on the batch-3 tree). The 16 desert skips: untouched (desert code under change).

## Checks
- Own gauges green; reds: tests/v70fold4/reds.sh -> 7 of 7 FAIL as they must (reds_run.log).
- swreg GREEN (963 -> 956). dupkeys: same 20 reds as batch 3 (values.art_root moved layer -> meaning, reason written). test_sw2d_fold 123 PASS. --check-only clean on changed .gd.
- Goldens on the batch-4 tree (cloud rig): boot_world 60a6f572, flight_tape c00027a7, wave_schedule a0e96364 = fec5a422 goldens; hit_damage 538a5bb8 = batch-3 tree (unchanged by the fold).
- A/B batch-3 tree vs batch-4 tree: 18 of 60 related tests run (the cloud container restarted 4 times and killed the background runs); no regression. Only differences: removed-row and timing noise, asset-import noise, and test_uifixes LOG red on the batch-3 side = the ttk ladder that gameplay tri02 pins (green on the batch-4 side). The other 42 are not run: PC or a later cloud run.

## Notes
- hud2 gauge = toggle.gd (draw.gd fails 7 rows on the batch-3 tree too: cloud rifle/art stand-ins).
- test_unsc_guns ART fails in the cloud (art shas), same on base.
