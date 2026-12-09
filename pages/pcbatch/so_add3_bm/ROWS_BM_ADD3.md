# SHELLOPEN_V68 ADD3 BOMBARD rows: expected lines (cloud lab, Godot 4.7.2 headless --fixed-fps 60 unless said; logs in cloud/logs/)
| row | expect | cloud (log) |
|---|---|---|
| bm00 | 7 SAME after the copy (6 MISSING + 1 DIFF before); needed files ok (ADD3 DRAWBRIDGE's shottri_node.gd b1146d9d and d77_fakecraft.gd c00a8e50 SAME); COLLISION 3d666ac2 ok; MODEL 420c11c0 ok; SETUP LINE ok (aboard.gd -> shellopen.gd ensure -> shottri ensure); ADD2b hooks 19 of 19 present, 0 BAD | lab: the same |
| bm11 bare on | W1SHOT: PASS. BUILT 196 shapes, 173 hulls, 16269 triangles, 4 groups; FRAMES worst < 0.002; OUT / MOUTH / BOMBBAY / POSE at REST, PARKED, BAYOPEN, OPEN, M25, M50, M75 and BAY / EYE at REST, PARKED, OPEN: AIR STOP 0, THROUGH 0, DEEP 0, EARLY 0, NEW HOLES 0; MOUTH PARKED clear 175 (AIR STOP 0; today 175); EYE PARKED solid 255 (THROUGH 0; today 119); BAY clear 60 (AIR STOP 0; today 21); ZONES >= 98%; OWNGUN 8 of 8; MOVING after one tick 192 of 192; TICK 6 a moving tick | PASS (b04: ZONES 1712 of 1738 = 98.5%) |
| bm12 off (RED) | FAIL: BUILT, MOUTH PARKED AIR STOP 175, EYE PARKED THROUGH 119 (today's 19-part shell) | FAIL 36 rows (b05) |
| bm13 noback (RED, lab) | FAIL: back faces off: MOUTH PARKED THROUGH 20 / NEW HOLES 20, EYE PARKED DEEP 43, M25 OUT DEEP about 1500 | FAIL 28 rows (b06) |
| bm14 noexclude (RED, lab) | FAIL: shot queries do not skip the convex shell: MOUTH PARKED AIR STOP 175, EARLY in OUT / EYE / POSE, OWNGUN, ZONES about 28% | FAIL 32 rows (b08: ZONES 579 of 2073) |
| bm15 nofollow (RED, lab) | FAIL: built at the rest pose (ramp and doors shut), does not follow: PARKED / OPEN MOUTH AIR STOP 175, EYE PARKED AIR STOP 5; mid blends M25 / M50 / M75 DEEP (M25 MOUTH 10, BOMBBAY 40); BAYOPEN BOMBBAY; TICK 0 sets | FAIL 24 rows (b07) |
| bm16 zoneshift (RED, lab) | FAIL on ZONES only | FAIL 1 row (b09: 1641 of 1738 = 94.4%) |
| bm21 real controller on | W1REAL: PASS (want built) 23 parts, shot body built: 196 shapes, 16269 triangles, 173 hulls, 4 groups; set-up line true; switch true; flight_state parked, aboard ramp_open true; shape transforms set: INFO | PASS (b11: 182 set in 3 s: the ramp clip ran) |
| bm22 switch off | W1REAL: PASS (want none) shot body not built; switch false | PASS (b12) |
| bm23 switch off, want built (RED) | W1REAL: FAIL (want built) not built | FAIL (b13) |
| bm31 desert on (windowed) | W1SHOT: PASS as bm11 on the REAL parked Longsword (desert_game_node parks it on the pad's first air column, x about 175, z -60, turned 90 deg; MOVING n/a; built by the game's craftw1 set-up). VOID (exit 4) = no package Longsword in this game: send logs | not run: the cloud lab's game is a stand-in with no roster craft (b15 VOID) |
| bm32 desert off (RED) | FAIL (BUILT, MOUTH PARKED AIR STOP 175, EYE PARKED THROUGH) | not run |
| bm41 perf | 6 PERFW1 lines. On: about 4x off a round; shape transforms set 6.0 a moving tick (max 6); follow about 25 us a moving tick. Off: 0 sets | b14: on 19.4 us a round (median of 3), off 5.1 us; NOTES 3 |
| bm51 fire, Bombard | 6 FIREDESERT68 longsword lines (on / off x 3): frame and physics ms quiet / heavy fire; us a round; rounds on the craft (fire_desert_68.gd aims at the fuselage: +-8 m across, 1-9 m up, +-14 m along) | not run (needs the real game) |
