# E2 recheck on 8d973774 + MAIN_895bbfae diff (sha cca4188e) + I5 v3 (61f92b37). Cloud, 13 Dec ~18:05Z.
**Delta: none.** No new diff is needed: v3 already carries E2, and the gauge result is identical to the original delivery.
- The tree: the main diff applied clean, then v3 `git apply --check` was clean and v3 applied, then --import.
- The two diffs share one file, `fps/v67/net/world.gd`. Their hunks do not overlap: both apply without fuzz or 3-way.
- tests/crv17c/e2_airhit.gd ON: **E2_RESULT PASS**. rifle 3.0, spoof_small capped 22.5 (90 x 0.25), bull 720, spoof_heavy 1170, heavy_rate 6/20, reach Moth 13.2 / Lich 45.
- Red REACH_CRV17C_E2_AIRHIT=off: **FAIL**, the same 5 rows as before.
- shellair_v70 now comes from main. Its fps/v70/shellair/shellair.gd and data/v70/shellair.json are byte-identical to the package E2 was built against, so the heavy cap is still 260 x 4.5 = 1170.
