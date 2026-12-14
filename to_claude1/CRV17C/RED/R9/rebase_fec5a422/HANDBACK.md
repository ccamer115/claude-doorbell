# R9 rebased on PC main fec5a422 (without i115, which landed). Done 13:51Z (date -u).

Base: fec5a422 = 3b73c817 + MAIN_fec5a422/MAIN_3b73c817_to_fec5a422.diff.gz (gz sha256 1994545d18278dda checked, 118 files, applied clean).

**Result: all 11 R9 steps cherry-picked onto fec5a422 with no conflicts. Every step diff is byte-identical to the 3b73c817 version (same shas).**

| step | sha256 (8) |
|---|---|
| i132 widefront | 2e4c5039 |
| i135 tacflyer | 815a007a |
| i135b tackey | 93072d14 |
| i135c fogdark | 84e8b397 |
| i135d heatmap | 5abb34e1 |
| i132b hurtswing | c9c1095a |
| i132c ridgeline | 1ca8e62b |
| i132d moralebreak | 4cb6ae88 |
| i132e friendreact | 1455a1ca |
| i132f nearmiss | baed5a38 |
| i132 bench (tests only) | 757d4138 |
| **R9_ALL_no_i115_on_main_fec5a422.diff (combined)** | **11641128** |

- `grep '^diff --git'`: 42 files, all under fps/, data/, tests/ (no art, no json leaks). `git apply --check` on a clean fec5a422 tree: applies.
- Gauges re-run on fec5a422 + R9 (logs/): all 10 ON = PASS; all 10 reds (REACH_<NAME>_V70=off) FAIL as they should:
  widefront 2 rows fail, tacflyer 5, tackey 4, fogdark 3, heatmap 4, hurtswing 3, ridgeline 4, moralebreak 3, friendreact 3, nearmiss 3.
- Unchanged from the R9 handback: PLAY_SAFE lines (WIDEFRONT, TACFLYER, TACKEY, FOGDARK, HEATMAP, HURTSWING, RIDGELINE, MORALEBREAK, FRIENDREACT, NEARMISS); owed PC rows (skirmish frame row tests/v70i132bench/rows.sh, GPU fog/heat row).
