# APPLY EDGECAPS_V68 Elephant: walk-only caps at the Elephant's tracks, track ends and lowered ramp

Claude2, 8 Dec 2026. Fiction: a video game. Same switch as #95, Anvil and the E2: `edgecaps_v68` (env `REACH_EDGECAPS_V68`).
Off = the Elephant builds exactly as today (vehicle_caps returns at once, nothing added). No model or collision file is touched.

## Files (this folder = PC_BATCH_2026-12-08\eleph\ on the PC; the laptop master fold is the same files)
| file | vs the tree | change |
|---|---|---|
| tree/data/v68/edgecaps/vehicles_v68.json | NEW | the Elephant's 29 entries / 31 shapes (glTF frame), each with its "needs" boxes and a "why" |
| tree/fps/v68/edgecaps/edgecaps.gd | **REPLACES** the E2 package's (sha256 7382a40e...) | the E2 file + `vehicle_caps(v)` and its sensor; only lines added (84 code and comment lines, none changed or removed). CRLF |
| tree/tests/v68/edgecaps/probe_eleph_68.gd | NEW | the probe (rows 36h / 37h). CRLF |
| tree/tests/v68/edgecaps/eleph_standin.gd | NEW | the probe's stand-in: the tree's REAL collider glb built as _build_colliders builds it. CRLF |
| tree/tests/v68/edgecaps/eleph_lockposes.json | NEW | the cloud lab's lock poses (3 ride heights) + the 224 track-end spots per ride height |
| tree/tests/v68/edgecaps/ptick.gd, ptbody.gd | the E2 package's, unchanged | listed so the folder stands alone (preflight: SAME) |
| tools/hook_vehicle_v58.py | tool | adds / checks / removes the ONE hook line in fps/v58/vehicle_v58.gd |

The hook line (in `_build_colliders`, right after toewedge_v66's build line, same indent):
`load("res://fps/v68/edgecaps/edgecaps.gd").vehicle_caps(self)   # EDGECAPS_V68 (edgecaps_v68): walk-only caps at the Elephant's tracks and ramp (data/v68/edgecaps/vehicles_v68.json)`

## Fold steps
1. #95 (95d/95e) and E2 (e2, e2b, e2c) folded: this package needs the E2 package's ptick.gd / ptbody.gd and replaces its edgecaps.gd.
2. Copy the 7 tree files into the tree.
3. `python -I tools\hook_vehicle_v58.py "<tree>\fps\v58\vehicle_v58.gd" --apply` (keeps CRLF; prints `HOOK added`, or `HOOK present already`).
   `--check` prints `HOOK present`; `--remove` takes it out again. It refuses (`HOOK BAD`) if toewedge_v66's line is not found exactly once.
4. `bat\00h_preflight_eleph.bat`: expect `PREFLIGHT: 7 SAME, 0 DIFF, 0 MISSING` and `HOOK present`.
5. Rows 36h and 37h (ROWS_ELEPH.md). The switch goes ON when 36h PASSES and 37h FAILS.
6. Optional regression (cloud: done): the E2 row 31c with the new edgecaps.gd still PASSES.

FOLD_LOG line (suggested): `edgecaps_v68 Elephant (EDGECAPS_V68): walk-only caps (layer 512) beside the Elephant's tracks, at its 8 open track ends, in the middle recess and on the lowered ramp's sides, from data/v68/edgecaps/vehicles_v68.json via edgecaps.gd vehicle_caps (one hook line in vehicle_v58.gd after toewedge_v66's). 31 shapes, box-matched to the collision model (a rebuilt model refuses stale caps). Cloud probe: 0 locks at 3 ride heights (lab poses + 224 track-end spots each) and on 14 routes; red off: 77 / 95 / 85 + 12 / 1 / 10 locks and a route locked.`
