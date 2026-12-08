# APPLY EDGECAPS_V68 ANVIL_c: corner walk-ups onto the walkways, outer rail end posts (REPLACES ANVIL_b's 3 tree files)

Claude1 ACK of ANVIL_b (review 6235924248, relayed 07:19Z 8 Dec): "build the walk-ups at the firing-step-to-walkway corners, under the same switch ... Ship the decks as ANVIL_c." Fiction: a video game. One switch: `edgecaps_v68` (env `REACH_EDGECAPS_V68`), the same as #95, ANVIL and ANVIL_b. Off = the loader adds nothing and the Anvil builds exactly as V67.

## Files (this folder = PC_BATCH_2026-12-08\anvil_c\)
| file | vs ANVIL_b | change |
|---|---|---|
| tree/data/v68/edgecaps/anvil_v68.json | **REPLACED** | 42 caps (532 shapes in the game): ANVIL_b's 37 unchanged + 2 corner walk-ups (walk-only, layer 512, with `"only"` place lists: 24 + 23 firing-step ends) + 3 walkway outer rail end posts. `railend_probes` now lists 7 (the 8th end has its post back). Same key `anvil_v68`. **Stamp: the art json (56fbc73d...) AND res://data/v66/desert/anvil_layout.json (a4dabf79...)**. |
| tree/fps/v68/edgecaps/edgecaps.gd | **REPLACED** | the loader reads `"only"` on a piece cap (11 code lines + 3 header lines; diff: patches/edgecaps_b_to_c.diff). Caps without `"only"` load exactly as before. |
| tree/tests/v68/edgecaps/probe_anvil68.gd | **REPLACED** | CAPS counts `"only"`; new CORNER check (landing, up, down, graze, standing and crouched, at 5 corners); watchdog 900 -> 1500 s (diff: patches/probe_anvil68_b_to_c.diff) |
| tree/tools/patch_anvil_edgecaps68.py | identical to ANVIL and ANVIL_b | the 5-line anvil_layout.gd hook |

## Fold steps
**If ANVIL or ANVIL_b is already folded:** copy the three REPLACED files over it. The hook is the same.

**If neither is folded:** fold ANVIL_c instead.
1. Apply 95d first (or with it): the rows set `REACH_UNSTICKDEPTH_V68=on`.
2. Copy all four tree files into the tree.
3. `python tools/patch_anvil_edgecaps68.py <tree> --check`, then `--apply` (adds 5 lines tagged `# EDGECAPS_V68 anvil` to fps/v66/desert/anvil_layout.gd; keeps CRLF; `.pre_edgecaps68` backup; `--remove` is byte-exact).

**Then, either way:**
- Check that the tree's `data/v66/desert/anvil_layout.json` has sha256 `a4dabf792e5ddb19c6d61024bb4c38baeb54a7ad9ccc467f96b051f43c7ffa9e` (the laptop master's, from EDGECAPS_IN_2_ANVIL.zip). If it differs, the loader adds no Anvil caps (CAPS 0/532 and a warning naming the file): send the file back for a rebuild.
- Run rows 28, 29 and 30 (ROWS_ANVIL_c.md). They replace ANVIL_b's rows 25-27 (and ANVIL's 22-24).
- When 28 and 30 PASS and 29 FAILs, the switch can go ON: `"edgecaps_v68": true` in data/v68/edgecaps/edgecaps.json. It turns on the #95 caps and the Anvil caps together.

FOLD_LOG line (suggested): `edgecaps_v68 Anvil c (EDGECAPS_V68): ANVIL_b's ramps, firing-step walk-ups, corners and gate posts + corner walk-ups from the firing steps onto the walkways at 47 corners (walk-only, layer 512, loader "only" lists) + posts on the walkways' outer rail ends; 532 shapes; 62 of 66 walkways walkable (4 Command walkways still jump-only); loader +only; stamp adds anvil_layout.json; red REACH_EDGECAPS_V68=off; rows 28-30.`

## Nothing else changes
- No .glb is touched or stamped. The art json and the layout json are unchanged (only hashed).
- The merged wall chunks (anvilcollmerge_v67) are untouched. Caps go on their own bodies, so both arms get the same caps.
- Walkways 1, 2, 7 and 8 (Command) still need a jump (NOTES section 4, options there). The air pad crew treads are logged for Astra/art (NOTES section 5).
