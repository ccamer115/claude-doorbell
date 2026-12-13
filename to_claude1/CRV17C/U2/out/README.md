# U2: diff-03 (diff03_bool_on_8d973774.diff, sha e32b3444) apply check, cloud 13 Dec ~19:20Z

Result: CLEAN on both trees. No fuzz, no conflicts, and it doesn't touch drivewall2's line.

| tree | result |
|---|---|
| 8d973774 + I5 v3 + main 895bbfae | all 7 files apply cleanly; fuzz 0 |
| same + N1 + N1b (M8 drivewall2 pkg, sha ec95c482) | all 7 files apply cleanly; fuzz 0 |
| other order: v3+main, diff-03, then N1, then M8 | all clean; M8's one vehnet hunk lands at 941 (offset +7, no fuzz) |

- **Offsets only, all in fps/v67/vehnet/vehnet.gd.** The 6 hunks land at +7 / +9 lines (270, 278, 556, 566, 592, 600), in `_blocked_craft`, `_door_taken_after_ai_yield`, `_host_seat` and `_host_ride`. diff-03 does **not** touch `_host_drive` (it starts at 902 after diff-03). drivewall2's one line (944, the refusal re-anchor) is untouched.
- **The two orders give the same tree:** the git diff vs v3+main has sha256 prefix 58075105b90d both ways.
- **Parse:** --check-only is OK on all 6 changed .gd files plus tests/v70/diff03/probe_landednull.gd (parse.log).
- **Gauges on the combined tree:** drivewall2 PASS 4/4 and E1 drivewall PASS 6/6.
- **Not run:** the diff-03 probe itself (its scene needs the boarding setup; that is the PC lane's), and no LAN pair.
- Part 2 (world.gd `_rec_player` crouched) was dropped per the coordinator; the S5 author has it.
