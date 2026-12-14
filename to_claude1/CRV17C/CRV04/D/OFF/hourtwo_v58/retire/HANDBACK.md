# hourtwo_v58 + payer/kit/reflex/countdown RETIRED: removal diff on main fec5a422 (2026-12-14T16:28:00Z, Claude2 cloud thread "Harden network play"; Costa OK 16:20Z via coordinator)
Diff: hourtwo_v58_RETIRE_on_main_fec5a422.diff (sha256 6d5f1cd1...). 36 files, +22 -5,363. The file list is in FILES.txt.

## Removed
- The strategy-game arm:
  - sim/v58/hourtwo/ (hourtwo.gd, board_sites.gd, pool_payer.gd);
  - sim/transitions/npc/high_command_board_v58.gd (only hourtwo used it);
  - the hooks in sim/operational/battle_sim.gd (preload, var hourtwo_v58, drain at the top of step(), governor step);
  - client/sim_host/sim_mirror.gd (mirror copy);
  - sim/operational/scenario/loader.gd (preload + init_from_scenario).
- The flags: data/v58/hourtwo.json is deleted, and with it all 5 flags and the governor's values.
  - The "hourtwo" entry is gone from BOTH V58 loaders (sim/v58/loader_sim.gd, fps/v58/loader.gd).
  - **Loader trap check:** those loaders read a missing flag as ON, but after this diff nothing anywhere calls flag()/value() with a hourtwo name. grep "hourtwo" in .gd/.json/.py/.sh finds only the two comment notes below. So there is no leftover reader to see a missing flag as ON.
- Registries: 5 swreg entries, and the dupkeys group values.boards (econ.json vs hourtwo.json; econ.json is now alone).
- Tests/tools: tests/v58/hourtwo_lib.gd + 11 test_hourtwo_*.gd, and tools/v58_hourtwo_* (7 files). Also the HOURTWO block in ci/verify.sh, replaced by one "retired" comment line, and the OLDMODEL row in tests/operational/test_old_model.gd.
- tests/architecture/test_architecture.gd: hourtwo.json is dropped from the two loader file lists.

## Kept, but moved: the one live value
The night-loss rule (night_loss_v58, ON) read the main base from hourtwo.json boards.<board>.main_base (sim/v58/night/beats.gd main_base_names). The diff moves it to data/v58/nightfix.json values.main_bases {"reach_v58": "Spirit of Fire"} and updates beats.gd, the nightfix doc and test_nightfix.gd's text.

## Checks (fec5a422 + this diff)
- Goldens identical: boot_world 60a6f572, flight_tape c00027a7, wave_schedule a0e96364.
- tests/v58/test_nightfix.gd: NIGHTLOSS PASS 3/3. It reads main bases ["Spirit of Fire"] from the new place, the night is LOST at 0:52:18 when the main base falls, and the panel line is right (nightfix_after.log).
- Every edited .gd loads (load + can_instantiate), and beats.main_base_names() = ["Spirit of Fire"].
- Architecture test: the same 4 pre-existing FAILs before and after (R17, test imports, R7, R10). No new ones.
- swreg: 1048 to 1043 switches and 893 to 888 EXPIRED, with no new reds. dupkeys: the group count drops by 1, with no new red.
- Applies alone on fec5a422. It also stacks with DUPKEYS (fec5a422 diff) and the splashup/shadowgun/zkeep/jets_nohandover/bfinterp retire diffs; dupkeys is GREEN on that stack.

## Notes
- Drop the earlier gauge-only diff in this folder (hourtwo_deadproof_gauge_on_fec5a422+chain.diff, tests/v70offrows/ri_hourtwo_dead.gd). It loads sim/v58/hourtwo/hourtwo.gd, which no longer exists.
- Lost with the arm, by design: the FIXNIGHT-SISTER check in verify.sh, which ran through test_hourtwo_night.gd.
- PLAY_SAFE: none (nothing to turn off). Delete any REACH_HOURTWO_*_V58 lines if a bat has them.
