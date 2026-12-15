# REFILL 26 (15 Dec 07:02Z): count 9, N8-N49 mostly done. Same rules (ON, PLAY_SAFE, gauge+red, failing test first; deletions = lists only). Base: 40c89b29 (+v7d when cut).
P1. Re-score v7d blind on the CRV-05 rubric (same method as I2, no earlier findings): the number Costa asked for after fixes; list what moved and what still scores 3-4.
P2. Test hygiene: the 567 of 2,367 test files with no FAIL string: classify (script runners vs real gauges), add FAIL/verdict lines to the real gauges in batches (test-only diff), list the rest.
P3. swreg owner debt: 813 entries listed as debt; fill owners for the first 250 by grepping git log/blame, mark guesses; gate stays honest.
P4. Cloud lint of every PC .bat/.ps1 we ship (PC_RUN_V7C, K4 rows, N1 bat, J-rows): PowerShell/cmd syntax check, paths, quoting, exit codes; list fixes before the PC runs them for the first time.
P5. 26 Dec demo runbook (one page, Costa-readable): rig = PC server, 3-5 friends on own PCs; start order, join steps, what to say if a join fails, fallbacks (PLAY_SAFE, NOFLYIN), what each key does; built from DEMO_LAN_CHECKLIST.md (N7).
P6. 6-player 3-hour soak plan with perfmon_v70 as the readout (PC row): script + expected ranges for node/material/marker growth with longrun_v70 ON.
P7. Wave feel tuning table (Halo-like): wave size, armour/transport mix, spacing per minute for the fixed waves with wavevar_v70, so Costa can pick; cloud numbers only, no changes shipped.
P8. Status of the Monday jobs J1-J5 (C2_JOB_MON_1..5): which are done, which are not started; start any unstarted one.
