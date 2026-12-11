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
- Amalgam vehicles and aircraft: see v7 below (sub-switch, OFF).

## v7: Amalgam vehicles and aircraft (sub-switch `vehsmoke_more_v68`, ON in data from v7.1)
Costa 10 Dec 19:04Z on stills/MORE_SHEET_v7.jpg: "I like the fire all on all, both sides! make sure there are no floating fires like maybe on the drawbridge and the bombard". So the flag is ON in data from v7.1. **v7.3:** Leech fire and vapour bigger (`craft:lich` scale 4.5: the PC look showed it as a glow on a 57 m hull); the hull snap waits until a new hull is 0.25 s old (a hull made this tick is not in the physics space yet; shows only with wreckrest_v68 on). Cloud VSM_off / VSM_on PASS, and VSM_on with wreckrest on PASS. See packages/wreckrest_v68 for the "floating Leech hull".

**v7.2:** Costa 10 Dec 20:44Z "Like the jackrabbit for antelope": the Antelope front-cowl option is the default (`more_options.gungoose_r5 = "front"`); gate VSM-OPTION-DEFAULT; VSM-MAD-KEPT allows that one row to move. Game change = data/v68/vehsmoke.json only. Cloud 11/11 (cloud_results/v7_2/).

**v7.1, no floating fires:** engine sockets sit at the open nozzle end, behind the hull. `_on_hull` now drops every aircraft point straight down onto the craft's own collision hull, stepping toward the nose (and 1 m sideways, and from a taller start for tall hulls like the Leech) until a ray lands on it; craft rows carry `patch_x` 0.35 so the tongues stay on the nacelle. Gate VSM-ONHULL-<craft> (every fire point has the craft's own hull directly under it). Cloud 11/11 as wanted with the flag on in data (cloud_results/v7_1/). Stills: stills/v7_1_no_floating_fires.jpg.

`vehsmoke_more_v68` (data/v68/vehsmoke.json flag, env `REACH_VEHSMOKE_MORE_V68=on|off`). **Off = the approved package (v6, moving fires) exactly**: nothing reads `place_more`, `looks`, `more_options` or a row's `look` / `scale`, and the crash manager's extra argument is ignored. It only works while `vehsmoke_v68` is on.
- `place_more`: a second place table, read only with the sub-switch on. The approved `place` table, the Bull's hand row, the state numbers and the shaders are untouched.
- Amalgam ground vehicles (10): Flea, Bombardier, Blister Beetle, Dung Beetle, Fire Ant, Silverfish, Millipede, Cockroach, Tarantula, Titan Beetle. Each placed by looking at gridded top and side pictures of its model (`tests/v68vehsmoke/model_views.gd` + `model_views_post.py`), spots in `SPOTS_MORE` in place_bake.gd (new kind `rear` = the rear face), baked with `VS_BAKE_ROWS=more` and merged with `tools/bake_places.py ... --table place_more`. Fire at the drive ports or core, vapour from louvres, intakes and leg roots. The Titan Beetle carries `scale` 6.0 (its half size is 33.7 m; the 2.2 clamp, then 3.4, read as a match on a ship).
- Amalgam look (`looks.amalgam`, picked by a row's `"look": "amalgam"`): a PLASMA LEAK, not diesel. Thin violet vapour that rises faster and goes sooner; under 20% the flames are white-violet jets, narrower and taller. Same two shaders, colours and multipliers from data, no new assets. Changed from the handoff numbers after the first desert stills: the pale 0.7-alpha vapour vanished against the sand, so it is darker and more saturated at 0.95 of the MAD alpha.
- Aircraft (`craft:<actor id>` rows): the crash manager's four calls now pass the craft or its wreck entry. Smoke and fire sit at the craft's engine sockets (the model's `FX_THRUST*` nodes, at most 4); a crashed hull has no socket nodes of its own, so the points are taken once from its craft in the craft's own frame and ride the hull (it slides). MAD craft keep the approved grey smoke and orange fire; Amalgam craft (Dragonfly, Moth, Hawkmoth, Leech, the survival dropships) get the violet look. A craft with no row stays on its centre as in v5.1.
- Antelope option: `place_more` row `gungoose_r5:front` (fire on the front cowl like the Jackrabbit). Used only when `more_options.gungoose_r5` is `"front"` (env `REACH_VEHSMOKE_OPT=gungoose_r5=front` for pictures). The approved Antelope row stays the default.
- Patcher: 4 extra edits on fps/v66/crash/mgr.gd (tag `VEHSMOKE MORE`), applied on top of v5.1 hooks; a tree already carrying v5.1 gets only these. Still idempotent.
- Tests: `tests/v68vehsmoke/vehsmoke_more_gauge.gd` (headless, desert, about 80 s): `VSM_MODE=off` (every row still its v5.1 row, no look, crashed hulls burn at the centre), `VSM_MODE=on` (10 Amalgam rows inside their boxes, the other 14 unchanged, a Bombardier burns violet and the Bull beside it does not, a downed Drawbridge and Dragonfly burn at their engine sockets, the Antelope option moves the fire only when picked), red `VS_CONTROL=nomore`. Rows VSM_* in tools/cloud_rows.json. The seven v5.1 rows must still read as before.
- Review sheet: mad_sheet.gd with `VS_SHEET_MORE=1 VS_SHEET_FRONT=1 VS_SHEET_SETTLE=120 VS_BAKE_ROWS=<rows> VS_SHEET_OPT=gungoose_r5=front VS_SHEET_CRAFT=<actor ids>`, then `tools/make_sheet.py <folder> <out> --front --low`.
- Known limits: the sheet pictures were taken just before the merge with v6, so they show the placement and colours, not the moving fire; the Leech (57 m) showed no visible fire in its picture and needs a look on the PC; survival dropships were not pictured (parked invisible with survival off); a craft still in the air only smokes once it is disabled, and a parked one drops to a crashed hull at once, so the pictures are of hulls. Timing with many craft burning is not measured (PC row).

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
