# W8 (refill 32, Costa n43): shadow / vibrancy A/B kit. PC row W8-1 owed; nothing applied to the game.
status: PARTIAL (kit DONE and tested; the stills themselves must come from the PC). 15 Dec, cloud.

## Why no cloud stills for the taste call
The cloud tree has no textures or real models (the sweep log shows 4,674 "Failed loading resource" lines; sand, rocks and buildings
render as flat untextured shapes). The cloud stills come out washed out with almost no visible shadow at all, so they cannot show
what Costa called "a little dark". One cloud sheet is kept in cloud_tool_check/ only to prove the tool runs. Same renderer as the game
(project = gl_compatibility, the sweep uses opengl3), so the PC run is the faithful one.

## The four options (only light values, applied at run time through deslight.gd apply(); desert.json unchanged)
| sheet place | name | change from today's data/v66/desert/desert.json |
|---|---|---|
| top-left | A_now | none (sun 0.7, ambient 0.18, sky share 0.6, shadow opacity 1.0, saturation 1.2, contrast 1.05) |
| top-right | B_lighter_shadows | shadow_opacity 0.85, ambient_energy 0.24, sky_contribution 0.7 (shadows lift, sunlit sand barely moves) |
| bottom-left | C_more_vivid | saturation 1.35, contrast 1.1 |
| bottom-right | D_both | B + C |

## PC row W8-1 (Git Bash, ~5 min, game window shows; any time, not a timed row)
1. `git apply w8look_kit_on_v7d.diff` (adds tests/v70w8look/: presets.json, sheet.gd, run.sh; tests only) or copy kit/ to tests/v70w8look/.
2. `GODOT=<Godot console exe> tests/v70w8look/run.sh` -> w8look_out/sheets/W8_<spot>.jpg, one 2x2 sheet per camera spot (10 spots:
   eye, motorpool, airpad, city road, mesa overlook, vehicle close, low dunes, Covenant close, soldiers 40 m, Pelican close).
3. Send the sheets to Costa. His pick becomes a data change in desert.json (deslight_* keys) with a PLAY_SAFE line, done by whoever picks it up.

## Checks
- sheet.gd made 10 sheets from the cloud sweep (tool works). No gauge/red: this is a look readout, nothing in the game changes.
- The camera spots and preset loop are the existing tests/v66deslight/sweep_stills.gd (unchanged).
