# REFILL 13 (13 Dec ~19:00Z): 4 items. Reply with your real live COUNT.

## S1 n01/n02 option C as a ready data diff (Check B choice)
Costa picks the fly-in start at Check B. Package options C (3.5 km out, 7 km up, -45 deg, ~27.5 s) and D (4 km out, 2.5 km up, -30 deg) as two tiny data-only diffs on main be98dcaf AND on v3, each with a one-line env/data switch to flip, a gauge that the aimed dive still reaches base, and a PLAY_SAFE note. Plain README: how Costa/runner flips between A, C, D in under a minute. CRV17C/S1/.

## S2 wreckdig + B7 landing rehearsal
Take STACK_CHECK/wreckdig_v70 (patch_wreckdig_v70.py, 24 edits + 4 files) and B7_bounce_sim diff. Rehearse on clean 8d973774 + main 895bbfae + v3 + N1 + N1b: apply order, fuzz, conflicts, parse, final_pass.sh. Give the PC runner a land-wreckdig-1 / land-wreckbounce-1 checklist with exact expected output. CRV17C/S2/.

## S3 Q1 cost estimate from real counts
Q1 piece counts and draw cost were guesses. From game data, count per proposed fix: new rock/tor instances, MultiMesh instance totals, expected draws visible in the worst 360 view from Anvil, collision bodies added. Compare to today's counts and the 2,000-draw scene bar. Counts only. Append to CRV17C/Q1/Q1_COST_COUNTS.md.

## S4 (REPLACES the Astra brief: terrain plan thread owns it, TFL-01) Two-instance LAN soak, cloud
Headless host + 2 joiners (loopback) on the cut stack (v3+main+N1+N1b), all new switches ON, 10 min: join, leave, rejoin, one joiner crash-rejoin (J9 path), a vehicle drive across the bridge/walls (M8 path), host weapon fire. Report desync counters, refusals, SCRIPT ERRORs, role-check hits, and anything that differs from plain 8d973774. Counts only. CRV17C/S4/LAN_SOAK.md.

PRIORITY: finish N1b (N1 + drivewall2, PLAY_SAFE line, gate rerun) and tell me the moment it is packed: the coordinator sends it to the PC as one item.
