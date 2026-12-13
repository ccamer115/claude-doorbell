# B6 recheck on 8d973774 + MAIN_895bbfae diff (sha cca4188e) + I5 v3 (61f92b37). Cloud, 13 Dec ~18:05Z.
**Delta: none.** v3 carries the B6 gauge, main now carries SHELLAIR, and the results are identical to the original delivery.
- shellair.gd and shellair.json in main 895bbfae are byte-identical to the stack-check package I applied for B6.
- tests/v70shellair/shellair.gd (SHELLAIR's own gauge): **SHELLAIR_RESULT PASS**.
- tests/crv17c/b6_bull_treb70.gd ON: **PASS**. Trebuchet at 70 % goes 50 / 30 / 10 / 0 and is down on shell 4.
- Red REACH_SHELLAIR_V70=off: **FAIL**, stays at 70 x5.
- Red REACH_SHELLAIR_CONTROL=nox: **FAIL**, goes 66 / 61 / 57 / 52 / 48.
- The two diffs share only fps/v67/net/world.gd, in different hunks. Both apply clean.
