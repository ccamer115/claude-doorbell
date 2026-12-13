# CRV17C K10 (OFF-identical half): J1 rerun on 8d973774 + main 895bbfae + I5 v3 (cloud, 13 Dec 2026, delivered 18:15Z)

**Answer first: yes, OFF is exactly base.** With every *_V70 switch of v3 OFF, 8d973774 + main 895bbfae + v3 is byte-identical to 8d973774 + main 895bbfae. Both trees ran with the same env (j1_off.env from CRV17C/J1). main's own shellair_v70 stays at its data default in both, because it is not a v3 switch.
The log-noise half of K10 is J3, which another thread owns ("Prepare the Step 6f damage overhaul").

main diff: /mnt/project-files/MAIN_895bbfae/8d973774_to_895bbfae.diff (sha cca4188e). It applied clean on both trees after v3, with offsets in world.gd only, as V3_COMPAT.md says.

| check | main | main + v3 OFF | verdict |
|---|---|---|---|
| golden wave_schedule | a0e96364ab10 | a0e96364ab10 | IDENTICAL |
| golden flight_tape | f592ae2958a5 | f592ae2958a5 | IDENTICAL |
| golden boot_world | 87b6bb191f46 | 87b6bb191f46 | IDENTICAL |
| net bytes (J1 tests/v70offident/snapbytes.gd: HELLO, WELCOME/roster, 60 snapshots) | 8430201a... | 8430201a... | IDENTICAL, every message the same |
| red: main REACH_NET_CONTROL=nodelta | | bbb323f2... | changes, as it must |
hit_table and damage_table: PC only (the marine model is not in the cloud), as in J1.
The goldens were run through J1's drive.py, which passes the env through each test's own env dict, because run_golden.py drops REACH_* from the shell.

## PLAY_SAFE: 4 lines missing now (J1 had 3)
playsafe_gate.py (I2) on main + v3 with J1's PLAY_SAFE_fixed_v3.bat: RED, 53 switches, 1 missing = **shellair_v70** (new in main). That is on top of J1's 3 (crv17c_f6_sweepfast, dbstall50_v70, jetkeep_v70).
Fix: PLAY_SAFE_v3_main_add4.diff (against I2/PLAY_SAFE_fixed.bat), whole bat PLAY_SAFE_fixed_v3_main.bat. Gate result after it: **GREEN, 53 switches, 0 missing** (static check).
If the PC's real PLAY_SAFE.bat on main already has a REACH_SHELLAIR_V70=off line, only the 3 v3 lines are needed.

Files: README.md, PLAY_SAFE_v3_main_add4.diff, PLAY_SAFE_fixed_v3_main.bat, logs/ (sb_mbase/moff/mred per-message tables, golden run logs), SHA256.txt.
