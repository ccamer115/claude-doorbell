# SHELLOPEN_V68 ADD3 DRAWBRIDGE rows: expected lines (cloud lab, Godot 4.7.2 headless --fixed-fps 60 unless said; logs in cloud/logs/)
| row | expect | cloud (log) |
|---|---|---|
| db00 | 12 SAME after the copy (8 MISSING + 4 DIFF before), needed files ok, COLLISION 2524f92a ok, MODEL 7fdb73af or 0f3f20c0 ok; ADD2b hooks 19 of 19 present, 0 BAD; ADD3 hook absent before db01, 0 BAD | lab: the same |
| db01 | HOOKS added: now 1 of 1 present; HOOKS 1 of 1 present, 0 absent, 0 BAD | lab: 1 of 1 |
| db11 bare on | D77SHOT: PASS. BUILT 205 shapes, 97 hulls, 19729 triangles, 44 groups; FRAMES worst < 0.002; OUT / MOUTH / BAY / EYE / POSE at REST, FLIGHT, PARKED, M25, M50, M75: AIR STOP 0, THROUGH 0, DEEP 0, EARLY 0, NEW HOLES 0; MOUTH PARKED clear 1377 (AIR STOP 0; today 1377); ZONES >= 98%; OWNGUN 8 of 8; MOVING after one tick 133 of 133; TICK still 0 sets, cycle about 76 a moving tick | PASS (d03_on: ZONES 614/620; TICK 13681 in 181 ticks, max 76) |
| db12 off (RED) | FAIL: BUILT, MOUTH PARKED AIR STOP 1377, THROUGH in every pose (today's 40-part shell) | FAIL 23 rows (d04) |
| db13 noback (RED, lab) | FAIL: EYE PARKED DEEP about 120; M25 / M50 / M75 NEW HOLES about 100 | FAIL 21 rows (d05) |
| db14 noexclude (RED, lab) | FAIL: MOUTH PARKED AIR STOP 1377, EARLY in the EYE and POSE rows, OWNGUN 0 of 8, ZONES about 60% | FAIL 17 rows (d07: ZONES 373/622) |
| db15 nofollow (RED, lab) | FAIL at the mid blends: M25 THROUGH / DEEP / EARLY about 221 / 136 / 81, M50 98 / 46 / 97, M75 82 / 34 / 69; MOUTH PARKED AIR STOP 1377; TICK 0 sets | FAIL 16 rows (d06) |
| db16 zoneshift (RED, lab) | FAIL on ZONES only | FAIL 1 row (d08: 244/620) |
| db21 real controller on | D77REAL: PASS (want built) 44 parts, shot body built: 205 shapes, 19729 triangles, 97 hulls, 44 groups; hook line true; switch true | PASS (d22) |
| db22 switch off | D77REAL: PASS (want none) shot body not built; switch false | PASS (d23) |
| db23 hook out | tool: "MATCHES master", 1 of 1 absent; D77REAL: FAIL (want built) hook line false, not built; tool: 1 of 1 present again | as expected (d24 + tool logs; lab controller df380550) |
| db24 with the clip node | D77REAL: PASS, clip node present; shape transforms set: INFO | PASS, 0 set (d25: nothing moves after set-up in an empty world) |
| db31 desert on | D77SHOT: PASS as db11 on the REAL Drawbridge (MOVING n/a; built by the game's set-up through the hook) | VOID (d21: the cloud desert game has no D77) |
| db32 desert off (RED) | FAIL (BUILT, MOUTH PARKED AIR STOP) | not run |
| db41 perf | 6 PERFD77 lines. On: about 4-5x off a round; shape transforms set about 76 a moving tick (max 76); follow loop about 80 us a moving tick. Off: 0 sets | d10: on 29.9 us a round (median of 3), off 6.3 us; NOTES 4 |
| db51 fire, Drawbridge | 6 FIREDESERT68 pelican lines (on / off x 3): frame and physics ms quiet / heavy fire; us a round | not run (VOID) |
| db52 fire, E2 | 9 FIREDESERT68 vulture lines (on / add1 / off x 3). Claude1's turn-on check: on vs add1 heavy-fire frame | cloud twin (headless): NOTES 5 |
| db61 E2 on | SHELLOPEN68: PASS as ADD2b st11 with SHOTTRI 160 shapes (132 convex hulls), 18946 triangles; ZONETAIL ok, fixed rounds read hull 4 of 4, deck hits reading engine_l / engine_r 0 | PASS (e03) |
| db62 E2 yaw 45 | PASS as db61 | PASS (e04) |
| db63 tailold (RED, lab) | FAIL on ZONETAIL only: fixed rounds read hull 0 of 4, deck hits reading engine_l / engine_r 17 | FAIL (e05) |
Grep: ^D77SHOT (rows + verdict), ^D77REAL, ^PERFD77, ^FIREDESERT68, ^SHELLOPEN68. Cloud row names: d03-d08 = db11-db16, d22-d25 = db21-db24,
d21 = db31, d10 = db41, f01-f03 = db52's headless twin, e03-e05 = db61-db63.
