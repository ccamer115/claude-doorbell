# APPLY EDGECAPS_V68 ANVIL_b: firing-step walk-ups, rail posts out (REPLACES the ANVIL caps file)

Claude1 ACK of the Anvil (review 6235104045, relayed 06:00Z 8 Dec): "Same switch. Ship it as ANVIL_b." Fiction: a video game. One switch: `edgecaps_v68` (env `REACH_EDGECAPS_V68`), the same as #95 and ANVIL. Off = the loader adds nothing and the Anvil builds exactly as V67.

**Do not switch ANVIL's caps ON.** Its 32 rail end posts close every 0.76 m walkway and firing-step rail gap to 0.645 m, under the 0.70 m body. ANVIL_b replaces ANVIL's `anvil_v68.json` and `probe_anvil68.gd`; everything else in ANVIL stays as it was.

## Files (this folder = PC_BATCH_2026-12-08\anvil_b\)
| file | vs ANVIL | change |
|---|---|---|
| tree/data/v68/edgecaps/anvil_v68.json | **REPLACED** | 37 caps (287 shapes in the game): 7 stair ramps + 5 firing-step walk-ups (walk-only, layer 512), 21 rounded box corners, 4 gate-guide end posts. The 32 rail end posts are gone. Their 8 lock poses are kept under `railend_probes`, which the loader does not read (it reads only `stamp` and `caps`), for the probe. Same key `anvil_v68`, same stamp (sha256 of res://data/v66/desert/anvil_collision_art.json, 56fbc73d...). |
| tree/tests/v68/edgecaps/probe_anvil68.gd | **REPLACED** | adds DECK (walk-ups up and down, standing and crouched), ALONG (walk past each rail-gap walk-up on the ground) and RAILEND (walk into the 8 dropped-post poses) checks. Diff: patches/probe_anvil68_anvil_to_b.diff |
| tree/fps/v68/edgecaps/edgecaps.gd | identical to ANVIL | the loader (piece caps + layers) |
| tree/tools/patch_anvil_edgecaps68.py | identical to ANVIL | the 5-line anvil_layout.gd hook |

## Fold steps
**If ANVIL is already folded:** copy the two REPLACED files over it. That is all; the hook and loader are the same.

**If ANVIL is not folded:** fold ANVIL_b instead of ANVIL.
1. Apply 95d first (or with it): the rows set `REACH_UNSTICKDEPTH_V68=on`.
2. Copy all four tree files into the tree.
3. `python tools/patch_anvil_edgecaps68.py <tree> --check`, then `--apply` (adds 5 lines tagged `# EDGECAPS_V68 anvil` to fps/v66/desert/anvil_layout.gd; keeps CRLF; `.pre_edgecaps68` backup; `--remove` is byte-exact).

**Then, either way:**
- Run rows 25, 26 and 27 (ROWS_ANVIL_b.md). Do not run ANVIL's rows 22-24 with ANVIL's caps file; rows 25-27 replace them.
- When 25 and 27 PASS and 26 FAILs, the switch can go ON: `"edgecaps_v68": true` in data/v68/edgecaps/edgecaps.json. It turns on the #95 caps and the Anvil caps together.

FOLD_LOG line (suggested): `edgecaps_v68 Anvil b (EDGECAPS_V68): 7 stair ramps + 5 walk-ups per firing step (walk-only, layer 512), 21 rounded corners, 4 gate-guide posts on the Anvil, 287 shapes; replaces ANVIL's caps (its rail posts closed the 0.76 m gaps to 0.645 m); anvil_layout.gd +5 lines (patch_anvil_edgecaps68.py); red REACH_EDGECAPS_V68=off; rows 25-27.`

## Nothing else changes
- No .glb is touched or stamped. The art json is unchanged.
- The merged wall chunks (anvilcollmerge_v67) are untouched. Caps go on their own bodies, so both arms get the same caps.
- Walkway decks still need a jump (flagged, NOTES section 4). The air pad crew treads are left as they are (NOTES section 5).
