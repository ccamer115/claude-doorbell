# Claude 2 refill backlog 3 (PM, 13 Dec 17:36Z). Costa: "keep Claude 2 extremely busy" until 5 pm ET.
Same rules as refills 1 and 2: claim the next unclaimed id yourself, switch ON in data, red control + gauge, diagnose before fixing (refute with a repro if a finding is wrong), patch to sync under to_claude1/CRV17C/<id>/, say which ids you started. Cut target 19:45Z, the rest Monday. Do NOT touch: gunner seat, C12 Drawbridge, Highborn hit boxes, buy menu, lowfly, ground scan, 6f, n31 graphics setting.
These are sweep items that guard the cut stack, so most are checks and gates, not new features. Highest value first.

I1. CUT_NOTES for the PC runner: one table of every CRV17/17B/17C switch (name, env red, PLAY_SAFE line, gauge, PC rows still owed, perf-risk yes/no). Generate it from the json + bats, not by hand. The PC lands from this.
I2. PLAY_SAFE completeness gate: every *_V70 switch folded ON has a PLAY_SAFE.bat line, and each line really turns it off (run the gauge red path with just that line). List mismatches; fix the bat lines (G1 pattern across all bats).
I3. Env-name typo gate: every REACH_*_V70 name read in code vs the bats and PLAY_SAFE and the json: flag names that exist in only one place.
I4. Opcode and id clash gate (the OP_UPLINK lesson): list every T_/OP_ id across net files on the whole stack; fail on duplicates or reuse. Add it to precut.py.
I5. Parse gate: --check-only every .gd changed by the whole stack on 8d973774 (the `var x :=` type-inference class that broke n18 diff 04). Report files, fix real errors.
I6. Gauge determinism audit: run every new CRV17/17B/17C gauge 3x; flag any whose result or timing depends on the machine (llvmpipe frames, ms bars). Replace timing bars with counts where possible.
I7. 10-minute soak: 2-process pair, all patches ON, headless, 10 min of survival. Log peak RSS per process, errors, SCRIPT ERROR lines, and net resyncs. Compare with the same run all-OFF (REACH_*_V70=off).
I8. Laptop joiner memory proxy: peak RSS of the joiner with the whole stack ON vs OFF (laptop floor is 3 GB free of 15.4 GB). Flag any patch that adds more than 100 MB.
I9. Old-save compatibility across the stack: load saves written by b0b31650 and by 8d973774 with saveblobsha_v70 and all other save-touching patches ON. Answer to the REPO-01 L5 "no migration, ever" question stays PM/Costa's; do not build migration.
I10. First arrival of a pooled craft type builds 12-17 shader programs (Cicada 14, Dragonfly 17; see DEATH01_METHOD.md). Count it again on 8d973774 with the death_01 method. If still true, propose a load-time warm like warm_death(); patch only if the count is exact and the load cost is under 0.3 s. Report first, then fix.
I11. Wave log for survival with the stack ON: 20 waves headless, log alive count, cap holds, and any wave that never launches (F1 follow-up). Report anything stuck.
I12. Switch-gap closure (C2 result: 64 switches without gauge or red): write the gauge + red for the 15 with the highest play impact (flight, net, damage first). List the other 49.
I13. Error-path sweep: grep the stack's new code for `get_var(`, unchecked `FileAccess.open` returns, and unchecked `.get_node` on net paths; fix real ones behind the same switches.
I14. The B4 art follow-up if the PC dry run has started; otherwise skip and say so.
