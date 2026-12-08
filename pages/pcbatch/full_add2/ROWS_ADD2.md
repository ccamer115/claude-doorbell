# EDGECAPS_V68 FULL ADDENDUM 2 rows (8 Dec 2026). Fiction: a video game.

| row | bat | what | env | green | red | grep |
|---|---|---|---|---|---|---|
| 18e | bat\18e_rescue_on.bat (replaces FULL 18) | the real unstick rescue still works (r7 pinned spots), headless merge02_reach, `--fixed-fps 60` | `REACH_UNSTICK_V61=on`, `REACH_UNSTICKDEPTH_V68=on`, `REACH_DESERTRIM_V67=on` | `UNSTICKRESCUE: PASS (r7 pinned n>=1, rescued by v68 ...)` | 19e (`REACH_UNSTICK_V61=off`): `UNSTICKRESCUE: FAIL` (nothing set down) | `^UNSTICKRESCUE` |
| 31c, 32c, 33c | FULL's, unchanged | E2 bare | as ROWS_FULL.md | as ROWS_FULL.md, plus 0 `SCRIPT ERROR` lines | as ROWS_FULL.md, plus 0 `SCRIPT ERROR` lines | as FULL |

- 18e/19e are 08d's bats byte for byte (sha 56c684b0 / d6af0220, LF as delivered by L0). Timeout 900 s each.
- Every other row in ROWS_FULL.md / ROWS_ADD1.md stays as it is. In ROWS_FULL.md read 18e/19e for 18/19.
