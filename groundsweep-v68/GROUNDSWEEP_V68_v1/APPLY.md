# GROUNDSWEEP_V68 v1 (10 Dec 2026): invisible bumps and walls on the desert
Fiction: a video game. Costa (V68_2 play, 10 Dec): "climbing over an invisible rock", tank floating on open sand.
Two switches, both ON in data (env wins): `rockfit_v68`, `shipcoll_v68`. Off = V68_2 byte for byte (the hooks do nothing).

## What the sweep found (cloud, V68 fold2 tree + ridgefix v1.3, V68_PLAY.bat env, survival on)
- **Ground itself is fine.** 12 km map, ray every 2 m, 36M rays, collision tiles vs the drawn ground: **0 mismatches** (ridgefix on and off).
- **Cause 1, rocks (rockfit_v68).** Every desert rock (27,251 in props.json) collided as ONE box, 85 % of its footprint and its full height
  (desert_game_node._rock_bodies). The drawn rocks are round or wedge shaped, so the box stood where nothing is drawn: per rock 2.6 m2
  (cleat, up to 1.2 m tall), 6.6 m2 (sail, 2.6 m), 13 m2 (table, 2 m), 33-117 m2 (outcrops, 3-6 m), 240-350 m2 (cliffs, 10 m).
  About 0.27 km2 of invisible collision over 0.3 m tall across the map. A tank's climb springs ride up onto it = "floating on sand".
  ON: each rock kind collides as a HeightMapShape3D of its drawn top (0.25 m nodes under 6 m, 0.5 m above), one shape per kind shared by
  every rock. Built by files/tools/v68/rockfit/rockfit_hf.py from the GLBs (data/v68/rockfit/rockfit_hf.json, 66 KB).
- **Cause 2, ship doors (shipcoll_v68).** _hide_ship() lowers the hidden Spirit hangar 6,000 m, but 42 of its 169 bodies (r7 door leaves,
  kinematic AnimatableBody3D, layer 257) never moved on the physics side. 7 stand on the sand as thin invisible walls 4-8 m tall:
  x 461 z -8..8 (0.9 km E of Anvil), x 1114, 1189, 1219 z -49..49 (1.1-1.2 km E). 33 hang 5-135 m up over Anvil and east of it
  (flyers hit them), 2 are under the sand. Full list: cloud_results/SHIPLEFT_before_42_bodies.txt.
  ON: right after _hide_ship and every 2 s, each hangar body's physics transform is set to its node's (static for the write, mode back
  after); a body that still won't move is taken off its layers while the ship is hidden (none needed in the cloud).
- Nothing else undrawn stands on the map (Cities, crash site and Anvil bodies all have drawn meshes over them).

## Apply (PC, V68_2 source = Experiments\x_v68fold2_2026-12-07\source + overlays; anchors checked on that file, sha 7b598344...)
1. Copy `files\*` over the source root (new files only: fps/v68/rockfit, fps/v68/shipcoll, data/v68/rockfit, data/v68/shipcoll,
   tests/v68groundsweep, tests/v68rockfit, tools/v68/rockfit).
2. `python -I tools\patch_groundsweep_v68.py "<source>"` must print `GROUNDSWEEP-PATCH: PASS` (3 hooks in fps/v66/desert/desert_game_node.gd;
   `--check` first if you like). No import pass needed (json + gd only).
3. Bats: nothing needed (data flags ON). To turn off: `set "REACH_ROCKFIT_V68=off"` / `set "REACH_SHIPCOLL_V68=off"`.

## Rows (PC_ROWS.bat, headless, ~1 min each; sweep ~3 min per band)
| row | expect | cloud |
|---|---|---|
| SL_on (shipleft.gd) | SHIPLEFT PASS (0 of 169 left) | PASS |
| SL_red_off (REACH_SHIPCOLL_V68=off) | SHIPLEFT FAIL (42 left) | FAIL |
| RF_on (rockfit_gauge.gd) | ROCKFIT PASS | PASS: boulders+outcrops 0.01 m2/rock invisible, worst 0.36 m; cliffs 0.03 %; 1,729 shapes, 0 box fallbacks |
| RF_red_box (REACH_ROCKFIT_CONTROL=box) | ROCKFIT FAIL | FAIL (43 m2/rock, worst 6.4 m; cliffs 95 %) |
| RF_red_off (RF_MODE=off) | ROCKFIT FAIL | FAIL |
| GS 0/3,1/3,2/3 (gsweep.gd) | GSWEEP done ... undrawn 0 terr 0 | done, undrawn 0, terr 0 (with fixes); 14 undrawn door bodies without |
- RF-MISS (drawn rock over the collision by > 0.5 m) is 20 % of drawn rock area on: steep edges sit up to ~0.5 m inside the drawing
  (cliff walls pulled in, so no shelf sticks out). Old box: 14 %. That is the trade: you may nose 0.5 m into a rock face, never ride an
  invisible one.
- Owed on the PC: these rows on the V68_2 tree, plus a frame-time hold (MENU walk / perf_game vs V68_2): height-field rocks cost more than
  boxes per contact; ~200-1,700 rock bodies live round the player. If the hold shows > 2 % physics cost, drop cliffs to 1.0 m nodes first.
- Costa drive check: tank past boulders and along the ridge/cliffs; drive (or fly low) through x 461 and x 1100-1220 east of Anvil.

## Not in this package
- Paused tank treads still rolling (Costa's same message): separate item.
- The time-to-kill table: separate item.

## v1.1 probe update (10 Dec, after the PC run on x_j125)
PC: SHIPLEFT + ROCKFIT green, reds red; GSWEEP flagged 47 AnvilWallChunk_* bodies "undrawn". The v1 draw test only looked for meshes in the
collider's own branch of the scene, so walls drawn by merged meshes elsewhere read as undrawn. v1.1 `gsweep.gd` (files/tests/v68groundsweep/,
replace it; the game code is unchanged) measures against the DRAWN SURFACE itself: every visible mesh round a hit is copied as triangles on a
spare layer and a ray reads its top. A collider is UNDRAWN when >= 8 m2 of it (GS_AREA) stands > 0.5 m (GS_DY) above that surface.
Cloud v1.1 (fold2 tree, Anvil + east box): the door walls show as NOTHING_DRAWN without shipcoll and are gone with it. Anvil buildings show
real looseness: vehicle depot 288 m2 of collision 0.5-2.1 m above its drawn roof, air pad 12 m2 (1.6 m), command 36 m2. Wall chunks are
not in the fold2 tree, so the PC run decides whether they are a probe miss or a real wall-above-mesh gap.
PC rerun: just the 3 GS bands (or one row with GS_BOX=-300,-300,300,300 for Anvil only, ~1 min).

## v1.2 probe (10 Dec, after the PC v1.1 run on x_j125)
- The PC v1.1 run used x_j125 (6 Dec tree, before V67S4g): every Anvil building plus the wall kit. V68_2 survival builds no wall kit
  (S4g removes its meshes and collision together).
- The 40 wall chunk flags were a blind spot in the probe: headless Godot (dummy renderer) keeps no MultiMesh instance data, so the wall kit
  (MM_<piece>) read as drawn at the origin. v1.2 lays the wall pieces from anvil_layout's own placement list (_ec68_places). Cloud with
  REACH_S4G_CONTROL=allbuildings: 0 wall chunks flagged.
- v1.2 splits the flags. UNDRAWN (a fail) = most checked rays find nothing drawn at all, i.e. a real invisible wall. LOOSE (listed only) =
  collision stands > 0.5 m above its own drawn art over >= 8 m2.
- Cloud v1.2, whole map, fixes on, survival on: undrawn 0 in all 3 bands. Red (shipcoll off): the 14 door bodies in the box come back
  as UNDRAWN.
- LOOSE map-wide (60 colliders, ~4,000 m2): 55 damaged city buildings (Cities/CityCollision/B*_damaged). Their boxes stand up to 3.5 m above
  the drawn rubble, 80-150 m2 each (e.g. B195 at -1301,-3269; B121 at 1399,993). Also Anvil vehicle depot 288 m2 / 2.1 m, command, air pad,
  and the crash-site Drawbridge hull + wing. These are a second kind of "invisible bump" (in ruins, not open sand); next fix candidate.
- On x_j125 the sensor tower (12-21 m) and shield tower (19 m) LOOSE spots are thin masts (the drawn top a ray finds sits lower than the
  collision box). Worth a look when those buildings come back.

## v1.3: citycoll_v68 (damaged-ruin collision fitted to the art) + Anvil tower check (10 Dec)
**Cause.** fps/v66/desert/cities.gd `_shell`: a damaged, not-enterable city shell gets ONE solid box over its whole ground storey
(f0 .. f0+3.5 m). When only one storey survives, the slab drawn on top of that box is the broken one (a frame round a random hole), so
through the hole you see the ground-storey floor while the collision is a flat lid 3.5 m up: an invisible block inside the ruin
(55 buildings map-wide, 80-150 m2 each in the v1.2 LOOSE list).
**Fix (switch citycoll_v68, ON in data/v68/citycoll/citycoll.json, env REACH_CITYCOLL_V68=on|off wins).** That ground-storey solid
is built as the four boxes round the hole (the same rectangles as the drawn broken slab), so the hole is open down to the floor.
The hole is recorded, not re-rolled: cities.gd's random numbers (and so every building's look) are unchanged. Buildings with a
whole slab over the box and every other kind are untouched. Off = one box as before.
**Apply.** Copy files/ over the tree (adds fps/v68/citycoll/, data/v68/citycoll/, gsweep.gd v1.3), then re-run
`python tools/patch_groundsweep_v68.py <tree>`: desert_game_node.gd reports "already applied", cities.gd gets 2 hooks
(# V68 CITYCOLL). `--check` first if you like; it fails loudly if V68_2's cities.gd differs from fold2's.
**Gauge.** gsweep.gd v1.3 prints `GSWEEP city_loose N` (city collision > 0.5 m above its own drawn art over >= 8 m2).
Cloud (fold2 + ridgefix v1.3): ruin box A (-1600,-3500 .. -1000,-3000) off 13 / on 0; box B (1100,700 .. 1700,1300) on 0;
whole map on: see cloud_results/v13_city/. Red = REACH_CITYCOLL_V68=off (city_loose > 0).
**Gameplay note.** The hole is now a real 3.5 m pit into a shuttered room, as drawn. Someone who drops into it on foot may not
climb out. Rare (the ruin tops are 3.5 m up), but worth watching in Costa's drive check.
**Cost.** Static, built once at load: 4 boxes instead of 1 for the split buildings. Frame-time hold row in PC_ROWS.bat (rendered).

**Anvil sensor/shield tower gaps (PC: ~19-21 m): REAL, not the test gap.** Checked straight against the GLBs (trimesh rays on
assets/c2/anvil_v66/buildings/*.glb vs the art's own collision boxes in anvil_collision_art.json; cloud_results/v13_city/
anvil_tower_artgap.txt). Same numbers as the PC: sensor tower 14 m2 over 0.5 m, worst 21.5 m; shield tower 16 m2, worst 19.1 m;
supply depot 39 m2, worst 12.0 m. It is slack in the hand-made collision boxes at the TOPS: square box corners round the round/
tapered antenna and emitter heads (every tower box has art under >= 60 % of its top), and two supply-depot boxes round the crane boom at
12-13 m (art under only 26 % and 39 % of their tops). With nothing under those corners the probe reads down to the platform or ground,
hence 19-21 m. Effect: bullets, rockets and low flyers can clip invisible corners at 12-23 m. Not reachable on foot or by ground
vehicles. Not fixed here (it is the approved art's own collision); fix = trim those boxes to the art, ~1 h, on request.
Whole map, citycoll on (survival + ridgefix on): city_loose 0 in all 3 bands, undrawn 0, terr 0; LOOSE down from 60 to 5 (Anvil vehicle
depot 288 m2 / 2.1 m, air pad 12 m2, command 36 m2, crash-site Drawbridge hull 60 m2 / 5.9 m + wing 8 m2). Those 5 are left as listed.

## v1.4 (10 Dec): no trap pits + tower tops fitted (coordinator calls under NO INVISIBLE WALLS)
**Ruin pit stair (citycoll_v68 v1.4).** The open hole from v1.3 is a pit as deep as the ground storey, and that storey is shuttered
(no window openings), so someone who dropped in could not get out. Now a DRAWN concrete stair (blocks of <= 0.9 m rise each, from
the lowest ground under the building; the infantry jump clears 1.36 m) stands against the hole's far side, with matching collision.
It is seen only looking down into the hole; the outside look is unchanged. Red: REACH_CITYCOLL_CONTROL=nostair.
**Tower tops (new switch towercoll_v68, ON in data/v68/towercoll/towercoll.json, env REACH_TOWERCOLL_V68=on|off wins).** Only the
art-collision rows whose tops stood > 0.5 m over their own art (> 0.1 m2) change: a convex hull of the art inside the old box where
that hull already sits on the art, else the art's own triangles inside the box (static concave, both faces). Made by
files/tools/v68/towercoll/towercoll_fit.py (deterministic; needs trimesh, shapely, rtree). Offline, whole piece, collision over art:
sensor tower 14.5 -> 0.8 m2, shield tower 15.5 -> 1.0 m2, supply depot 13.8 -> 0.4 m2 (cloud_results/v14/towercoll_fit.txt).
Rows: sensor 23 (2 hulls, 19.2k tris), shield 22 (20 hulls, 2.3k tris), depot 11 (6 hulls, 6.1k tris). All static, one copy each.
**Apply.** Copy files/ over the tree, then `python -I tools/patch_groundsweep_v68.py <tree>`. It is safe on a fresh tree, on v1 and on
v1.3 (cities.gd gets only the stair lines if v1.3 is in). New hooks: anvil_layout.gd (2, # V68 TOWERCOLL) and
tests/v66desert/anvil_coll_gate.gd (ARTBOX skips the fitted rows: they have no box centre to probe).
**Gauges (cloud, fold2 + ridgefix v1.3):**
| Row | Expect | Cloud |
|---|---|---|
| PE_on (tests/v68citycoll/pitescape.gd) | PITESCAPE PASS | PASS: 96 damaged buildings, 47 closed rooms all have a window way out, 0 trapped |
| PE_red_nostair (REACH_CITYCOLL_CONTROL=nostair) | FAIL | FAIL: 49 trapped (the split ruins) |
| PE_off (REACH_CITYCOLL_V68=off) | PASS | PASS (the old lid: no pits) |
| GC_on_A (gsweep, ruin box A) | city_loose 0 | 0, undrawn 0 (the stair is drawn) |
| TC_on (gsweep, allbuildings, Anvil box) | tower_loose 0 | 0 (loose 8 -> 5) |
| TC_red_off (REACH_TOWERCOLL_V68=off) | tower_loose 3 | 3 |
| AG_tc_on / AG_tc_off (anvil_coll_gate.gd, allbuildings) | all PASS | COUNT, ARTBOX, VISUAL, ROUTE, SPAWN, PARK all PASS |
PITESCAPE reads the collision height map in each building's frame, walks (up <= 1.0 m, any drop) to open ground, and, for a closed
patch, looks for a window gap (horizontal rays at sill + 0.25 and sill + 1.0 that leave the building).
**Frame time:** both switches only change static shapes built at load. The PC_ROWS.bat hold arm now runs citycoll+towercoll on vs off.
