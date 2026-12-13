# REFILL 17 step 5: Y1 RINGGATES on R1 v3.1 + ringshape draft 3 + F2 v3 / F4 v2 (d3), 13 Dec ~21:15Z, cloud. Fiction: a video game.

**Result: ALL PASS, for both F2 variants.** DELTA PASS: the stack breaks no route that today's ground passes.

## Inputs
- **Routes:** CRV17C/R1/routes.json, R1 v3.1 (20:59Z, sha eec50f69). 22 vehicle routes and 12 foot routes.
- **Diffs, applied in order** on the cut tree (q2, main 895bbfae + v3):
  1. M7 rockvary
  2. M7_ADD1
  3. T1/F5 ringtor
  4. RINGSHAPE/draft3 diff (sha 29d53776; the draft 3 README says 4c6377b1, so check which copy is final)
- **Switches:** REACH_RINGSHAPE_V70=on, REACH_RINGTOR_V70=on.
- **F2 v3:** STEP3_R1/v3/v31/moves_r1v31d3_nospokes.json (020965aa), applied to ridgefix props.json (1cd99625) with `apply_moves.py`. Each move is checked by its index against its `from` position: 740/740 matched, 0 mismatches. That gives the props file passed as `--props`.
  - The full-spokes variant uses moves_r1v31d3.json (75aed173): 1,149/1,149 matched.
- **F4 v2:** STEP3_R1/v3/v31/f4v2_on_moves_r1v31d3_nospokes.json (ed41b747), passed as `--add-props` (768 boulders).
  - The full-spokes variant uses f4v2_on_moves_r1v31d3.json (ee2120f0, 787 boulders).
- **Height:** Rim v4 57fd7601. It is a stand-in for the map's 5e9edd82, as in every Y1 run.

## Gates
| gate | no-spokes (F2 thread's pick) | full spokes |
|---|---|---|
| tanks / light / hover, R1 routes reach Anvil, gate >= 28 m | 22/22, narrowest 34 m | 22/22, narrowest 34 m |
| foot, gate >= 3 m | 12/12, narrowest 14 m | 12/12, narrowest 14 m |
| survival infantry | 100 % of 64,403 landing cells | 100 % |
| survival Titan Beetles, straight lanes 24 m clear | 12/12, narrowest 116 m free | 12/12 |
| REDW (closed wall) / REDG (20 m gap) | both refused, as they should be | same |
| DELTA vs today | none broken | none broken |

## Arms, for attribution
These are on v3.1 routes. The F2/F4 used here is the version built before the d3 files (on v3 routes, without draft 3). Logs are in `arms/`.
- **Draft 3 alone** breaks A2-safer (tanks, 36 -> 28 m, no reach) and C2-safer (tanks and light, 36 -> 8 m at (273, 715)).
- **F2 plus that F2's rocks clears both:** draft 3 + F2 = PASS.
- **The earlier F4 v2 (non-d3)** closed D1-safer (36 -> 22 m at (-218, 367)) and D1-foot. The d3 F4 no longer does.

So draft 3 needs F2 v3 (d3) shipped with it. Draft 3 on its own fails two v3.1 safer lanes.

## Files
- `run_nospokes.out` and `run_full.out`: the full tables.
- `logs_*/`: cand, base, redw and redg .json/.log.
- `arms/`
- `apply_moves.py`
