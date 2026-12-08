# APPLY EDGECAPS_V68 e2c: the Trebuchet E2 cockpit and console fixes (e2b's three findings)

Claude2, 8 Dec 2026. Fiction: a video game. Same switch as e2 and e2b: `edgecaps_v68` (env `REACH_EDGECAPS_V68`). Off = the E2's walk floor builds exactly as today.

## Files (this folder = PC_BATCH_2026-12-08\e2c\). Apply e2 and e2b first: e2c replaces 2 of e2b's files, nothing else.
| file | vs e2b | change |
|---|---|---|
| tree/data/v68/edgecaps/vulture_v68.json | **REPLACES** e2b's (sha256 4dce377d...) | e2b's entries unchanged, plus 2 walk_add entries (the +x console/wall pocket fill in 2 pieces, the 2 seat-recess fills) and 3 walk_caps entries (13 true cylinders: the slab corner r 0.02, 10 on the cockpit seats r 0.02, the 2 ramp-top corners r 0.04). Walk shapes 91 -> 108. Box-matched as before. |
| tree/tests/v68/edgecaps/probe_e2_68.gd | **REPLACES** e2b's | Three more verdict zones (gap, slab, cockpit), each with aimed walks; SWEEP 964 walks in bare mode; the SWEEP line counts locks per zone. CRLF. |

No loader change (edgecaps.gd as in e2), no hook change (aboard.gd as patched by e2), no model or collision file touched.

## Fold steps
1. e2 and e2b folded.
2. Copy the 2 tree files over e2b's.
3. `bat\00d_preflight_e2c.bat`: expect `PREFLIGHT: 2 SAME, 0 DIFF, 0 MISSING`.
4. Rows 31c-35c (ROWS_E2c.md). Rows 34c/35c need the E2 binding switch; the bats set `E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on` unless you set E2BIND first.
5. The switch goes ON as before, when 31c, 33c and 34c PASS and 32c and 35c FAIL.

FOLD_LOG line (suggested): `edgecaps_v68 E2 e2c (EDGECAPS_V68): e2b's three findings fixed before the demo: the 0.65-0.70 m pocket between the +x console and the wall filled (2 pieces, each flush with its console face); a true cylinder r 0.02 on the cockpit floor slab's -x corner (chest height); true cylinders r 0.02 on the cockpit seats' inner corners and the pilot seat back, with fills in the 7-13 cm recesses beside the side seats' cushions; the ramp top's 2 upright corners capped (r 0.04). Probe: gap / slab / cockpit verdict zones with aimed walks (964 sweep walks). Cloud: 48 of 48 craft headings PASS; red FAIL 12 of 12; each fix fails without it. 91 -> 108 walk shapes, walk-only, all cylinders within 4 cm.`
