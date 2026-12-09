# SHELLOPEN_V68 ADD2 rows: expected lines (cloud, bare, --fixed-fps 60; logs in cloud/logs/)
| row | expect | cloud |
|---|---|---|
| so00b | 4 SAME, needed files ok, COLLISION 69eb44ca ok; HOOK partial before so01b (ramp line present, setup line absent), present after | - |
| so01b | HOOK added; now present (ramp line, setup line) | lab: present (aboard.gd 62602d52) |
| so71 bare on | PASS: HOOK present, BUILT 246 pieces for 7 parts off; ADD2: 133 always pieces for 2 parts, 8 ramp-up pieces for 2 parts; at set-up true; MOUTH 874/874 (shut 827), out 574/574; BAY 22/22, 11/11; PODS 8/8 (up 8/8); PLATE DOWN through 0 of 324; PLATE UP through 0 of 144; REGIONS FAIL 0; NEW HOLES 0; RAMP UP = SHUT 135 of 135 | PASS |
| so72 off (RED) | FAIL: BUILT none, PODS 0/8, PLATE DOWN through 288, REGIONS FAIL 22, MOUTH 781/874 | FAIL |
| so73 yaw 45 | PASS as so71 | PASS |
| so74 nopods (RED) | FAIL: 0 always pieces, PODS 0/8 (up 0/8), MOUTH 870/874, REGIONS FAIL 16 (every pod/gear row) | FAIL |
| so75 add1pods (RED) | FAIL: ADD1's pods (ramp down only): PODS 8/8 (up 0/8), REGIONS FAIL 14 | FAIL |
| so76 noup (RED) | FAIL: 0 ramp-up pieces, REGIONS FAIL 2 (UP 139/153, UPPLATE 144/144) | FAIL |
| so77 oldhinge (RED) | FAIL: REGIONS FAIL 2 (HINGE 100/100, HINGEPLATE 20) | FAIL |
| so78 oldp7 (RED) | FAIL: part 7 as ADD1 (29 pieces): REGIONS FAIL 4 (HINGE 100, CABIN 189, CABING 130, HINGEPLATE 20) | FAIL |
| so79 nosetup (RED) | FAIL: at set-up false (built at the first ramp change, as ADD1) | FAIL |
| so65b noplate (RED) | FAIL: PLATE DOWN through 292; REGIONS FAIL 1 (HINGEPLATE NEW THROUGH) | FAIL |
| so80 hooks out | put-back: "HOOK removed: file sha MATCHES the file before any shellopen hook"; probe FAIL (HOOK absent, at set-up false); lines put back (present) | as expected |
| so81 desert on | PASS as so71 (the game's set-up + ramp hook; region lines pass the terrain, count the shell only) | not run (no ramp clip in the cloud) |
| so82 desert off (RED) | FAIL (PODS 0/8, PLATE DOWN through > 0) | not run |
| 34v E2 walk, desert | the same E2EDGE68 verdict as 34s / 34t / 34e | bare A/B: PASS off / shut / open |
Grep: ^SHELLOPEN68 (REGION lines, REGIONS, PODS, PLATE, UP vs TODAY, verdict), ^E2EDGE68 for 34v.
