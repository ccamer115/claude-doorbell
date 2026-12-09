# EDGECAPS_V68 ELEPHANT RISER: rows and the cloud's lines (bare mode, --fixed-fps 60, PT_REAL=1, unstick + unstickdepth + toewedge on)
Logs: cloud/logs/36j_on.log, 37j_off.log, 38j_nowedge.log (full runs: 503 s, 873 s, 500 s); posts_only_*.log (POSTS alone: ground=9 ends=0 rear=0 routes=0).

## 36j GATE (switch on)
ELEDGE68: FAIL (edgecaps_v68 on, mode bare, RISER ADDENDUM) HOOK present, CAPS 56/56 + swapped 2/2, REFUSE ok, JAMB 2.300 / 2.300, POSTS ok,
WALKIN LOCKED +0.00: 0, -0.15: 0, +0.03: 0, ENDS LOCKED +0.00: 0, -0.15: 0, +0.03: 0, REAR LOCKED +0.00: 0, -0.15: 0, +0.03: 0,
ROUTES standing 14 of 14, crouched 14 of 14 (LOCKED 0, STOPPED 0), RISER ok (standing arrived, 0 of 8 dead at the old stop, crouched arrived, 0 of 8 dead at the old stop),
unstick set-downs 0 (+ track-end walk-ins 0, rear-corner walk-ins 0, pillar/post walk-ins 1); 503 s
-> every riser/route gate passes; the FAIL is the one POSTS set-down ("ELEDGE68 POSTS set-downs 1 (all set-downs so far: ["NUDGE -7.20,+0.00,-13.15 x1"])"), NOTES_RISER b.
RISER lines: "ELEDGE68 RISER h 1.90: route 14 arrived, a body at its old stop (0, 1.48, -2.02): 0 of 8 directions dead -> ok" (h 1.15 the same).

## 37j RED (switch off)
ELEDGE68: FAIL (edgecaps_v68 off ...) CAPS 0/56 + swapped 0/2, JAMB 1.660 / 1.668, POSTS FAIL, WALKIN LOCKED 77 / 95 / 85, ENDS LOCKED 12 / 1 / 14,
ROUTES standing 11 of 14, crouched 12 of 14 (LOCKED 1, STOPPED 4), RISER FAIL (standing STOPPED, crouched STOPPED),
unstick set-downs 0 (+ track-end walk-ins 4, rear-corner walk-ins 12, pillar/post walk-ins 0); 873 s (measured, cloud)
-> fails as it should; route 14 stops at (0.0, 1.48, -2.02), 1 of 8 dead, both heights. The other missed routes are the switch-off sites (sand graze LOCKED, track ends), as in 37i.

## 38j RED (switch on, wedge taken off after the build: redwedge=1)
"ELEDGE68 REDWEDGE: the riser wedge taken off the walk body after the build: 1 shape(s)"
ELEDGE68 ROUTE h 1.90 platform: bay -> onto the platform (0.11 m riser): stopped after 0 of 2 legs at (0.0, 1.48, -2.02), 1 of 8 dead -> STOPPED (fails ROUTES: every route must arrive)
ELEDGE68: FAIL (edgecaps_v68 on, mode bare, RISER ADDENDUM) ... CAPS 56/56 + swapped 2/2 ... all LOCKED 0 ..., ROUTES standing 13 of 14, crouched 13 of 14 (LOCKED 0, STOPPED 2),
RISER FAIL (standing STOPPED, crouched STOPPED), unstick set-downs 0 (+ 0, 0, pillar/post walk-ins 0); 500 s
-> fails on exactly route 14, both heights, nothing else.
