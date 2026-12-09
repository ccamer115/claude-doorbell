# SHELLOPEN_V68 ADD3 LICH rows: expected lines (cloud lab, Godot 4.7.2 headless --fixed-fps 60 unless said; logs in cloud/logs/; gate lines of every log in CHECKS_LI_ADD3.txt)
| row | expect | cloud (log) |
|---|---|---|
| li00 | 11 SAME after the copy (3 MISSING + 8 DIFF before); needed files ok; DRAWBRIDGE shottri_node.gd b1146d9d and d77_fakecraft.gd c00a8e50 ok; COLLISION 762952a1 ok; MODEL 2a380668 ok; SETUP LINE ok; ADD2b hooks 19 of 19 present, 0 BAD | lab: the same |
| li11 Lich bare on | W1SHOT: PASS. BUILT 132 shapes, 102 hulls, 16897 triangles, 5 groups; FRAMES worst 0.00000; OUT (3000) / MOUTH (135) / LIFT (13) / POSE at REST, FLIGHT, PARKED, BRIDGEOUT, M25, M50, M75 and BAY (136) / EYE (360) at REST, FLIGHT, PARKED: AIR STOP 0, THROUGH 0, DEEP 0, EARLY 0, NEW HOLES 0, CRACK 0. MOUTH clear 135 at every pose (today's shell stops all 135); EYE solid 338, THROUGH 0 (today 69); BAY solid 92, THROUGH 0 (today 33), clear 41 (today 5 stopped); LIFT clear 13 with the bridge in or the lift down, solid 13 at BRIDGEOUT (lift plate up over the shaft); ZONES >= 98%; OWNGUN 8 of 8; MOVING 214 of 214 after one tick; TICK 13 a moving tick (13 moving-group shapes), 0 still | PASS (c32: ZONES 588 of 598 = 98.3%) |
| li12 off (RED) | FAIL: BUILT, MOUTH AIR STOP 135, EYE THROUGH 69, BAY THROUGH 33 (today's 36-part shell) | FAIL 34 rows (c51) |
| li13 noback (RED, lab) | FAIL: back faces off (OUT, BAY, EYE, POSE) | FAIL 22 rows (c52) |
| li14 noexclude (RED, lab) | FAIL: shot queries do not skip the convex shell: MOUTH AIR STOP 135, OWNGUN, ZONES | FAIL 30 rows (c54) |
| li15 nofollow (RED, lab) | FAIL: built at the rest pose (hover, bridge in, lift up), does not follow: FLIGHT / PARKED / BRIDGEOUT and M25 / M50 / M75 (OUT, LIFT, POSE) | FAIL 15 rows (c53) |
| li16 zoneshift (RED, lab) | FAIL on ZONES only | FAIL 1 row (c55) |
| li17 dropbridge (RED, probe) | FAIL: BOARD_DOOR's shapes off after the build: POSE at every pose, OUT at PARKED / BRIDGEOUT / M25-M75 (a real hole: CRACK does not hide it) | FAIL 12 rows (c56) |
| li21 real controller on | W1REAL: PASS (want built) 40 parts, shot body built: 132 shapes, 16897 triangles, 102 hulls, 5 groups; set-up line true; switch true; INFO: vehsweep clip node (true only with vehsweep_clips_v66 on), moving groups from rest (engines 72 deg = the controller's flight-pose default; the body is built from the live pose) | PASS (c81) |
| li22 switch off | W1REAL: PASS (want none) shot body not built; switch false | PASS (c82) |
| li23 switch off, want built (RED) | W1REAL: FAIL (want built) not built | FAIL (c83) |
| li31 desert on (windowed) | W1SHOT: PASS as li11 on the REAL parked Lich (desert stand x about -4500, z 4240; MOVING n/a). VOID (exit 4) = no package Lich in this game: send logs | not run: the cloud lab's game is a stand-in with no roster craft |
| li32 desert off (RED) | FAIL (BUILT, MOUTH AIR STOP, EYE THROUGH) | not run |
| li41 perf | 6 PERFW1 lich lines. On: about 2.7x off a round; shape transforms 13 a moving tick (max 13); follow about 27 us a moving tick. Off: 0 sets | c71: on 26.2 / 27.5 / 28.7 us a round, off 10.2 / 11.4 / 9.8 (medians 27.5 vs 10.2) |
| li51 fire, Lich | 6 FIREDESERT68 lich lines (on / off x 3): frame and physics ms quiet / heavy fire; us a round; rounds on the craft (aim box +-8 m across, 1-9 m up, +-14 m along: the Lich's lower middle) | not run (needs the real game) |
| li61 Drawbridge recheck on | D77SHOT: PASS. BUILT 213 shapes, 105 hulls, 19298 triangles, 44 groups; every pose (REST, FLIGHT, PARKED, M25, M50, M75): 0 / 0 / 0 / 0, NEW HOLES 0, CRACK 0; MOUTH PARKED 1377 of 1377 clear; ZONES 614 of 620; MOVING 133 of 133; TICK 101 a moving tick | PASS (c31) |
| li62 Drawbridge dropgroup PIVOT_POD_L (RED) | FAIL | FAIL 12 rows (c46) |
| li63 Drawbridge off (RED) | FAIL | FAIL 23 rows (c41); also c42 noback 21, c43 nofollow 16, c44 noexclude 17, c45 zoneshift 1 (lab only, not in bats) |
| li64 Bombard recheck on | W1SHOT: PASS. BUILT 233 shapes, 210 hulls, 14735 triangles, 4 groups; every pose 0 / 0 / 0 / 0, NEW HOLES 0, CRACK 0; MOUTH PARKED clear 175; EYE PARKED THROUGH 0 of 255 (today 119); ZONES 1712 of 1738; TICK 6 a moving tick | PASS (c33) |
| li65 Bombard dropgroup RAMP (RED) | FAIL | FAIL 22 rows (c66); also c61 off 36, c62 noback 28, c63 nofollow 24, c64 noexclude 32, c65 zoneshift 1 |
| li66 perf rechecks | 6 PERFD77 + 6 PERFW1 longsword lines | c73 D77: on 30.2 us a round (median), off 5.9; 101 sets a moving tick. c72 Longsword: on 19.1, off 5.1; 6 sets |
| E2 regression (no bat: ADD2b's st11 row) | SHELLOPEN68: PASS, every line as before | c67 = b17 line for line (times aside) |
