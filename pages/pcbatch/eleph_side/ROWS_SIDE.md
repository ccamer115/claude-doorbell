# EDGECAPS_V68 ELEPHANT SIDE: rows and the cloud's lines (bare mode, --fixed-fps 60, PT_REAL=1, unstick + unstickdepth + toewedge on)
Logs: cloud/logs/36k_on.log, 37k_off.log, 38k_nowedge.log, 39k_noside.log (full runs, 4 at once: 567, 901, 569, 561 s); measure_routes_only_riser_file.log (the measuring run, RISER file, routes only).

## 36k GATE (switch on)
    ELEDGE68 POSTS set-downs 1 (all set-downs so far: ["NUDGE -7.20,+0.00,-13.15 x1"])
    ELEDGE68 SIDESTEP h 1.90: 16 of 16 legs over the side / bow steps arrived, bodies at the 9 old stops: [0, 0, 0, 0, 0, 0, 0, 0, 0] directions dead -> ok
    ELEDGE68 SIDESTEP h 1.15: 16 of 16 legs over the side / bow steps arrived, bodies at the 9 old stops: [0, 0, 0, 0, 0, 0, 0, 0, 0] directions dead -> ok
    UNSTICK ELEDGE68: set-downs 1, pinch ticks 3343 FAIL (test starts inside the hull, not counted: set-downs 0, pinch 75)
    ELEDGE68: FAIL (edgecaps_v68 on, mode bare, SIDE ADDENDUM) HOOK present, CAPS 63/63 + swapped 2/2, REFUSE ok, JAMB 2.300 / 2.300, POSTS ok, WALKIN LOCKED +0.00: 0, -0.15: 0, +0.03: 0, ENDS LOCKED +0.00: 0, -0.15: 0, +0.03: 0, REAR LOCKED +0.00: 0, -0.15: 0, +0.03: 0, ROUTES standing 30 of 30, crouched 30 of 30 (LOCKED 0, STOPPED 0), RISER ok (standing arrived, 0 of 8 dead at the old stop, crouched arrived, 0 of 8 dead at the old stop), SIDESTEPS ok (standing 16 of 16, 0 of 72 dead at the old stops, crouched 16 of 16, 0 of 72 dead at the old stops), unstick set-downs 0 (+ track-end walk-ins 0, rear-corner walk-ins 0, pillar/post walk-ins 1); 567 s
-> every route (30 of 30), RISER and SIDESTEPS pass at both heights; the FAIL is the one -x rear pillar set-down again (the same as RISER 36j; NOTES_RISER b; the PC's 36j decides).

## 37k RED (switch off)
    ELEDGE68: FAIL (edgecaps_v68 off, mode bare, SIDE ADDENDUM) HOOK present, CAPS 0/63 + swapped 0/2, REFUSE n/a (switch off), JAMB 1.660 / 1.668, POSTS FAIL (pillar -x 25/25 in (touched 25), pillar +x 22/23 in (touched 22), post -x 5/9 in (touched 5), post +x 5/9 in (touched 5)), WALKIN LOCKED +0.00: 77, -0.15: 95, +0.03: 85, ENDS LOCKED +0.00: 12, -0.15: 1, +0.03: 14, REAR LOCKED +0.00: 0, -0.15: 3, +0.03: 1, ROUTES standing 18 of 30, crouched 20 of 30 (LOCKED 1, STOPPED 21), RISER FAIL (standing STOPPED, crouched STOPPED), SIDESTEPS FAIL (standing 7 of 16, 8 of 72 dead at the old stops, crouched 8 of 16, 9 of 72 dead at the old stops), unstick set-downs 0 (+ track-end walk-ins 4, rear-corner walk-ins 12, pillar/post walk-ins 0); 901 s
-> fails as it should: route 14 and the 9 straight side / bow legs stop at both heights; the rest are the switch-off sites as in 37j.

## 38k RED (switch on, the rear riser wedge off: redwedge=1)
    ELEDGE68 REDWEDGE: the riser wedge taken off the walk body after the build: 1 shape(s) (the red: route 14 must stop again)
    ELEDGE68 RISER h 1.90: route 14 stopped at (0.0, 1.48, -2.02) -> FAIL
    ELEDGE68 RISER h 1.15: route 14 stopped at (0.0, 1.48, -2.02) -> FAIL
    UNSTICK ELEDGE68: set-downs 1, pinch ticks 3677 FAIL (test starts inside the hull, not counted: set-downs 0, pinch 75)
    ELEDGE68: FAIL (edgecaps_v68 on, mode bare, SIDE ADDENDUM) HOOK present, CAPS 63/63 + swapped 2/2, REFUSE ok, JAMB 2.300 / 2.300, POSTS ok, WALKIN LOCKED +0.00: 0, -0.15: 0, +0.03: 0, ENDS LOCKED +0.00: 0, -0.15: 0, +0.03: 0, REAR LOCKED +0.00: 0, -0.15: 0, +0.03: 0, ROUTES standing 29 of 30, crouched 29 of 30 (LOCKED 0, STOPPED 2), RISER FAIL (standing STOPPED, crouched STOPPED), SIDESTEPS ok (standing 16 of 16, 0 of 72 dead at the old stops, crouched 16 of 16, 0 of 72 dead at the old stops), unstick set-downs 0 (+ track-end walk-ins 0, rear-corner walk-ins 0, pillar/post walk-ins 1); 569 s
-> fails on route 14 only (STOPPED 2), SIDESTEPS ok: the bow wedge (same size) stays.

## 39k RED (switch on, the 7 side / bow / corner wedges off: redside=1)
    ELEDGE68 REDSIDE: the side / bow / corner wedges taken off the walk body after the build: 7 shape(s) (the red: the side and bow legs must stop again)
    ELEDGE68 SIDESTEP h 1.90: 7 of 16 legs over the side / bow steps arrived, bodies at the 9 old stops: [1, 1, 1, 1, 1, 0, 1, 1, 1] directions dead; stopped: side step x -4.46: strip -> up onto the platform at z 0.5 at (-4.73, 1.48, 0.5); side step x -4.46: strip -> up onto the platform at z 4.0 at (-4.73, 1.48, 4.0); side step x -4.46: strip -> up onto the platform at z 7.5 at (-4.73, 1.48, 7.5); si
    ELEDGE68 SIDESTEP h 1.15: 7 of 16 legs over the side / bow steps arrived, bodies at the 9 old stops: [1, 1, 1, 1, 1, 1, 1, 1, 1] directions dead; stopped: side step x -4.46: strip -> up onto the platform at z 0.5 at (-4.72, 1.48, 0.5); side step x -4.46: strip -> up onto the platform at z 4.0 at (-4.72, 1.48, 4.0); side step x -4.46: strip -> up onto the platform at z 7.5 at (-4.72, 1.48, 7.5); si
    UNSTICK ELEDGE68: set-downs 1, pinch ticks 2436 FAIL (test starts inside the hull, not counted: set-downs 0, pinch 67)
    ELEDGE68: FAIL (edgecaps_v68 on, mode bare, SIDE ADDENDUM) HOOK present, CAPS 63/63 + swapped 2/2, REFUSE ok, JAMB 2.300 / 2.300, POSTS ok, WALKIN LOCKED +0.00: 0, -0.15: 0, +0.03: 0, ENDS LOCKED +0.00: 0, -0.15: 0, +0.03: 0, REAR LOCKED +0.00: 0, -0.15: 0, +0.03: 0, ROUTES standing 21 of 30, crouched 21 of 30 (LOCKED 0, STOPPED 18), RISER ok (standing arrived, 0 of 8 dead at the old stop, crouche
-> fails on the 9 straight side / bow legs at both heights (STOPPED 18), RISER ok.
