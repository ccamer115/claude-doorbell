# SHELLOPEN_V68 ADD2b rows: expected lines (cloud, bare, --fixed-fps 60; logs in cloud/logs/; cloud row names st01-st09)
| row | expect | cloud |
|---|---|---|
| st00 | 9 SAME after the copy (3 DIFF + 6 MISSING before), needed files ok, COLLISION 69eb44ca ok; hooks 19 absent / 0 BAD before st01, 19 present after | - |
| st01 | HOOKS added; HOOKS 19 of 19 present, 0 absent, 0 BAD | lab: 19 of 19 |
| st11 bare on | PASS: SHOTTRI 160 shapes (132 convex hulls), 18489 triangles ramp up / down, convex on 88 down / 31 up; MOUTH rifle + plasma 874/874 (shut 827), out 574/574; BAY 22/22, 11/11; PODS 8/8 (up 8/8); PLATE DOWN through 0 of 324, UP 0 of 144; REGIONS 33 rows 0 FAIL (every region 0 air stops, 0 through, incl. EYEDOWN / EYEUP); NEW HOLES 0; RAMP UP = SHUT; ZONES ok (>= 98%); MOVING lag 0.00 ticks; OWNGUN 8/8 + 8/8; SHOTPATHS 15 of 15, def true, zone hooks 3 of 3 | PASS (ZONES 1302 + 5 overlap of 1317) |
| st12 yaw 45 | PASS as st11 (the craft turned 45 deg and moved to (12, -7)) | PASS |
| st13 off (RED) | FAIL: SHOTTRI not built, ADD2's shell (246 pieces), REGIONS FAIL 30 (eye lines through, pod / gear / cabin air stops) | FAIL |
| st14 noback (RED, lab) | FAIL: rounds fired inside get out (EYEDOWN / EYEUP through), PLATE DOWN through > 0, NEW HOLES > 0 | FAIL (REGIONS FAIL 33: eye 115 / 133 through; plate 107, NEW HOLES 3) |
| st15 noexclude (RED, lab) | FAIL: the convex shell stops rounds in open air again (REGIONS FAIL 33), OWNGUN 0 + 0 of 16 | FAIL |
| st16 zoneshift (RED, lab) | FAIL: ZONES 1030 of 1317 (78%) | FAIL |
| st17 ADD2 rows | PASS as ADD2's so71 (shottri off, probe tri=0: BUILT 246 pieces; ADD2: 133 always, 8 ramp-up) | PASS |
| st18 one hook out | tool: rifle_hit removed; probe FAIL: SHOTPATHS 14 of 15, missing fps/weapons/rifle.gd; tool: 19 of 19 present again | as expected |
| st19 all hooks out | tool: 14 files "MATCHES master"; probe FAIL: SHOTPATHS 0 of 12, def false, zone hooks 0 of 3, OWNGUN, REGIONS; tool: 19 of 19 again | as expected |
| st21 desert on | PASS as st11 with the real parked Vulture (game set-up builds the shot body, the ramp hook swaps poses; MOVING n/a) | not run (cloud desert has no ramp clip: VOID) |
| st22 desert off (RED) | FAIL (SHOTTRI not built, eye lines through) | not run |
| st31 perf | 8 PERFSHOT68 lines (today / ADD1 / ADD2 / ADD2b x ramp down / up); compare with NOTES 5 | cloud: NOTES 5 (indicative) |
| 34w E2 walk, desert | the same E2EDGE68 verdict as 34s / 34v | bare A/B: PASS shut / open, verdict lines the same as ADD2 |
Grep: ^SHELLOPEN68 (SHOTTRI, ZONES, MOVING, OWNGUN, SHOTPATHS, REGION lines, verdict), ^PERFSHOT68 for st31, ^E2EDGE68 for 34w.
