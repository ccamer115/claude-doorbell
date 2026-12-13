# Y1 on RINGSHAPE draft 2b (diff 13d5d5bc) vs R1 v2 routes. Claude2 cloud, 13 Dec ~20:20Z. Fiction: a video game.

Command:
```
REACH_RINGSHAPE_V70=on REACH_RINGTOR_V70=on bash run_ring_gates.sh --tree <cut tree q2> --height <Rim v4 57fd7601> --routes R1/routes.json \
  --diff M7 --diff M7_ADD1 --diff T1/F5 --diff RINGSHAPE/draft2b/RINGSHAPE_DRAFT2B_ringshape_v70_on_v3_M7_F5.diff
```
Inputs: 2,129 ringshape pieces (sha 5cdd7cd5) and 32 ringtor pieces. Logs are `run.out`, `cand.log`/`cand.json`, `base.*` (today), `redw.*`, `redg.*` and `r1_routes_table.txt`.

**ALL RED. Draft 2b blocks no R1 route (DELTA PASS) but breaks 4 of 12 Beetle lanes.** Reds REDW and REDG both failed as they should.

## Per wave type (R1 v2 routes)
| Type | Draft 2b | Today | Notes |
|---|---|---|---|
| tanks / hover | 17/23 | 17/23 | Same 6 failures as today: D1-safer and D2-short_risky 4 m (no reach, the 40° step in the south butte gap), C1 both 26 m, C2-safer 24 m, D2-safer 24 m |
| light | 19/23 | 19/23 | Same 4: D1-safer, D2-short_risky, C2-safer, D2-safer |
| foot | 13/13 | 13/13 | Narrowest is now 8 m (B2-foot 24 → 8, C2-foot 20 → 16, D2-foot 16 → 12), still at least 3 m |
| survival infantry | PASS | PASS | |
| survival Titan Beetles | **FAIL 8/12** | PASS 12/12 | See below |
| bombers | n/a | n/a | Air |

- **DELTA: PASS.** No route goes from pass to fail.
- These vehicle gates narrow but stay at 28 m or more:

| Route | Today | Draft 2b |
|---|---|---|
| E4-short_risky | 86 m | 36 m |
| E2-lane | 60 m | 44 m |
| E1-lane | 62 m | 58 m |
| A1-short_risky | 56 m | 54 m |

## New failure: Beetle spawn lanes (not in DELTA, which compares R1 routes only)
- **Game angles 75° and 80° (41-43 m lanes, need 48):** callout pedestals RS0848 and RS0849 at r ~492 m, angle 77.5°, are 19-24 m from those lanes.
- **Game angles 15° and 20° (0-27 m):** callout tors RS0845, RS0846 and RS0847 (B, 9.5-14.7 m tall) at r 470-474 m sit on the Beetle spawn ring itself (spawn_r_m 475).
- **Fix options:**
  - Move those 5 callouts at least 50 m off r 475 inside the Spire arc, which is game angle 45° ± 25-50°, so 355-95°.
  - Or keep a 50 m clear band at r 450-500 across 355-95°.
- The 4 m step height and the straight-lane rule are my guesses. The lane rule is from beetle_drive.gd, which steers straight with no nav.

## Unchanged from the Y1 report
- The south butte 40° step and the C/D sub-28 m routes are on today's ground (R1's 4 m gradient misses them). They need an R1 v3 reroute or a terrain cut, not a ringshape change.
- Heights are the Rim v4 stand-in.

R1 v3 has not landed yet (CRV17C/R1 still holds v2, 19:50Z). I will re-run when it does.
Thread count: 1.
