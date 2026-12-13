# REFILL 17 step 5: Y1 RINGGATES on R1 v3.1 + ringshape draft 3 + F2 v3 / F4 v2 (d3), 13 Dec ~21:15Z, cloud. Fiction: a video game.

**Result: ALL PASS, for both F2 variants.** DELTA PASS: the stack breaks no route that today's ground passes.

## Inputs
- **Routes:** CRV17C/R1/routes.json, R1 v3.1 (20:59Z, sha eec50f69). 22 vehicle routes and 12 foot routes.
- **Diffs, applied in order** on the cut tree (q2, main 895bbfae + v3):
  1. M7 rockvary
  2. M7_ADD1
  3. T1/F5 ringtor
  4. RINGSHAPE/draft3 diff (sha 29d53776, written 21:06Z, 2,044 pieces; the README now agrees)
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

## Arms, for attribution, and the A2/C2-safer discrepancy (coordinator 21:16Z)
**Short answer:** neither tree moves those boulders. The two Y1 runs did not test the same draft 3, and the author's run did not test draft 3 at all.
1. **The author's Y1 ran with ringshape and ringtor OFF.**
   - The inputs line of `RINGSHAPE/draft3/logs/y1/cand.log` reads `ringtor_v70 off; ringshape_v70 off`. The switches are OFF in data, and the run set no `REACH_RINGSHAPE_V70=on`.
   - So its CAND was today's ground plus M7 (sizes only), and it passes trivially. It is not a draft 3 result.
2. **My first d3-only arm (~21:05Z) used an interim draft 3.**
   - The draft 3 diff on disk then gave `pieces.json` sha 9d08c07c, 1,967 pieces.
   - The diff was rewritten at 21:06Z (sha 29d53776, `pieces.json` f11b8206, 2,044 pieces, the README's current count).
   - On the interim pieces, A2-safer and C2-safer closed: C2 at 8 m, line-min 0 m at (530, 515). Log: `discrepancy/cand_d3_interim_1967.log`.
3. **Final draft 3 alone, re-run now on the same tree** (switches ON, `discrepancy/d3now_on.out`):
   - A2-safer and C2-safer pass at 36 m.
   - **One new break: D1-foot 16 -> 4 m, no reach.**
   - With switches OFF it passes, the same as the author's run.
4. **The full stack passes everything** (tables above): final draft 3 + F2 v3 d3 + F4 v2 d3. D1-foot passes there, so the d3 F2/F4 restore it.
5. **Trees:**
   - The cut tree (q2) = 8d973774 + main 895bbfae + I5 v3 (= 79967f4c) + N1 cut add-ons + I3 env gate + M6.
   - Those three extras touch only net, storm, pool-warm and cut-tool files (19 files). None is a file Y1 reads: no props, map, height, ringtor or ringshape data, and no tools/desert.
   - Same props (1cd99625), same height, same routes (eec50f69), same base table line for line.
   - **Either tree is right for the Monday stack for this gate.** Use the final draft 3 (29d53776) and run with the switches ON.
6. **For the ringshape author:**
   - Re-run Y1 with `REACH_RINGSHAPE_V70=on REACH_RINGTOR_V70=on`.
   - Draft 3 alone breaks D1-foot. It needs the d3 F2/F4 with it, or a foot gap at D1.

## Files
- `run_nospokes.out` and `run_full.out`: the full tables.
- `logs_*/`: cand, base, redw and redg .json/.log.
- `arms/`
- `apply_moves.py`
