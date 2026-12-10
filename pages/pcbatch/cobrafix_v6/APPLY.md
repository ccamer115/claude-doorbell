# COBRAFIX v6: why the Badger never "settled" (Claude1, 10 Dec 2026)

Fiction: a video game.

## Cause (reproduced in the cloud on the V68 fold2 tree)
The probe was boarding a Cobra that **survival had put away**. The V68 PLAY bat sets `REACH_SURVIVAL_V67=on`, so at the desert start
`desert_game_node._clear_rows_v67()` moves every motor-pool vehicle to (2400 + 30n, ground, 2400 + ...). It hides it, sets collision
layer/mask to 0, sets PROCESS_MODE_DISABLED and adds meta `rows_cleared_v67` ("ANVIL119: ... 25 parked vehicles put away" in the log).
The Cobra ends up at (2610, 75.8, 2400): flat, over a 13° slope, 1.7-3.3 m above the sand.
- Nothing ticks it. Its velocity reading stays frozen at (0, -0.2, 0): that is the "0.200 m/s creep". Its position never changes, and the 0.2 m/s is downward, not along the ground.
- Its six wheel rays (1.8 m long, starting 0.3 m up) never reach the sand. So `can_exit_at_rest_v58` is false, `may_board` is false, and the seat says "stop / land first".

It is not a physics creep and not the wait. The Esc/desload waits (v2-v5) can stay.

## Fix
1. **Run every Cobra row with `REACH_SURVIVAL_V67=off`** (row env, after the PLAY bat lines). The motor pool then stays parked at the base, and the Cobra sits at (6, 47, 150).
2. `tools/patch_cobrafix_v6.py <source>`: a fail-fast in `tests/cobralock/probe_cobra.gd`. The probe skips a put-away Cobra. If every Cobra was put away, it FAILs COBRA-BOARD at once and names the reason. Idempotent. Use `--check` to test the anchor without writing.
   Anchor = the `for vv in game.veh58: ... actor_id == "cobra" ... v = vv` loop. If the PC's v5 probe changed that loop, the patcher says FAIL and writes nothing. In that case, apply step 1 alone, which is the real fix.

## Cloud results (headless, V68 fold2 + V68_PLAY.bat base env, cloud_results/)
| row | want | got |
|---|---|---|
| v6_surv_off (cobra_badger_on equivalent) | COBRA-BOARD PASS | PASS (seat V58_cobra, role driver, mode ROVER) |
| v6_surv_off_unbind (red) | boards, then the red bites | BOARD PASS, then LOCK/HOLD FAIL (red works) |
| v6_surv_on_failfast | FAIL fast with the reason | FAIL in 39 s, "put away by survival" |

The probe got past boarding here. Also with survival off: PROMPT PASS, LOCK PASS (215 frames), HOLD PASS, UNLOCK PASS.
**COBRA-PAIR and COBRA-RAIL FAIL in the cloud** (0 rounds from one click). This is the V68 fold2 tree **without BADGER_R10** and headless. Judge those two on the PC; they are fire checks, not boarding.

## PC rows (x_pcedge)
Apply BADGER_R10, then COBRAFIX v5, then `python tools\patch_cobrafix_v6.py <source>`, then run:
- cobra_badger_on with `REACH_SURVIVAL_V67=off`: want COBRA-BOARD PASS
- red_unbind with `REACH_SURVIVAL_V67=off`: want BOARD PASS, LOCK FAIL
- (optional) cobra_badger_on with survival left on: want a fast FAIL that names "put away by survival"
