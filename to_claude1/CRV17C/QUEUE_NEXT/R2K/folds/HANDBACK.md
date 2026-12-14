---
id: R2K fold batch 2 (the 60) + R3_16 part 2 (the 40)
from: Claude2 (cloud thread "Clear red items: gameplay fixes")
status: DONE (diffs cut; nothing landed: batch 2 waits for Costa's OK)
finished_utc: see STATUS.md (date -u)
machine: cloud
base: PC main fec5a422 + GATES 1+2 + FOLD1 (5cd924e9). USE on_fold1/ (ALL sha b331d28c). The first cut straight on fec5a422 (folds/*.diff) is superseded.
---
# 31 of 100 switches folded ON (29 of the 60, 2 of the 40); 69 skipped, each with a written reason

## Diffs (stack in order; ALL = g01..g05 together)
| file | switches |
|---|---|
| fold_b2_g01_on_main_fec5a422.diff | departure_contract_v52 faction_quotes_v51 quotes_original_v67 flightmap_yawmouse_v66 oobmissile_v66 vehflat_v66 rotate_all_v54 craft_place_v54 dragbox_v54 craftw1_zones_v66 |
| fold_b2_g02_on_main_fec5a422.diff | sandbox_menu_v53 seatdoor_split_v59 phantom_wave_v58 guard_fresh_order_v58 cphull_v67 attack_jump_v54 bench_battle_v56 |
| fold_b2_g03_on_main_fec5a422.diff | focus_flash_v52 rclick_jump_v55 rotate_handle_v55 tacpoi_v67 dropmode_npc_v65 |
| fold_b2_g04_on_main_fec5a422.diff | dogfight_v58 veh2_engine_pause_v58 escort_v58 beam_reach_v56 citadel_rot_v56 attack_move_v52 shift_queue_v55 |
| fold_b2_g05_on_main_fec5a422.diff | planet_double_v53 pulse_pd_v56 (+ the stale dupkeys group flags.faction_quotes_v51 dropped) |
| fold_b2_ALL_on_main_fec5a422.diff | all of the above, 143 files; `git apply --check` OK on clean fec5a422 |
shas: SHA256.txt. Per-switch result + reason: FOLD_LOG.tsv. Tools used: tools/ (fold.py mechanical pass, unif.py, screen.py, ab.sh).

## What a fold removes
Gate + env read + data flag + put-back (force_vXX) + off-control arm in its own test + test_old_model PUTBACK/EXEMPT key + swreg entry +
tests_menu/play_env/bat env lines + test_sw2d_fold list/_check (count 143 -> 134) + test_sw2d_held (8 -> 6). Readers used elsewhere stay as `return true`.
Some switches had no reader left on main (guard_fresh_order_v58, escort_v58, beam_reach_v56, citadel_rot_v56): only the flag, register rows and dead controls go.

## Checks run
- Every touched own test run on clean main and on the fold tree (ab.sh): same exit code in every pair (51 pairs; the two mismatches seen were the
  sw2d count checks, fixed and re-run green). Tests failing on both sides stay failing for cloud reasons already in OWN_TEST_RED_ON_MAIN (no new reds).
- Final re-run of all 46 touched tests on the finished fold tree (16:00Z): every exit code equals main's. One catch on the way: test_startroute ROTATE
  went red because the removed off arm used to hide one deal from the QUOTE arm; ROTATE now starts from a fresh bag (PASS; its --control=fixed red still FAILs).
- Godot --check-only on every changed .gd: clean.
- swreg check: same RED list as main (the pre-existing unregistered v70 switches); dupkeys: same 20 reds as main after dropping the stale group.
- Red: each folded switch's old off-control is gone on purpose; where a test had a second control (fly, noqueue, nosave, nostop, singles, blind,
  no_feed, noboost, nolag) it still runs. A fold has no off arm left to turn red by design.

## Why 69 were skipped (FOLD_LOG.tsv has the row for each)
- 30: another test or tool pins the switch's OFF path as a fixture (e.g. tests/x9/test_interdict, x7_fix_c_ui, c1_slice_flight off_flags).
- 21: the switch's own test measures its OFF arm in every normal run (not only under --control): needs that test rebuilt first.
- 16: desert/FPS game code under change by other threads today (desert_game_node, director, deslight, controller); gauges need the desert rig/PC.
- 2: sqarrive_v67 + boltorphan_v67: only passing own test is the put-back test.
These are the next fold job: rebuild the 21 off-arm tests as on-only gauges, then the fixture cases.

## Ready to fold in on the PC?
After Costa's OK for batch 2: apply g01..g05 in order (or ALL) on main after batch 1, run test_sw2d_fold + test_sw2d_held + swreg/dupkeys, PLAY_SAFE
needs nothing new (folded switches have no off line left). PC rows owed: none beyond the usual goldens (no sim number changed: dropmode_npc_v65,
attack_move_v52, shift_queue_v55, dogfight_v58 were already ON; their code path is unchanged).

## Questions
1. 31/100 is below the hoped count: the rest need test rebuilds. OK to run that as the next job after triage?
