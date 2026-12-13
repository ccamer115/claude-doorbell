# CRV17C R2 / E2 gauge fix (N4 plan, MONDAY, lands with M2). Fiction: a video game. Claude2 cloud, 13 Dec ~19:35Z.
One test-only change in tests/crv17c/e2_airhit.gd (`E2_gauge_salvoclaim_off_MONDAY.diff`, +2 lines): when REACH_SALVOCLAIM_V70 is unset, the gauge sets it off, the same way it already does for M1 airclaim. Why: M2 salvoclaim replaces E2's 8-per-second heavy bucket with a 12-per-craft salvo bucket, so E2's heavy_rate row (want <= 8) cannot hold with M2 on. M2's own gauge (tests/v70salvoclaim) covers the new rule. No game code changes.

Measured on the combined Monday tree (cut + MONDAY_STACK):
| Run | Result |
|---|---|
| E2 gauge, env unset (fix) | **PASS** (heavy_rate paid 6 of 20) |
| Red REACH_CRV17C_E2_AIRHIT=off | **FAIL** spoof_small, bull, spoof_heavy, heavy_rate, reach (unchanged) |
| REACH_SALVOCLAIM_V70=on forced (no fix) | FAIL heavy_rate (the old failure, as before) |
| M2 g_salvoclaim | PASS 0 bad |
Folded into ../MONDAY_STACK.diff (new sha in ../SHA256.txt); it applies clean on a fresh cut tree.
