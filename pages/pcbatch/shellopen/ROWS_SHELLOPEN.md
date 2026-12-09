# SHELLOPEN_V68: rows and the cloud's lines (bare mode, --fixed-fps 60; measured in the cloud, 9 Dec)
Logs: cloud/logs/ (so51-so54, the timing red, the cloud desert VOID, E2 walk A/B, bc51b-bc54b).

## so51 GATE (switch on)
SHELLOPEN68 TIMING: ok: down: open at 0.5 s false, at 1.0 s true; up: open at 0.5 s true, at 1.0 s false; down then up after 0.3 s: open at 1.2 s false (want [false, true, true, false, false])
SHELLOPEN68: PASS (shellopen_v68 on, mode bare, craft yaw 0) HOOK present, BUILT 64 pieces for 7 parts off, open true, REFUSE ok, TIMING ok, MOUTH rifle 870/874 (opening 0, other 4; shut 781), MOUTH plasma 870/874 (opening 0, other 4; shut 781), MOUTH out 574/574 (opening 0, other 0; shut 525), BAY rifle 22/22 (opening 0, other 0; shut 0), BAY plasma 22/22 (opening 0, other 0; shut 0), BAY out 11/11 (opening 0, other 0; shut 0), NEW HOLES 0, RAMP UP = SHUT 135 of 135 pose rows, OTHER SHELL (outside the opening, finding) 8

## so52 RED (switch off)
SHELLOPEN68 TIMING: n/a (switch off)
SHELLOPEN68: FAIL (shellopen_v68 off, mode bare, craft yaw 0) HOOK present, BUILT none (refused: ''), REFUSE ok, TIMING n/a (switch off), MOUTH rifle 781/874 (opening 89, other 4; shut 781), MOUTH plasma 781/874 (opening 89, other 4; shut 781), MOUTH out 525/574 (opening 49, other 0; shut 525), BAY rifle 0/22 (opening 22, other 0; shut 0), BAY plasma 0/22 (opening 22, other 0; shut 0), BAY out 0/11 (opening 11, other 0; shut 0), NEW HOLES 0, RAMP UP = SHUT 135 of 135 pose rows, OTHER SHELL (outside the opening, finding) 8

## so53 GATE (yaw 45, moved to (12, -7))
SHELLOPEN68 TIMING: ok: down: open at 0.5 s false, at 1.0 s true; up: open at 0.5 s true, at 1.0 s false; down then up after 0.3 s: open at 1.2 s false (want [false, true, true, false, false])
SHELLOPEN68: PASS (shellopen_v68 on, mode bare, craft yaw 45) HOOK present, BUILT 64 pieces for 7 parts off, open true, REFUSE ok, TIMING ok, MOUTH rifle 870/874 (opening 0, other 4; shut 781), MOUTH plasma 870/874 (opening 0, other 4; shut 781), MOUTH out 574/574 (opening 0, other 0; shut 525), BAY rifle 22/22 (opening 0, other 0; shut 0), BAY plasma 22/22 (opening 0, other 0; shut 0), BAY out 11/11 (opening 0, other 0; shut 0), NEW HOLES 0, RAMP UP = SHUT 135 of 135 pose rows, OTHER SHELL (outside the opening, finding) 8

## so54 RED (hook line removed; put back after)
SHELLOPEN68 TIMING: ok: down: open at 0.5 s false, at 1.0 s true; up: open at 0.5 s true, at 1.0 s false; down then up after 0.3 s: open at 1.2 s false (want [false, true, true, false, false])
SHELLOPEN68: FAIL (shellopen_v68 on, mode bare, craft yaw 0) HOOK absent, BUILT 64 pieces for 7 parts off, open true, REFUSE ok, TIMING ok, MOUTH rifle 870/874 (opening 0, other 4; shut 781), MOUTH plasma 870/874 (opening 0, other 4; shut 781), MOUTH out 574/574 (opening 0, other 0; shut 525), BAY rifle 22/22 (opening 0, other 0; shut 0), BAY plasma 22/22 (opening 0, other 0; shut 0), BAY out 11/11 (opening 0, other 0; shut 0), NEW HOLES 0, RAMP UP = SHUT 135 of 135 pose rows, OTHER SHELL (outside the opening, finding) 8

## lab RED for TIMING (cloud only
SHELLOPEN68 TIMING: FAIL: down: open at 0.5 s true, at 1.0 s true; up: open at 0.5 s false, at 1.0 s false; down then up after 0.3 s: open at 1.2 s false (want [false, true, true, false, false])
SHELLOPEN68: FAIL (shellopen_v68 on, mode bare, craft yaw 0) HOOK present, BUILT 64 pieces for 7 parts off, open true, REFUSE ok, TIMING FAIL, MOUTH rifle 870/874 (opening 0, other 4; shut 781), MOUTH plasma 870/874 (opening 0, other 4; shut 781), MOUTH out 574/574 (opening 0, other 0; shut 525), BAY rifle 22/22 (opening 0, other 0; shut 0), BAY plasma 22/22 (opening 0, other 0; shut 0), BAY out 11/11 (opening 0, other 0; shut 0), NEW HOLES 0, RAMP UP = SHUT 135 of 135 pose rows, OTHER SHELL (outside the opening, finding) 8

## so54 put-back (cloud lab, LF aboard.gd)
HOOK removed (line 164): file sha MATCHES the one before --apply; now absent
HOOK added (line 164, LF); now present

## bc51b-bc54b (blastcover probe b)
bc51b_bare_on: BLASTCOVER68: PASS (blastcover_v68 on, mode bare) HOOKS 4/4, CLOSED HULL blocked 6/6, OPENINGS + NEAR MISS hurt as before 7/7; 0.5 s
bc52b_bare_red_off: BLASTCOVER68: FAIL (blastcover_v68 off, mode bare) HOOKS 4/4, CLOSED HULL blocked 0/6, OPENINGS + NEAR MISS hurt as before 7/7, failed arms: pit_side, pit_front, pit_below, bay_side, bay_roof, doorway_wall; 0.4 s
bc53b_bare_red_shellhull: BLASTCOVER68: FAIL (blastcover_v68 on, mode bare, control shellhull) HOOKS 4/4, CLOSED HULL blocked 6/6, OPENINGS + NEAR MISS hurt as before 3/7, failed arms: inline_near, inline_far, doorway_ground, doorway_inside; 0.5 s
bc54b_bare_on_yaw45: BLASTCOVER68: PASS (blastcover_v68 on, mode bare) HOOKS 4/4, CLOSED HULL blocked 6/6, OPENINGS + NEAR MISS hurt as before 7/7; 0.4 s
BLASTCOVER68 ARM doorway_wall   expect blocked BLOCKED: bomb 0.0 (before 30.9, asked), shell 0.0 (before 30.9, asked), grenade 0.0 (before 46.2, asked), vehicle 0.0 (before 30.9, asked) -> ok [hull: VultureStandIn/WalkFloorV66] (doorway, blast behind side wall

## E2 walk with the shell cut (for 34s; cloud bare A/B, probe_e2_68.gd 1de74561, edgecaps on)
shut: E2EDGE68: PASS (edgecaps_v68 on, mode bare) WALK 110/110, ROUTES standing 23 of 23 crouched 23 of 23 (DOOR in+out standing 2 of 2, crouched 2 of 2), LOCK 0 of 29 walks, SWEEP 0 of 964 walks, JAMB34C LOCKED 0 CORNER 0 of 81 walks, REFUSE ok, unstick set-downs 0
cut:  "SHELLOPEN_LAB_OPEN: shell cut open true (pieces 64)" then the same verdict; every line of the two logs is identical (times aside).

## so55 / so56 desert
Not measurable in the cloud: the cloud tree's bind redirects only the collision file, so its parked Vulture has no ramp clip and the game never
lowers its ramp. The probe says so:
SHELLOPEN68 RAMP (mode desert): ramp_open false after 1200 more ticks, the game's hook opened the shell: false (opened 0); ramp clip none (this tree's Vulture has no ramp AnimationPlayer: the game never moves its ramp), flight_state parked, gear contacts 4
SHELLOPEN68: VOID (mode desert: the parked Vulture has no ramp clip in this tree, so the game's ramp hook cannot run; the bare rows measure the cut)
