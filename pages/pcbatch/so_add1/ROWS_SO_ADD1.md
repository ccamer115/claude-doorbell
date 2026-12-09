# SHELLOPEN_V68 ADD1 rows: expected lines (cloud, bare, --fixed-fps 60; logs in cloud/logs/)
| row | expect | cloud |
|---|---|---|
| so00a | 4 SAME, needed files ok, COLLISION 69eb44ca ok, HOOK present | - |
| so61 bare on | PASS: BUILT 109 pieces for 9 parts off; MOUTH rifle/plasma 874/874 (other 0); PODS 8/8; PLATE DOWN through 0 of 324; PLATE UP through 0 of 144; NEW HOLES 0; RAMP UP = SHUT 135 of 135 | PASS |
| so62 off (RED) | FAIL: PODS 0/8, PLATE DOWN through 288 of 324, MOUTH 781/874 | FAIL |
| so63 yaw 45 | PASS as so61 | PASS |
| so64 nopods (RED) | FAIL: PODS 0/8, MOUTH 870/874 (opening 4) | FAIL |
| so65 noplate (RED) | FAIL: PLATE DOWN through 292 of 324 | FAIL |
| so66 desert on | PASS (the game's hook opens the shell; terrain-blocked lines count as neither) | not run (no ramp clip in the cloud) |
| so67 desert off (RED) | FAIL | not run |
| 34t E2 walk, desert | the same E2EDGE68 verdict as 34s / 34e | bare A/B: PASS both |
Grep: ^SHELLOPEN68 (PODS, PLATE DOWN, PLATE UP, and the verdict), ^E2EDGE68 for 34t.
