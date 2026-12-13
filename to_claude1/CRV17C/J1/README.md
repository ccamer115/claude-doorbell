# CRV17C J1: OFF-identical drill on I5 STACK_all_v3 (cloud, 13 Dec 2026, delivered 18:10Z)

**Result: no leak found.** With every *_V70 switch OFF, the v3 stack matches plain 8d973774 byte for byte on every golden that runs in the cloud and on the net bytes. One gap is in PLAY_SAFE itself: 3 switches that v3 added have no off line (fix below, 3 bat lines, no code).

Trees: base = 8d973774 (d67e46d6) worktree; stack = 8d973774 + /mnt/project-files/CRV17C/I5/STACK_all_v3_on_8d973774.diff (sha 61f92b37, applied clean). Both get the same flat height stand-ins and Linux .so files (stack: reach_sight 1.1 + poseguard reach_soldier builds). OFF env = j1_off.env (I2 PLAY_SAFE_fixed off lines + the 3 missing ones + REACH_BRAINSAFE_V70=off).

## Goldens (fixed-fps 60, dump sha256 first 12)
| golden | base 8d973774 | v3 all OFF | verdict |
|---|---|---|---|
| wave_schedule | a0e96364ab10 | a0e96364ab10 | IDENTICAL |
| flight_tape | f592ae2958a5 | f592ae2958a5 | IDENTICAL |
| boot_world | 87b6bb191f46 | 87b6bb191f46 | IDENTICAL (25,311 nodes, Pelican at the same mm) |
| hit_table / damage_table | not run | not run | PC only: the marine model (assets/candidates/astra/n06_r4_a7/unsc_marine_i5.glb) is not in the cloud, d.spawn returns null in both trees |

Control: with the stack at its data defaults (switches ON) boot_world differs (25,312 nodes, +1 Node3D, Pelican parked ~2.5 mm apart), so the dump does see the stack; turning the switches off removes the change. Base boot_world ran 3 times: same sha every time (deterministic).

Trap found on the way: tests/golden/run_golden.py `_env()` drops every REACH_* variable before it starts Godot, so an OFF env set in the shell is silently ignored. j1 drive.py passes the OFF lines through each test's own `env` dict instead. Anyone doing an OFF/ON golden drill on the PC must do the same.

## Net bytes (tests/v70offident/snapbytes.gd, new)
Real session.gd and world.gd with send() recorded and a fixed clock; no ENet, no game scene: joiner HELLO, host HELLO -> WELCOME/roster for 2 machines with the same name, then 30 ticks of _host_snapshot for 2 joiners at different acks (40 things, some appearing/vanishing). 66 messages, 60 snapshots.
| run | sha256 of all bytes |
|---|---|
| base (x2) | 8430201a15295fba... (both runs) |
| v3 all OFF | 8430201a15295fba... IDENTICAL, every message the same length and hash (logs/sb_off.txt vs sb_base1.txt) |
| v3 switches ON | a1005db8fd23c90f... only the HELLO differs (13 -> 33 bytes: heldtoken_v70's machine token, by design) |
| red: base REACH_NET_CONTROL=nodelta | bbb323f2b6feeede... (changes: the harness sees snapshot changes) |
A 2-process ENet pair was not used for this: two real-time processes never send the same bytes run to run, so it can't show "identical". Every net-file change in v3 (world.gd, session.gd, boot.gd, beacon.gd) is behind heldtoken/remotewatch/reapcap/frozenfix/crv17c_e7_snaponce/respawnsync/netlast/beaconfirst, all in the OFF env.

## PLAY_SAFE gap (the only finding)
I2's playsafe_gate.py on the v3 tree with I2/PLAY_SAFE_fixed.bat: RED, 52 switches, 3 MISSING: crv17c_f6_sweepfast, dbstall50_v70, jetkeep_v70. Fix: PLAY_SAFE_v3_add3.diff (3 set lines), whole bat PLAY_SAFE_fixed_v3.bat. After it: 0 missing (static check; the per-switch Godot runtime check was not re-run for these 3).

## Files
README.md, j1_off.env, drive.py (golden driver), tests/v70offident/{snapbytes.gd, rec_session.gd, rec_world.gd}, PLAY_SAFE_v3_add3.diff, PLAY_SAFE_fixed_v3.bat, logs/ (dumps/, sb_*.txt, run logs; *_off_11280 dumps and off_rest.log/bw.log are the first pass that the env trap turned into ON runs, kept for the control), SHA256.txt.
