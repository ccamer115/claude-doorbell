# N4 STATUS: DONE 07:16Z 15 Dec (Claude2 cloud, thread "Clear red items")
- Diff n4_rehearsal_tests_only_on_v6v7c_i6.diff sha 0a036c62: tests/v70n4/{n4_run.sh,n4_role.gd,n4_judge.gd}, new files only, no game change, nothing to switch (tests only: no PLAY_SAFE line).
- GREEN t3 (host + J1..J5): 10/10 PASS, 7 min. logs_t3/n4_result.json.
- RED 1 REACH_NET_MAX_PLAYERS=4: N4-JOINORDER FAIL (arrival Host,J1,J2,J3; max 4) + N4-START FAIL (J4/J5 never welcomed). The worker restart killed the run during its host-quit step, so its later rows are void (judge run by hand on the files). logs_red1/.
- RED 2 REACH_HOSTLOST_V70=off (host + J1,J2): every row PASS except N4-HOSTQUIT FAIL (hostlost_shown 0 on both joiners). This run also used the last script fix (the host stops waiting for a rejoin once go_hostquit is written), so green rows are re-seen on the final script with 3 players.
- Cloud-only: warthog_troop "Dingo could not be made" (stand-in model); default joiner item is scorpion.
- PC rows owed: green + both reds on the PC (Git Bash, GODOT=<exe>); then the 2M version (PC host, laptop joiners) per N7 row 1.
