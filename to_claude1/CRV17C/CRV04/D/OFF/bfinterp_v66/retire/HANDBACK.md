# bfinterp_v66 RETIRED: removal diff on main fec5a422 (2026-12-14T15:30:58Z, Claude2 cloud thread "Harden network play"; Claude1 OK 15:24Z via coordinator)
Diff: bfinterp_v66_RETIRE_on_main_fec5a422.diff (sha256 484a989d...), 7 files, +2 -29.

## Why
Engine-wide physics interpolation for the desert at 60 ticks. It was superseded by manualinterp_v66 (only the seat you are in is smoothed), and it measured +2.0 ms a frame of process time (fps/v66/drawmerge/manualinterp.gd:2). It was OFF in data and in every bat. The loader (fps/v66/bfflight/loader.gd flag()) defaults a missing flag to OFF and has no FOLDED entry for it, so removing the flag together with its one reader is safe.

## What the diff removes
- fps/v66/desert/desert_game_node.gd: the elif branch that turned on get_tree().physics_interpolation and printed "BFINTERP: on". destick30_v66 keeps its own interpolation path.
- data/v66/bfflight.json: the flag. The _flags_doc sentence is replaced with a one-line RETIRED note, and the bfcamlag sentence now points to manualinterp.
- data/v70/swreg.json: the entry.
- tools/v70/batenv/play_env.json: the REACH_BFINTERP_V66 off pair.
- tools/buildloop/bats_lan/SURVIVAL_JOIN.bat: the off line.
- data/ui/tests_menu_v59.json: 9 env lines in tests-menu rows (8 off, 1 on).
- tests/v66nose/probe_nose.gd: the env-clear list entry.

## Kept on purpose
- Comments that cite the old bfinterp measurement (manualinterp.gd, desload.gd, livemerge.json docs). They explain why manualinterp exists.
- tests/operational/outside_frozen_2026-12-02.json: a frozen 2 Dec record, and an absent flag cannot trip OLDMODEL OUTSIDE.

## Checks
- After the diff, no .gd/.json/.bat/.py file reads bfinterp_v66 or REACH_BFINTERP_V66 (grep), apart from the comments and the frozen record above.
- Goldens on fec5a422 + diff: boot_world 60a6f572 and flight_tape c00027a7, identical to fec5a422.
- swreg: 1048 to 1047 switches and 893 to 892 EXPIRED. Otherwise identical to before (same pre-existing reds: stormq/tankfp/zkeepsink unregistered).
- dupkeys: no group names it; the count is unchanged.
- The diff applies alone on fec5a422. It also stacks after the splashup, shadowgun, zkeep and jets_nohandover retire diffs, and all 4 edited JSON files still parse.

## check_row_pairs (PC/laptop tool, not in the source tree)
The pair rule "MANUALINTERP excludes BFINTERP" must be dropped, because the BFINTERP row no longer exists. Keep "MANUALINTERP needs CAMLAG". The tool lives outside this tree, so the PC/laptop side has to make that one-line edit.

## PLAY_SAFE
Delete any set "REACH_BFINTERP_V66=off" line from the full PLAY_SAFE bat. It is harmless if left, because nothing reads it.
