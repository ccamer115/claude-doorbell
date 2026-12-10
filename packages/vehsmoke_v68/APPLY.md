# VEHSMOKE_V68 (vehsmoke_v68) — drawn vehicle damage smoke

Fiction: a video game. Costa, 10 Dec 2026, playing V68_2: the Bull's damage smoke has a visible repeating pattern and is far too thick, it blocks the view.

## Cause (V68 tree)
- Ground vehicle damage smoke was never redone. `fps/v58/vehdmg_v58.gd _fx_tick` stamps the one picture `fps/assets/fx/rts/smoke.png` every 0.14 s from one fixed point in the FRONT third of the hull, same size, speed and brightness each time, 0.5 opaque, about 18 live. On the Bull (half size 6.13 m) each stamp grows to about 10.9 m wide.
- `fps/v66/crash/mgr.gd` uses the same stamp on disabled craft and craft wrecks ("a stand-in until DFX-01 vehicles (Phase 2)"). DFX-01 is wired to capital ships only; FFX-02 is engine plumes and hull crumple; WFX is muzzle and impact.

## What the switch does
`vehsmoke_v68` (data/v68/vehsmoke.json, env `REACH_VEHSMOKE_V68=on|off`), **ON in the package since Costa approved the look (10 Dec 15:36Z); off = V68 exactly**.
- One MultiMesh of camera-facing cards, shape drawn by the shader from a noise texture with each puff's own seed: no picture, no two puffs alike, each erodes into wisps as it ages.
- Per puff: own size, life, rise, drift, turn direction, mirror, brightness. Gusty rate instead of a metronome.
- Places (v3, Costa 10 Dec 14:11Z; per-vehicle `place` table): smoke comes from several vents near the middle where the engine would be (Bull: four, on the deck either side of the turret); the fire sits at the back middle under the turret's rear overhang. Smoke leans with the wind and trails behind a moving vehicle.
- Thinner than V58 but with body (v2, Costa: "a little more heavier"): the Bull's smoking puffs cap at 3.8 m (burning 5.4 m, wreck 6.2 m) against 10.9 m.
- View rules: puffs fade out within 1-4.5 m of the camera; the smoke of the vehicle you sit in is drawn 25% thinner and opens around the aim point.
- Four states: smoking (under 50%), burning (under 25%), wreck burning, wreck smoulder. Fire (Costa 10 Dec 13:33Z): a small drawn fire (flame licks, additive, same spot as the smoke) starts under 20% (`fire_below`, was 0.25) in place of the pd_muzzle stamps; bigger on burning wrecks and craft. The explosion burst is untouched.
- Looks only: own RNG, no game state touched, nothing to sync. The batch, noise and shader are built at world start (effects.gd prewarm hook), not at the first damaged vehicle.

## Other vehicles (v4, Costa 10 Dec 15:36Z: approved; "a lightweight way of bringing it to the other MAD vehicles")
- `tests/v68vehsmoke/place_bake.gd` measures each vehicle's model (top surface from its mesh triangles, turret from nodes named TURRET) and prints its fire point and vents; `tools/bake_places.py` merges them into the `place` table. Rules: vents on the top surface around the engine (front on the Coyote family, rear on the Tortoise, else middle), pushed out beside a turret; fire under the turret's rear overhang, else behind the turret, else at the engine.
- Baked 10 Dec for the 13 other MAD ground rows (Coyote x4, Jackrabbit x2, Antelope, Bison, Bighorn, Badger, Porcupine, Tortoise, Beaver). The Bull's hand-placed, approved row is kept (the bake agrees with it to within 0.1 m).
- v5 (Costa 10 Dec 16:41Z: Jackrabbit, Tortoise, Beaver fire "in more logical locations where the engine would be"): Jackrabbit engine = front cowl (ENGINE table). Beaver and Tortoise use hand hints in place_bake.gd `SPOTS` (metres, snapped onto the model: top / side wall / front face): Beaver fire at the front grille, smoke off the hood and behind the cab; Tortoise fire out of both side louvres of the rear power module, smoke from those and the three roof housings. A row may now carry `fires` (several flame points) in place of `fire`.
- A new or changed model: `VS_BAKE_ROWS=<row,row>` + the two commands in tools/bake_places.py (about a minute, headless). Nothing is measured at run time.
- Sizes scale with the vehicle (`scale_ref_half`): Bull = 1 (the approved look), jeeps about 0.5, quads 0.35, Tortoise 2.2.
- Review pictures: `tests/v68vehsmoke/mad_sheet.gd` (window) + `tools/make_sheet.py` = one contact sheet of every listed vehicle burning. stills/MAD_SHEET_v4.png.
- Amalgam vehicles and aircraft stay on the `_default` row / the craft centre until someone bakes them the same way.

- v6 (Costa 10 Dec 18:18Z: "make sure they aren't point fires, meaning they move and seem dynamic"): every fire is a patch, not a point. Three tongues wander over the patch (10% of half size, 0.3 to 1.5 m; bigger on wrecks), each flaring and dying back on its own beat; flames lean and stretch downwind and trail a moving vehicle; sparks fly off and fall; a soft glow flickers at the hottest tongue; the flame picture itself boils (time-animated noise). Shared code (`_feed_fire`, fire shader, flame draw loop), so every vehicle and every later row (Amalgam, aircraft) gets it. Knobs: `fire.tongues, patch_share, patch_m, wander_mps, wind_lean, sway, sparks_per_s, glow_alpha`. Gate VS-DYNAMIC, red `pointfire`. Game files changed vs v5: vehsmoke.gd, vehsmoke.json only (no new hooks). Clip: stills/v6_bull_fire.mp4.

## Apply
```
python tools/patch_vehsmoke_v68.py <source_root> --check
python tools/patch_vehsmoke_v68.py <source_root>
```
9 hooks: vehdmg_v58.gd (4), v66/crash/mgr.gd (4), systems/effects.gd (1). Each falls through to the old stamp when the switch is off. Idempotent, keeps CRLF/LF, refuses on a missing anchor. New files: fps/v68/vehsmoke/vehsmoke.gd, data/v68/vehsmoke.json, tests/v68vehsmoke/. No new assets, no import pass.

## Tests
- `tests/v68vehsmoke/vehsmoke_gauge.gd` (headless, desert row, about 45 s, needs REACH_SURVIVAL_V67=off): VS_MODE on|off, reds VS_CONTROL=samey|thick|front|noview|fire25|pointfire. Rows in tools/cloud_rows.json.
- Cloud 10 Dec (V68 fold2 tree): on PASS, off PASS, 5 reds FAIL as wanted (v2). Logs in cloud_results/.
- `tests/v68vehsmoke/look.gd`: look sheet of the four states on plain boxes (needs a window), for tuning the json.

## PC rows owed (PC_ROWS.bat)
1. The seven gauge rows on the PC.
2. Timing: des_skirmish/profrow with the switch off and on, with 6+ vehicles smoking (cap 768 puffs, one extra draw call). Watch for a first-smoke hitch (prewarm should cover it).
3. Costa's eyes in a play build: Bull at 40% and 20%, a Coyote, an Amalgam tank wreck, a shot-down Drawbridge.

## Tuning (data/v68/vehsmoke.json)
`states` (rate, size, alpha, colours, rise per state), `place` (where on each vehicle), `wind`, `near0/near1`, `own_alpha`, `own_centre_min`, cone. Thicker or thinner = `alpha`; bigger = `size0_m` and `size_max_m`.
