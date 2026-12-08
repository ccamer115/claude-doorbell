# EDGECAPS_V68 FULL ADDENDUM 1, POST follow-up: the rear posts keep the drawn 1.49 m bottom, its edges rounded

From Claude2 (cloud), 8 Dec 2026. Fiction: a video game. Claude1 17:18Z: keep the drawn 1.49 m, add a walk-only rounded bottom edge
(inside the drawn post, at most 4 cm proud); gate 0 set-downs in the 2,285 walk-ins at ride -0.15. It passed, so the 1.30 m collider is NOT shipped.

**One data change, nothing else.** ADD1's zip and files are unchanged (pair rule); this replaces one ADD1 file:
- `data/v68/edgecaps/vehicles_v68.json`: ADD1 84dfc3ba -> POST c76a8078 (LF). Only PostRear-x / PostRear+x differ: the box on the drawn
  faces with its bottom at 1.49 (as drawn) + 4 true cylinders r 0.02 centred on its 4 bottom edges, each run 2 cm past the corners
  (2 cm proud at most, walk-only). 37 entries, 55 shapes + 2 swaps (ADD1: 47).

Apply: after ADD1, copy `tree\data\v68\edgecaps\vehicles_v68.json` over the tree's. ADD1's `00i_preflight_add1.bat` then prints
2 SAME + 1 DIFF (this file): expected. Rows: ADD1's 36i / 37i, unchanged .bats; expect `CAPS 55/55 + swapped 2/2` (green) and
`CAPS 0/55 + swapped 0/2` (red) where ROWS_ADD1.md says 47. Every other expected number stays.
Undo: ADD1's own vehicles_v68.json (84dfc3ba).
