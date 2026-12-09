# EDGECAPS_V68 ELEPHANT RISER addendum: a walk-only wedge up the bay -> platform riser; every route must arrive
Claude2, 9 Dec 2026 (Claude1 6252677284: "YES, build the walk-only wedge along the 0.11 m bay->platform riser ... Gate: route 14 arrives with 0/8 dead; red stops
there. Also make ROUTES fail on ANY route that doesn't arrive"; 6253188039: ROUTES a hard line, 14/14 with the wedge, the red fails on exactly this route).
Fiction: a video game. Data + probe only: no game code changes (the FULL_ADD1 loader f5b764df reads the new entry).

## Needs first
ELEPH_SYNC in the tree (the PC's 00e said 5 SAME + HOOK present at 02:34Z: done). This addendum replaces two of those five files.

## The files (copy tree\ over the tree; then bat\00r_preflight_riser.bat: expect 2 SAME)
| tree path | SHA-256 | replaces |
|---|---|---|
| data/v68/edgecaps/vehicles_v68.json | 8940447e0634a423d9aeb1c53d1272198eeaf5625f24527413858504d902c486 | c76a8078 (ADD1_POST): + 1 entry "PlatformRiserWedge" (1 convex piece, walk-only layer 512): 38 entries, 56 shapes + 2 swaps |
| tests/v68/edgecaps/probe_eleph_68.gd | 4b2a506ee88dab2fe7da2ded2535a1a7faaa5a48fc5f86eea0e5670ae9ff5146 | 77c4f462 (FULL_ADD1): ROUTES hard line, RISER line, red redwedge=1, POSTS set-downs counted on their own (CRLF) |

## Rows (bat\99r_run_riser.bat runs them in order; about 30 min; one Godot at a time)
- 36j (replaces 36i) GATE, switch on: ROUTES standing 14 of 14, crouched 14 of 14 (LOCKED 0, STOPPED 0), RISER ok, CAPS 56/56 + swapped 2/2, rest as 36i.
- 37j (replaces 37i) RED, switch off: FAIL (CAPS 0, locks as 37i, route 14 STOPPED, RISER FAIL).
- 38j RED, switch on with the wedge's shape taken off after the build (redwedge=1): FAIL on ROUTES 13/14 both heights (STOPPED 2, route 14 only) and RISER FAIL; every other gate as 36j.
Expected lines (cloud): ROWS_RISER.md. What to grep: CHECKS_RISER.txt.

## One cloud caveat on 36j (NOTES_RISER b)
In the cloud 36j printed FAIL for one reason only: "pillar/post walk-ins 1", an unstick set-down at the -x rear pillar's west face (-7.20, 0, -13.15)
during POSTS. ADD1's own file (no wedge) gives the same set-down when POSTS runs alone, so it is not the wedge; the PC's 36i at 02:34Z had 0.
If the PC's 36j shows it, the ROUTES/RISER result still stands; the set-down is a separate finding (NOTES_RISER b).

## Put back
Copy ELEPH_SYNC's vehicles_v68.json (c76a8078) and probe_eleph_68.gd (77c4f462) back, or run with REACH_EDGECAPS_V68=off (the switch takes every cap out).
