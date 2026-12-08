# PC_BATCH 2026-12-08 \ e2: EDGECAPS_V68 Trebuchet E2 rows (31-35)

From Claude2 (cloud thread "Stop bodies sticking on sharp edges"), 8 Dec 2026. Fiction: a video game. Test runs only: no .bat or .ps1 here changes a file in your tree.
Unzip this into `PC_BATCH_2026-12-08\e2\`. It has its own `bat\`, `tree\`, `patches\` and writes its own `logs\` (e2\logs).

## Before the rows
1. Fold 95d and ANVIL_c first, then this (APPLY_EDGECAPS_E2.md: copy `tree\`, run the hook patcher `--apply`).
2. Set `TREE` and `GODOT` (top of each .bat, or `set` them first).
3. Run `bat\00b_preflight_e2.bat`. Expect `PREFLIGHT: 8 SAME, 0 DIFF, 0 MISSING`, and the hook check to print `already patched: 2 tagged lines`.
4. Run rows 31-33 one at a time, or `bat\99b_run_e2.bat` (headless, under a minute each, no cooldown needed). `set DRYRUN=1` prints only.

## Rows
Rows 31-33 are **headless** (`--fixed-fps 60`, bare mode: no desert, no art, low RAM). They use the REAL aboard.gd (with the hook), the REAL craft loader, edgecaps.gd and the REAL E2 collision file. The craft body is a stand-in built from the file's hull pieces, and the player is the controller's tick (ptick.gd) calling the REAL unstick (PT_REAL=1).
Env in 31-33: `PT_REAL=1`, `REACH_UNSTICK_V61=on`, `REACH_UNSTICKDEPTH_V68=on`, `REACH_CRAFTW1_V66=on`, `REACH_CRAFTW1_ROSTER_V66=on`, `REACH_CRAFTW1_WALK_V66=on`, `REACH_VULFIX_V66=off`, `REACH_VULENGINES_V66=off`.

| # | .bat | what | env on top | expected (green) | red / control | log line |
|---|---|---|---|---|---|---|
| 31 | 31_e2_bare_on | Fix on. The walk floor, 23 routes standing + crouched, 30 walks at the lock spots, refusal check, unstick set-downs | `REACH_EDGECAPS_V68=on` | `E2EDGE68: PASS (edgecaps_v68 on, mode bare) WALK 83/83, ROUTES standing 23 of 23 crouched 23 of 23 (DOOR in+out standing 2 of 2, crouched 2 of 2), LOCK 0 of 30 walks, REFUSE ok, unstick set-downs 0` | row 32 | `^E2EDGE68` |
| 32 | 32_e2_bare_red_off | 31's red: fix off (the game today) | `REACH_EDGECAPS_V68=off` | (this is the red) | `E2EDGE68: FAIL (edgecaps_v68 off, mode bare) WALK 71/83, ROUTES standing 20 of 23 crouched 23 of 23 (DOOR in+out standing 0 of 2, crouched 2 of 2), LOCK 8 of 29 walks, REFUSE -, unstick set-downs 0` (cloud; LOCK 8 or 9 from run to run) | same |
| 33 | 33_e2_bare_on_yaw45 | 31 with the craft turned 45 deg and moved (the heading where the cloud saw the -x stair-side lock) | `REACH_EDGECAPS_V68=on`, user arg `yaw=45` | the same PASS line as 31 | the cloud's caps-off run at 45 deg: `FAIL ... ROUTES standing 19 of 23 ... LOCK 4 of 29 walks` | same |
| 34 | 34_e2_desert_on (OPTIONAL) | 31 in the real desert (Rim on), with the real player and the real parked Vulture; windowed 1280x720, TESTS menu row `v66_desert_play_medium` env first | `REACH_DESERTRIM_V67=on`, the craftw1 switches, `REACH_EDGECAPS_V68=on`, **and the V68 fold's E2 binding switch: `set E2BIND=REACH_<that switch>=on` before the .bat** | the same PASS line with `mode desert` | row 35 | same |
| 35 | 35_e2_desert_red_off (OPTIONAL) | 34's red | as 34, `REACH_EDGECAPS_V68=off` | (red) | FAIL, as row 32 (guessed for the desert: WALK 71 and the door routes hold; the LOCK count may differ) | same |

- `E2EDGE68: VOID no Vulture with a walk floor` means the craftw1 switches are off, or (desert) no Vulture stands in the desert.
- `E2EDGE68: VOID the Vulture's collision file is not the Trebuchet E2's` means the E2 binding switch is off (rows 34-35).
- `WALK` under 83 with the switch ON means the collision file differs from 69eb44ca: the warning names the refused entry (APPLY step 4).

## Measured in the cloud (stub project: the real files listed above + no-op stubs for bind.gd, use_list.gd and the 3 vulghost scripts, cloud/stub_game)
- Bare mode, 24 headings (yaw 0, 15, ... 345):
  - Fix on: PASS at all 24 (LOCK 0 of 30 at each).
  - Fix off: FAIL at all 24 (routes standing 20 of 23, 19 at 45 deg; LOCK 3-9 of 29 per heading).
  - Logs: cloud/probe_yaw/.
- The shipped CRLF tree files, with a CRLF aboard.gd patched by the shipped patcher, in a fresh stub: on PASS, off FAIL (LOCK 9 of 29).
- The desert path in the stub (a stand-in at (37.5, 3.2, -21.4) turned 31 deg; found by its CraftW1 node; collision from the stub binding): on PASS, off FAIL.
- **Guessed for the game:** the desert rows' LOCK count (contact order in the full game differs). The door routes and WALK do not depend on contact order.
