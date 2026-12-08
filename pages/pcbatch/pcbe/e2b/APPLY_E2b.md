# APPLY EDGECAPS_V68 e2b: the Trebuchet E2 interior after the PC's row 34 lock

Claude2, 8 Dec 2026. Fiction: a video game. Same switch as e2: `edgecaps_v68` (env `REACH_EDGECAPS_V68`). Off = the E2's walk floor builds exactly as today.

## Files (this folder = PC_BATCH_2026-12-08\e2b\). Apply e2 first: e2b replaces 2 of its files, nothing else.
| file | vs e2 | change |
|---|---|---|
| tree/data/v68/edgecaps/vulture_v68.json | **REPLACES** e2's (sha256 a402e79a...) | The slot fill's mouth moves 7 cm back, under the upper console's front. The 2 long seat blocks get fills under them. Every cylinder sits on its drawn edge, and 6 are new: the seat corners, the upper console's leaning edge and the ceiling notch edges. 2 walk_replace, 3 walk_add, 6 walk_caps entries with 15 true cylinders (e2 had 9). Walk shapes 71 -> 91 (e2: 83). Box-matched as before. |
| tree/tests/v68/edgecaps/probe_e2_68.gd | **REPLACES** e2's | It adds the SWEEP (7.5 deg steps round the wedge, the PC's 292.5 deg start included). The verdict counts locks in the wedge zone; locks outside it print as findings. It also prints a CRAFT line (the craft's position and heading, so a desert lock can be replayed in bare mode). CRLF. |

No loader change (edgecaps.gd as in e2), no hook change (aboard.gd as patched by e2), no model or collision file touched.

## Fold steps
1. e2 folded (edgecaps.gd e2 version + the 2 aboard.gd hook lines + e2's files).
2. Copy the 2 tree files over e2's.
3. `bat\00c_preflight_e2b.bat`: expect `PREFLIGHT: 2 SAME, 0 DIFF, 0 MISSING`.
4. Rows 31b-35b (ROWS_E2b.md). Rows 34b/35b need the E2 binding switch; the bats set `E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on` unless you set E2BIND first.
5. The switch goes ON as before, when 31b, 33b and 34b PASS and 32b and 35b FAIL.

FOLD_LOG line (suggested): `edgecaps_v68 E2 e2b (EDGECAPS_V68): the PC's desert lock at the slot fill's open corner (1.25, 4.0, -10.5; row 34, 292.5 deg) cured: fill mouth under the upper console's front + a true cylinder on its corner; fills under the 2 long seat blocks (0.41 m slots); a thin cylinder on the upper console's leaning edge; the ceiling notch's lower edges capped; e2's 4 cylinders that stood 6-22 cm proud of drawn surfaces pulled onto their edges (all within 4 cm). Probe: 7.5 deg wedge sweep (780 walks bare, 156 desert), wedge-zone verdict. Cloud: 48 of 48 craft headings PASS (sweep 0 locked), red FAIL 12 of 12 (23-38 wedge-zone sweep locks each). 71 -> 91 walk shapes, walk-only.`
