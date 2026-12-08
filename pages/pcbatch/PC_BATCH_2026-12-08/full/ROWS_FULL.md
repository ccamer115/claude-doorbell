# PC_BATCH 2026-12-08 \ full: every current EDGECAPS_V68 row in one place

From Claude2 (cloud thread "Stop bodies sticking on sharp edges"), 8 Dec 2026. Fiction: a video game.
Test runs only: no .bat or .ps1 here changes a file in your tree. L0 packs and ships this; the design is Claude2's.
Unzip it into `PC_BATCH_2026-12-08\full\`. It has its own `bat\`, `tree\`, `tools\`, and it writes its own `logs\` (full\logs).
The rows are the site packages' own rows, copied unchanged except for the Rim line below. Results from the site folders count:
a row already run there needs no rerun here, unless its files changed (only the Elephant's loader did, and E2/#95/Anvil were re-checked with it in the cloud).

## Before the rows
APPLY_FULL.md, then `bat\00_preflight_full.bat`: `PREFLIGHT: 19 SAME, 0 DIFF, 0 MISSING` (18 SAME + edgecaps.json DIFF once the switch is ON),
`HOOK pelsite.gd present`, the anvil and aboard patchers' `already patched`, `HOOK present`. Set `TREE` and `GODOT` first. One Godot at a time.
**Rim ON (Claude1 08:33Z):** rows 16, 17 and 28-30 were written before the Rim ruling. Here they also set `REACH_DESERTRIM_V67=on`, as every other desert row does.

## Rows (decisive row, then its red)
| # | .bat | site / check | env highlights | green | red (row) | log line |
|---|---|---|---|---|---|---|
| 01g | 01g_lip95_on | #95 caps (95e): 23 crouched walks across the bay lip (fbwalk 08f `--route=lip95`), windowed, Rim | #95 switches, `REACH_EDGECAPS_V68=on`, `REACH_UNSTICKDEPTH_V68=on` | `LIP95: PASS ... 0 stopped at the bay lip, 0 locked` (stops on the drawn hull print "by design") | 02g: `LIP95: FAIL`, lip stops counted (02f had 8) | `LIP95` |
| 16 | 16_rear95_stand_on | unstickdepth_v68: 10 standing lines into the #95 bay, windowed | caps on, `REACH_UNSTICKDEPTH_V68=on` | `UNSTICKWALK: set-downs 0` | 17 (`=off`): set-downs > 0 | `UNSTICKWALK` |
| 18 | 18_rescue_on | the real unstick rescue still works (r7 frozen spots + a vehicle put onto the player), headless | `REACH_UNSTICK_V61=on`, `REACH_UNSTICKDEPTH_V68=on` | `UNSTICKRESCUE: PASS` | 19 (`REACH_UNSTICK_V61=off`): FAIL, the pinned spots stay pinned | `UNSTICKRESCUE` |
| 20e | 20e_lean_on | unstickdepth_v68: 90 head-on leans on the Anvil's walls, windowed, Rim | Anvil env, caps on, `REACH_UNSTICKDEPTH_V68=on` | `LEAN: PASS` (set-downs 0, touch_skips > 0) | 21e (`=off`): `LEAN: FAIL` (cloud 11-13 set-downs) | `LEAN` |
| 28 | 28_anvilc_on | Anvil caps (ANVIL_c), box collision, windowed | Anvil env, `REACH_ANVILCOLLMERGE_V67=off`, `REACH_EDGECAPS_V68=on` | `ANVIL68: PASS (edgecaps_v68 on) CAPS 532/532, STAIRS up 14 of 14 down 14 of 14, DECK up+down 10 of 10, ALONG 6 of 6, CORNER ... graze LOCKED 0 of 10, LOCKS 0 of 31, unstick set-downs 0` | 29 (`=off`): `ANVIL68: FAIL ... CAPS 0/532 ...` | `ANVIL68` |
| 30 | 30_anvilc_merged_on | 28 with the V67 merged wall chunks | `REACH_ANVILCOLLMERGE_V67=on` | 28's PASS line | 29 | same |
| 31c | 31c_e2c_bare_on | Trebuchet E2 walk floor (e2c), headless bare | craftw1 switches, `REACH_EDGECAPS_V68=on` | `E2EDGE68: PASS ... WALK 108/108, ROUTES standing 23 of 23 crouched 23 of 23, LOCK 0 of 29 walks, SWEEP 0 of 964 walks ..., REFUSE ok, unstick set-downs 0` | 32c (`=off`): FAIL, WALK 71/108 | `E2EDGE68` |
| 33c | 33c_e2c_bare_on_yaw45 | 31c turned 45 deg | `yaw=45` | 31c's PASS | (cloud red at 45: FAIL) | same |
| 34c | 34c_e2c_desert_on | 31c in the real desert, real player, real Vulture, windowed, Rim | `%E2BIND%` = `REACH_FFX02_TREBUCHET_E2_V66=on` by default (Claude1 09:42Z) | `E2EDGE68: PASS (edgecaps_v68 on, mode desert) ...` | 35c (`=off`): FAIL, WALK 71/108 | same |
| 36h | 36h_eleph_bare_on | Elephant caps, headless bare, 3 ride heights | `REACH_TOEWEDGE_V66=on`, `REACH_EDGECAPS_V68=on` | `ELEDGE68: PASS ... CAPS 31/31, REFUSE ok, WALKIN LOCKED 0/0/0, ENDS LOCKED 0/0/0, ROUTES 13 of 14 both (LOCKED 0) ...` | 37h (`=off`): FAIL, WALKIN 77/95/85, ENDS 12/1/10 | `ELEDGE68` (read the `ELEDGE68:` line; the `UNSTICK` line above it counts the track-end finding too) |

- Timeouts: 900 s (01g-21e, 31c-33c), 1500 s (28-30, 36h-37h), 2400 s (34c-35c).
- `99_run_full.bat` runs the preflight and all 18 rows in table order (each green row before its red).
- **Superseded rows (do not run them for EDGECAPS_V68):** 01 (held), 01d/02d (95d), 01e/02e (08d), 01f/02f (08e), 20/21 (replaced by 20e/21e),
  22-24 (ANVIL), 25-27 (ANVIL_b), 31-35 (e2), 31b-35b (e2b). Their results stay valid history; the switch decision uses the rows above.

## Switch ON
When the green rows above PASS and their reds FAIL: `"edgecaps_v68": true` in data/v68/edgecaps/edgecaps.json (#95, Anvil, E2, Elephant together)
and `"unstickdepth_v68": true` in data/v61/veh.json flags (patches/data__v61__veh.json.txt).
If one site's row fails, the switch can still go ON for the rest only by taking that site's data file out (its loader call then adds nothing):
pelsite95.json, anvil_v68.json, vulture_v68.json or vehicles_v68.json. Say which in the FOLD_LOG.
