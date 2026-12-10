# FFXGAPS_V68: FFX02 skinned-merge hull damage gaps (Claude1, 10 Dec 2026)

Fiction: a video game. Source: Claude 2's Cicada merge stills and `review/CICMERGE/FFX02_RUNTIME_GAPS.md`. Built on the V68 fold2 tree (linux-runner cache).
Everything is behind three NEW switches, all OFF in `data/v66/ffx02/ffx02.json`. They only act on a skinned merge with hull parts on (`ffx02_hullparts_v66` or `pelmerge_v68`).

| switch | gap | fix |
|---|---|---|
| `ffx02_crumpledark_v68` | crumpled merged parts do not darken (no material of their own) | DESIGN CALL: stay merged. The craft's skinned drawing gets one overlay pass (`material_overlay`) that multiplies the picture by a per-bone factor read from a small per-craft table (1 texel per bone, by `BONE_INDICES`). Other parts' triangles are thrown away in the vertex stage. Cost: one more draw per material of the skinned mesh, only while something is crumpled (R4b skinned mesh: 2 surfaces, so +2). The wreck copy and reset carry / clear the table. |
| `ffx02_childfollow_v68` | a part under another part does not follow it | `dirty()` also marks every part under the part; a part is collapsed while any part above it is hidden. |
| `ffx02_shearpose_v68` | the squash shape is lost (a bone pose holds only position, rotation, scale) | The squashed basis M is split M = U S Vt. The bone takes U S, the part's bind pose takes Vt in this craft's OWN copy of the Skin (duplicated at the first squash; reset puts the built bind poses back). A rig bone whose node is itself a crumpled part (Crossbow rotors) keeps the rigid part and hands the stretch to its parts. `hull.gd` detach pieces read the built bind pose (`bind_rest`). |

Why not un-merge the crumpled part: a full crumple un-merges most of the craft (R4b: 371 parts, back to hundreds of draws per damaged craft and wreck, plus a GDScript triangle extraction hitch at the hit). The overlay keeps 14 draws + 2.
Why not a baked mask: needs every merge rebuilt and a custom base shader. The overlay needs neither.

## What was found
- Gap 3 of the note is real (not a guess any more): with the shear switch off the drawn parts are up to 0.41 m (Trebuchet T1) and 1.5 m (R4b test pair) from their nodes.
- A fourth case: a moving pivot that is itself a mesh part (Crossbow ROTOR_*): the squash went to the rig bone and was lost. Fixed under `ffx02_shearpose_v68`.
- The R4b has NO part under another part (0 pairs), so the child-follow gap cannot show on it. The Trebuchet T1 has 92 pairs, the Cicada has them. CHILD-FOLLOW on the R4b and Crossbow hangs one part under another for the test.
- Left over, not fixed: LOOK (info). Same hits on the full and the merged model: R4b mean 1.96/255 (6.8% of pixels off by > 8/255), T1 2.94/255 (13.3%); undamaged 0.01/255. Shapes match to under 0.1 mm (SQUASH-EXACT), so what is left is light on squashed faces: a skinned mesh turns normals with the bone matrix, the full model with the proper normal matrix. Pictures: `cloud_results/windowed/gaps_png/`.
- db31 (desert D77SHOT, R4b on) failing in PARKED/M25/M50: NOT these gaps. That row has no crumple and no part under a part, and it calls `follow(true)`. The new CLIP-POSE check shows the R4b's drawn triangles are on their nodes in all 6 clips at 0/25/50/100% without `follow(true)`. So the drawn hull is right in the moving poses; the shot body is what is off there (edges lane: check which nodes the R4b's MODE_TO_FLIGHT clip moves against the 44 group nodes). This package will not change db31.

## FIX1 (10 Dec 05:40Z, after the PC run of 6fdeef8: steps 1-2 green, two wreck fails)
Both fails were in the wreck PROBE, not the game. Reproduced in the cloud (desert scratch, headless, 60 s a run).
- WRECK-BIND R4b "no WreckV66_ node": the wreck was there. The R4b craft in that row has an engine-made name (`@CharacterBody3D@5067`) and the wreck's name has `_` for `@` (`WreckV66__CharacterBody3D_5067_0`); the probe looked for the raw name. Same fail with the three switches OFF, so it predates this package. Probe now matches the validated name. First real R4b wreck result: BIND, POSE, WHOLE PASS.
- WRECK-POSE T1 16.25 deg: the probe compared each rig bone's rotation with the rotation Godot reads out of the rig node's chain. Under a crumpled part that chain is squashed; with `ffx02_shearpose_v68` the bone holds the rigid part and its parts carry the stretch, so the rotations differ while the drawn shape is exact. Probe now compares as drawn (bone x stretch against the chain, axis by axis, 1 mm / 0.5 deg). With the switch OFF the new check FAILS on the T1 (29.67 deg): that is the real lost-squash gap, now a red (`wreck_RED_shearpose_off`).
- Cloud after FIX1: wreck PASS 9/9 (R4b, T1, Crossbow), tpose red FAIL, shearpose-off red FAIL. Game files unchanged from 6fdeef8 (skin_follow.gd, hull.gd, hulldmg hooks, flags): gaps/gapslook results stand.
- Cloud note: the wreck probe's ready-wait needs frames under 40 ms, so under Xvfb it never starts; run it `--headless` in the cloud. On the PC as before.
- PC rows owed now: patcher (replaces only the wreck probe: the rest says SAME), then `run_r4b_on_check.sh <tree> <out> "wreck"`. Want wreck PASS, both reds FAIL.

## Apply
`python tools/patch_ffxgaps_v68.py <tree> --check`, then without `--check`. Twice = SAME.
- `skin_follow.gd` and `hull.gd` are replaced whole only if the tree's files are the fold2 base (sha in the patcher, line ends ignored). Otherwise REFUSED: merge `tools/skin_follow.diff` / `hull.diff` by hand.
- `hulldmg.gd` gets 3 hook lines, `ffx02.json` the 3 flags (false).
- No new .gdextension, no assets, no import pass.

## Rows (`run_r4b_on_check.sh`, replaces the R4B_ON_CHECK one; same use)
`GODOT=<console exe> bash run_r4b_on_check.sh <tree> <outdir> "hull unit r4bon gaps gapslook"`, `GAPS_CRAFT=all` for all three merged craft. All rows now run with the three switches ON through the environment.

| row | checks | reds (each must FAIL) |
|---|---|---|
| gaps (headless) | BASE, CLIP-POSE, CHILD-FOLLOW, SQUASH-EXACT, CRUMPLE-DARKEN per craft | `--red=nocascade`, `--red=noshear`, `--red=nodark`, and each switch off through the environment |
| gapslook (windowed) | the same + DARK-PIXELS (darker pixels with the overlay, none brighter) + LOOK info | `--red=nodark` |

Checks measure the DRAWN triangles (sample vertices through bone pose and bind pose) against the part nodes and never call `follow(true)`.

## Cloud results 10 Dec (Godot 4.7.2 Linux, fold2 tree; `cloud_results/`)
- gaps, `GAPS_CRAFT=all`: PASS 15/15. All 6 reds FAIL as wanted. gapslook under Xvfb (llvmpipe, gl_compatibility): PASS 18/18, red FAIL.
- hull, unit, r4bon with the new switches ON: PASS, their reds FAIL. `unit_ffx02_hull` with the new switches OFF: PASS. `unit_pelmerge_hull`, `unit_ffx02_movers`: PASS.

## PC rows owed (INSTALLATION-00, real GPU)
1. `patch_ffxgaps_v68.py <V68 tree> --check`. If REFUSED on skin_follow.gd or hull.gd, the PC tree is ahead of fold2: tell Claude1.
2. `run_r4b_on_check.sh <tree> <out> "hull unit r4bon gaps gapslook"` with `GAPS_CRAFT=all`. Want: every PASS row PASS, every red FAIL. gapslook is the real-GPU proof that the overlay shader reads `BONE_INDICES` there (DARK-PIXELS).
3. `wreck` and `seated` rows (desert) with the switches on: wreck PASS; seated draws: 14, and 16 with a crumpled craft in view.
4. Claude 2: rerun the CICMERGE crumple stills (belly from below was 39% off) with the three switches on. Want the belly near the R4b LOOK numbers and the chin gun back.
5. Costa's eyes: `gaps_png/pelican_hero_merged.png` against `pelican_hero_full.png` from the PC run.
Then the fold: turn the three switches ON together with `ffx02_hullparts_v66` and the R4b flip. db31 is a separate edges item (above).
