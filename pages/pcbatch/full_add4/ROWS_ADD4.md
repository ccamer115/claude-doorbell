# EDGECAPS_V68 FULL ADDENDUM 4 rows (8 Dec 2026). Fiction: a video game.

| row | bat | change | green | red | grep |
|---|---|---|---|---|---|
| 16k / 17k | ADD3's bats (copies) | fbwalk.gd ADD4: + the bay-mouth zone (rescue expected) | `UNSTICKWALK: PASS set-downs 0 (...; mouth rescues apart: r, touch set-downs there 0)`; every mouth rescue > 5 mm inside | 17k: `UNSTICKWALK: FAIL set-downs > 0`; mouth set-downs print as TOUCH SET-DOWN | `^UNSTICKWALK` |
| 28 | FULL's bat (copy) | probe_anvil68.gd ADD4: CAPS counts the Anvil's own refusals only | `ANVIL68: PASS` (E2 refusals listed as not counted) | 29r | `^ANVIL68` |
| 29r | bat\29r_anvilc_red_refuse.bat (new) | row 28 + `--redrefuse` (a real loader refusal of anvil_v68) | - | `ANVIL68 CAPS ... refused ["anvil_v68", ...] -> FAIL`, `ANVIL68: FAIL` | `^ANVIL68` |

Rows 29 (off) and 30 (merged) keep FULL's bats and expectations (the off arm has no refusals either way). Timeouts 1500 s.
