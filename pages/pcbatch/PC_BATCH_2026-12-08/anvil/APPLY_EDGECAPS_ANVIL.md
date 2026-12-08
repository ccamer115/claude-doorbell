# APPLY EDGECAPS_V68 Anvil: walkable stairs + rounded edges on the Firebase Anvil (loader caps; models untouched)

Claude1 review 6232998546 (EDGECAPS_V68 order: #95, then Anvil stairs and walkways). Fiction: a video game. One switch: `edgecaps_v68` (the same switch as #95; env `REACH_EDGECAPS_V68`). Off = the loader adds nothing and the Anvil builds exactly as V67.
Apply 95d before this (or with it): the Anvil rows set `REACH_UNSTICKDEPTH_V68=on`.

## Files (this folder = PC_BATCH_2026-12-08\anvil\)
| file | change |
|---|---|
| tree/fps/v68/edgecaps/edgecaps.gd | CHANGED vs the #95 package (sha of LF text 01e6a431d331db5b -> 754f7e77f9811e74; CRLF here). `apply(root, key, places = {})`: a cap with `"piece": <glb>` (in that piece's frame) goes on at every place of that piece: a Node3D place (a building's B_ node) gets a holder body under it; a Transform3D place (a kit piece) gets the cap at place * cap under one body on root. A cap with `"layer"` goes on its own StaticBody3D `EdgeCapV68_L<layer>` (the ramps: layer 512, walk-only, shots pass). Caps without "piece" work exactly as before (#95 regression: probe_loader95 lines identical). Diff: patches/edgecaps_gd_95d_to_anvil.diff (63 lines added, 2 replaced). |
| tree/data/v68/edgecaps/anvil_v68.json | NEW. 64 caps, stamp = sha256 of res://data/v66/desert/anvil_collision_art.json (56fbc73d...). A changed art json is refused (no caps; the loader warns which file changed). |
| fps/v66/desert/anvil_layout.gd | 5 lines, by tools/patch_anvil_edgecaps68.py (`--check` / `--apply` / `--remove`; keeps CRLF; backup `.pre_edgecaps68`). Diff: patches/anvil_layout_edgecaps68.diff, made against the laptop master copy of 8 Dec ~02:15Z (sha of LF text 2e5e2458415603e1). The lines record each piece's places and call the loader once after the collision is built, only when anvilcoll_v66 builds collision. |
| tree/tests/v68/edgecaps/probe_anvil68.gd | NEW, test only (rows 22-24) |
| tree/tools/patch_anvil_edgecaps68.py | NEW, the hook patcher |

## The 64 caps (anvil_v68.json)
- **7 ramps** (convex, layer 512): Command `COL_LINK_1`, `COL_LINK_-1`, `COL_STAIR_0`, `_4`, `_8`, `_12`; reactor `WALK_STEP`. Each lies on the stair's nosing line + 5 mm, 0.12 m thick, starts on the floor in front of the first tread, and is no wider than the narrowest tread. Highest point above a tread: 0.205 m (the bodies walk on it; the treads still draw and still stop shots).
- **21 rounded corners**: upright cylinders r 0.03 m on box corners that lock a body (the full height of the box).
- **36 end posts**: upright cylinders on both ends of every walkway and firing-step rail and every titanium gate guide, r = t/2 * sqrt2 + 1 mm (the GB3c rule).
- 1,618 shapes in the game: each cap on every copy of its piece.

## Fold steps
1. Copy `tree/fps/v68/edgecaps/edgecaps.gd`, `tree/data/v68/edgecaps/anvil_v68.json`, `tree/tests/v68/edgecaps/probe_anvil68.gd` and `tree/tools/patch_anvil_edgecaps68.py` into the tree.
2. `python tools/patch_anvil_edgecaps68.py <tree> --check`, then `--apply`.
3. Run rows 22, 23 and 24 (ROWS_ANVIL.md).
4. When 22 and 24 PASS and 23 FAILs, the switch can go ON: set `"edgecaps_v68": true` in data/v68/edgecaps/edgecaps.json, the one key the #95 package added. It turns on the #95 caps and the Anvil caps together.

FOLD_LOG line (suggested): `edgecaps_v68 Anvil (EDGECAPS_V68): 7 walk-only stair ramps (layer 512) + 57 rounded edges on the Anvil, 1,618 shapes; anvil_layout.gd +5 lines (patch_anvil_edgecaps68.py); red REACH_EDGECAPS_V68=off; rows 22-24.`

## Nothing else changes
- No .glb is touched or stamped. The art json is unchanged; the caps file is stamped with its sha.
- With the switch off, the 5 hook lines only fill a dictionary of places and the loader returns 0.
- The merged wall chunks (anvilcollmerge_v67) are untouched. Caps go on their own bodies, so both arms get the same caps.
