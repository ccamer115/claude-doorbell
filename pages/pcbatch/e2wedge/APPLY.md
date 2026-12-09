# E2WEDGE v2 (edges lane, 9 Dec 2026 ~22:45Z). Switch e2wedge_v68, OFF by default. Not for tonight's V68. Fiction: a video game.

## What the PC showed (v1 rows, EDGES_LOGS_1640\e2wedge\)
- w2 (switch off) WHO lines: the body was really at (0.9, 5.17, -11.25), popped +z 0.4 (craft frame). That's a crouched body on the slot fill top,
  wedged in the 90 deg corner between the +x door jamb wall (z -11.6) and the console screen's -x end (x 1.25). The cloud stand-in body comes to
  rest at exactly that spot when it's pushed into the corner (it doesn't pin there, but the PC's body does).
- v1's lip theory was wrong, because it read `moved` (world axes) at the wrong heading. v1's landing front face made 7 new hops at (0.84, 4.82, -10.57)
  on the wedge's +x edge. v2 drops the landing and the skirt.

## v2 fix (walk-only layer 512, shots pass, nothing drawn changes). data/v68/edgecaps/vulture_e2wedge_v68.json, add-on of vulture_v68.json
- e2wedge_jamb_chamfer: an upright diagonal face from the jamb's inner edge (0.70, -11.6) to the screen's front -x corner (1.25, -10.92), from the
  slot fill top to the ceiling plate (4.9-6.5). A body pushed into the corner now slides -x into the doorway. Cloud: bodies pushed from the
  slot fill end up through the door at (0.31, 5.2, -12.4); with the switch off they stop at (0.9, 5.17, -11.25).
- e2wedge_ledge_cover: the cockpit floor slab juts 0.2 m out of the -x bulkhead at 5.2 (flush with the stair top). A 63 deg cover over it
  (x -2.34 to -0.70, 5.2 at its front to 5.6 at the wall) is no floor, so nobody stands on it. This fixes walk 65 (a standing body perched on
  its front edge, head in the ceiling) and probably walks 243/255 (the -x stair-top edge beside it).
- edgecaps.gd and sdwatch_68.gd are the same as v1. probe_e2_68.gd now detects the v2 pieces. e2_fakecraft.gd = full_add2's copy (has
  `in_space`), which stops the ~223k "Nonexistent 'bool' constructor" errors at vulsettle.gd:14 in bare rows. Skip it if x_pcbatch already has ae435a79.

## Apply (on x_pcbatch; x_v68fold2 untouched)
1. Back up to a LOCAL folder outside OneDrive (e.g. Experiments\backup\E2WEDGE_pre\): fps\v68\edgecaps\edgecaps.gd, tests\v68\edgecaps\probe_e2_68.gd,
   tests\v68\edgecaps\sdwatch_68.gd, tests\v68\edgecaps\e2_fakecraft.gd.
2. Check the bases (same as v1): edgecaps.gd f5b764df888ec626, probe_e2_68.gd eea2cd664293df1d, sdwatch_68.gd d1ddad70240f8f1a, vulture_v68.json
   cb514fd8722ad766 (read only), trebuchet_e2-collision.json 69eb44ca7e246f99 (read only). e2_fakecraft.gd: any base (send its sha).
3. Copy tree\ over x_pcbatch. sha256 (first 16; full list in SHA256.txt):
   | file | sha256 |
   |---|---|
   | fps/v68/edgecaps/edgecaps.gd | 0fe2a63354309502 (as v1) |
   | data/v68/edgecaps/vulture_e2wedge_v68.json (new) | b7ffaf46e065382a |
   | tests/v68/edgecaps/probe_e2_68.gd | ee935722a61d2f9b |
   | tests/v68/edgecaps/sdwatch_68.gd | 57a6e3242ae0e9a6 (as v1) |
   | tests/v68/edgecaps/e2_fakecraft.gd | ae435a79e83c6b46 (full_add2) |
4. Put back: restore the 4 backed-up files and delete data\v68\edgecaps\vulture_e2wedge_v68.json.

## Rows (desert = the e2s1 command line, REACH_E2HOLD_LOG=1, REACH_PARKHOLD_V68=on, REACH_ABOARDCRUSH_V68=on; watchdog 30 min each)
| row | mode | REACH_E2WEDGE_V68 | expect |
|---|---|---|---|
| w0 | bare yaw=31 (1 min) | on | PASS, WALK 112/112, `E2WEDGE: ... 2 expected, 2 found (jamb chamfer + ledge cover)`, 0 bool-constructor errors |
| w1 | desert (e2s1) | on | PASS: SETDOWNS player in the verdict zones 0, ROUTES 23/23 both, LOCK 0, SWEEP 0, JAMB34C 0 |
| w2 | (not needed) | off | v1's w2 already ran this red: 26 set-downs. Same base, so no rerun |
| w3 (red) | bare yaw=31 (1 min) | on, add-on file moved aside | FAIL (exit 1), 0 found |
Send back: w1's SETDOWNS, E2WEDGE and verdict lines, plus every SETDOWN + WHO line if there are any; w0/w3 verdict lines.

## Cloud (Godot 4.7.2 stub, real aboard/edgecaps/unstick, stand-in controller)
bare yaw 0 and 31, on and off: all PASS (on WALK 112/112, off 110/110), ROUTES 23/23 both heights, LOCK 0/29, SWEEP 0/964, JAMB34C 0/81,
REFUSE ok, set-downs 0. Summaries in cloud\ (v2_*).
