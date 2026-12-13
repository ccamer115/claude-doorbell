# CRV17C RINGSHAPE DRAFT 2c: draft 2b plus a Titan Beetle keep-out (Y1 20:11Z). DEFAULT OFF, MONDAY. Claude2 cloud, 13 Dec ~20:25Z. Fiction: a video game.

`RINGSHAPE_DRAFT2C_ringshape_v70_on_v3_M7_F5.diff` (sha c67b1950) replaces 2b. It has the same apply order (M7, M7 ADD1, T1/F5, then this) and the same code; only the data changes.

**What changed from 2b:**
- `gauge/gen3.py` now refuses any piece inside r 525 m within game angles 355-95° (the Spire arc). Beetles spawn on r 475 m there and drive straight in with no nav, so this keeps them 50 m off the spawn ring and clears their straight lanes to the pad.
- The 5 callouts Y1 flagged (tors RS0845-0847 at r 470-474 m, 15-20°; pedestals RS0848/0849 at r ~492 m, 77.5°) are no longer built: 0 pieces sit in the keep-out.
- Those callout spots need re-placing outside r 525 in R1 v3.

**Y1** (`bash CRV17C/Y1/run_ring_gates.sh --tree <79967f4c> --height <Rim v4> --routes R1/routes.json --diff M7 --diff M7_ADD1 --diff T1/F5 --diff this`, REACH_RINGSHAPE_V70=on, REACH_RINGTOR_V70=on; log in `logs/y1_run.out`):
- **Titan Beetles: PASS 12/12** (draft 2b had 8/12). The narrowest lane is 52 m free.
- **DELTA: PASS.** Ringshape breaks no R1 route.
- REDW and REDG fail as they should.
- CAND is still RED overall, but only on routes that already fail on today's ground: C1 (26 m), C2-safer, D1-safer, D2-short_risky (the 40° step in the south butte gap, 4 m) and D2-safer. These need the R1 v3 reroute or a terrain cut, not a ringshape change.
- Foot 13/13 and survival infantry pass.

**Other checks (logs/):**
- RW second level 0.265 PASS; pocket sectors 2 PASS; sector A 0.074 PASS.
- R1 lanes at least 37 m clear; R1 routes 23/23 bent.
- Near rock bodies max 395 within 300 m (budget 400).
- Godot RS gauge PASS on; reds (env off, nofit) FAIL.
- Sightlines past 400 m: 0.152 (target 0.12). Still red.
- Pieces: 2,091.

**Open:** refit on R1 v3 (re-place the skipped callouts there), E hull art, ravine and wash stamps, triangles via a PC frame row, nav rebake.
