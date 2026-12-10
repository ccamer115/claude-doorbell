# VEHSMOKE_V68 (vehsmoke_v68) — drawn vehicle damage smoke

Fiction: a video game. Costa, 10 Dec 2026, playing V68_2: the Bull's damage smoke has a visible repeating pattern and is far too thick, it blocks the view.

## Cause (V68 tree)
- Ground vehicle damage smoke was never redone. `fps/v58/vehdmg_v58.gd _fx_tick` stamps the one picture `fps/assets/fx/rts/smoke.png` every 0.14 s from one fixed point in the FRONT third of the hull, same size, speed and brightness each time, 0.5 opaque, about 18 live. On the Bull (half size 6.13 m) each stamp grows to about 10.9 m wide.
- `fps/v66/crash/mgr.gd` uses the same stamp on disabled craft and craft wrecks ("a stand-in until DFX-01 vehicles (Phase 2)"). DFX-01 is wired to capital ships only; FFX-02 is engine plumes and hull crumple; WFX is muzzle and impact.

## What the switch does
`vehsmoke_v68` (data/v68/vehsmoke.json, env `REACH_VEHSMOKE_V68=on|off`), **OFF in the package = V68 exactly**.
- One MultiMesh of camera-facing cards, shape drawn by the shader from a noise texture with each puff's own seed: no picture, no two puffs alike, each erodes into wisps as it ages.
- Per puff: own size, life, rise, drift, turn direction, mirror, brightness. Gusty rate instead of a metronome.
- Comes off the rear deck (per-vehicle `place` table), leans with the wind, trails behind a moving vehicle.
- Thin: the Bull's smoking puffs cap at 3.2 m (burning 4.8 m, wreck 5.6 m) against 10.9 m, and 0.26-0.44 opaque against 0.5.
- View rules: puffs fade out within 1-4.5 m of the camera; the smoke of the vehicle you sit in is drawn 25% thinner and opens around the aim point.
- Four states: smoking (under 50%), burning (under 25%), wreck burning, wreck smoulder. The fire stamps move to the same rear-deck spot (their look is unchanged); the explosion burst is untouched.
- Looks only: own RNG, no game state touched, nothing to sync. The batch, noise and shader are built at world start (effects.gd prewarm hook), not at the first damaged vehicle.

## Apply
```
python tools/patch_vehsmoke_v68.py <source_root> --check
python tools/patch_vehsmoke_v68.py <source_root>
```
5 hooks: vehdmg_v58.gd (2), v66/crash/mgr.gd (2), systems/effects.gd (1). Each falls through to the old stamp when the switch is off. Idempotent, keeps CRLF/LF, refuses on a missing anchor. New files: fps/v68/vehsmoke/vehsmoke.gd, data/v68/vehsmoke.json, tests/v68vehsmoke/. No new assets, no import pass.

## Tests
- `tests/v68vehsmoke/vehsmoke_gauge.gd` (headless, desert row, about 45 s, needs REACH_SURVIVAL_V67=off): VS_MODE on|off, reds VS_CONTROL=samey|thick|front|noview. Rows in tools/cloud_rows.json.
- Cloud 10 Dec (V68 fold2 tree): on PASS, off PASS, 4 reds FAIL as wanted. Logs in cloud_results/.
- `tests/v68vehsmoke/look.gd`: look sheet of the four states on plain boxes (needs a window), for tuning the json.

## PC rows owed (PC_ROWS.bat)
1. The six gauge rows on the PC.
2. Timing: des_skirmish/profrow with the switch off and on, with 6+ vehicles smoking (cap 512 puffs, one extra draw call). Watch for a first-smoke hitch (prewarm should cover it).
3. Costa's eyes in a play build: Bull at 40% and 20%, a Coyote, an Amalgam tank wreck, a shot-down Drawbridge.

## Tuning (data/v68/vehsmoke.json)
`states` (rate, size, alpha, colours, rise per state), `place` (where on each vehicle), `wind`, `near0/near1`, `own_alpha`, `own_centre_min`, cone. Thicker or thinner = `alpha`; bigger = `size0_m` and `size_max_m`.
