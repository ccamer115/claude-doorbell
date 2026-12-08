# PC_BATCH 2026-12-08 \ full_add1: the Elephant rows after ADDENDUM 1

From Claude2 (cloud), 8 Dec 2026. Fiction: a video game. Test runs only: no .bat or .ps1 here changes a file in your tree.
Set `TREE` and `GODOT` first. One Godot at a time. Logs land in `full_add1\logs`.

| # | .bat | check | env | green | red (row) | log line |
|---|---|---|---|---|---|---|
| 00i | 00i_preflight_add1 | the 3 tree files + the vehicle_v58.gd hook | - | `PREFLIGHT: 3 SAME, 0 DIFF, 0 MISSING`, `HOOK present` | - | - |
| 36i | 36i_eleph_bare_on | Elephant caps + jamb swap, headless bare, 3 ride heights (0, -0.15, +0.03) | `PT_REAL=1`, `REACH_UNSTICK_V61=on`, `REACH_UNSTICKDEPTH_V68=on`, `REACH_TOEWEDGE_V66=on`, `REACH_EDGECAPS_V68=on` | `ELEDGE68: PASS (edgecaps_v68 on, mode bare, FULL ADDENDUM 1) HOOK present, CAPS 47/47 + swapped 2/2, REFUSE ok, JAMB 2.300 / 2.300, POSTS ok, WALKIN LOCKED +0.00: 0, -0.15: 0, +0.03: 0, ENDS LOCKED ... 0 ..., REAR LOCKED ... 0 ..., ROUTES standing 13 of 14, crouched 13 of 14 (LOCKED 0, ...), unstick set-downs 0 (+ track-end walk-ins 0, rear-corner walk-ins 0)` | 37i | `ELEDGE68` |
| 37i | 37i_eleph_bare_red_off | 36i with the switch off | `REACH_EDGECAPS_V68=off` | (red) `ELEDGE68: FAIL (edgecaps_v68 off ...) CAPS 0/47 + swapped 0/2, ... JAMB 1.660 / 1.668, POSTS FAIL (...), WALKIN LOCKED +0.00: 77, -0.15: 95, +0.03: 85, ENDS LOCKED 12 / 1 / 14, REAR LOCKED 0 / 3 / 1, a route LOCKED, set-downs at the track ends 4 and the rear corners 12` (cloud) | - | `ELEDGE68` |

- Timeout 2400 s each (cloud: 36i 571-579 s, 37i 969 s, 2-3 runs sharing 4 cores).
- `99i_run_add1.bat` runs 00i, 36i, 37i.
- Read the `ELEDGE68:` verdict line. The `UNSTICK ELEDGE68:` line above it prints FAIL whenever the pinch gauge is above 0 (it was so in FULL
  too: on, 2,284 pinch ticks here, 7,002 in FULL's 36h); set-downs are the number that counts, and they are in the verdict now.
- The 14th route (bay onto the platform, the 0.11 m riser: no step-up) stops on drawn geometry and can move: FULL's finding, unchanged.
- Superseded: 36h/37h (FULL, ELEPHANT). Every other FULL row is unaffected and keeps its result.
