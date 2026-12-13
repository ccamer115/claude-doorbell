# CRV17C L4: why desert rocks pop in. Diagnosis only, Monday patch. (Claude2, cloud, 13 Dec 2026 ~18:35Z, on 8d973774 + I5 v3)
Fiction: a video game. The cloud has no rock art and no GPU, so nothing here was seen on a screen. The method: a code read, Godot 4.7.2's own engine source (tag 4.7.2-stable), and a model of the placement data (`rockpop.py` on data/v66/desert/props.json, output in `rockpop.txt`). The numbers are measured from the data and the code. What the eye sees is inferred.

## The cause, in one line
The small rocks (boulders, under 8 m: 24,268 of the 24,617 rocks) are drawn in **2,048 m square map cells**, one batch per rock kind per cell, and each batch has a **hard 900 m draw range measured from the centre of the whole cell**. So a whole cell of a few hundred boulders turns on in one frame. That can happen when the nearest of them is only a few metres away. Until then, boulders right next to the player are not drawn at all.

## Code path
- Desert game host, `_rocks()` → `_rock_cells()` (fps/v66/desert/desert_game_node.gd ~488-565). The switch rockcell_v66 is ON (data, and the bats set it on).
- data/v66/desert/desert.json: `rockcell_m 2048`, `rock_small_m 8`, `rock_small_end_m 900`. The code adds an end margin of 50 m and **no fade mode** (FADE_DISABLED).
- One MultiMeshInstance3D per (kind, cell): 108 boulder batches over the 11.2 km rock field. The 349 outcrops and cliffs have no range and are always drawn.
- Godot 4.7.2 (renderer_scene_cull.cpp `_visibility_range_check`): the distance is from the camera to **the centre of the node's AABB** (`transformed_aabb.get_center()`). Godot master has since changed this to the nearest point of the box, but 4.7.2 is what we ship. With FADE_DISABLED the margin is only hysteresis: a batch shows when its centre is under 850 m and hides past 950 m.
- Mesh LOD (render_forward_clustered.cpp ~1083) is picked per batch from the camera's distance to the batch's whole box. Inside your own cell that distance is 0, so every boulder in that cell, up to ~2.9 km away, draws at full detail. That is not a pop, but it is wasted triangles.
- visrange_v68 (which would cap ranges on all desert dressing) is OFF in data, so it does not touch the rocks today.

## Numbers (model of the shipped placement, 3,000 random player spots on the rock field and 40 straight 3 km walks)
| what | value |
|---|---|
| boulders within 50 m of the player that are NOT drawn | **34%** |
| ... within 150 m / 300 m | 35% / 36% |
| player spots with at least one missing boulder within 50 m | **33%** |
| boulders that appear together when a cell switches on | median **224**, max 803 |
| nearest boulder of a cell at the moment it switches on | min **3 m**, 10% 21 m, median **70 m**, 90% 221 m |
| switch-ons whose nearest boulder is under 100 m away | 68% |
So the pop-in distance is not one number. It is **anywhere from 3 m to ~1 km**, depending on where the player stands in the 2 km grid. Near the edges of a cell, the rocks around you are missing.

## Draw cost per ring (mean of 200 spots, every rock counted at full detail; triangles from the R1 manifest, 1,080-3,240 per piece)
| ring | rocks | triangles |
|---|---|---|
| 0-100 m | 14 | 17k |
| 100-300 m | 73 | 90k |
| 300-600 m | 202 | 249k |
| 600-900 m | 306 | 378k |
| 900-1500 m | 867 | 1.07M |
| 1500-3000 m | 3,489 | 4.3M |
Draw calls today are small: a few boulder batches in range at a time, plus up to 6 kinds x cells for the big rocks. The rings past 900 m are what the range exists to cut. An estimate, not measured: inside your own cell, up to ~1,000+ boulders draw at LOD0 out to the cell's far edge.

## Two fix options (Monday)
**(a) Small cells + the range from the rock's side + fade (recommended first).** Set `rockcell_m` to 256 m, set the range end to 900 m plus the cell's half-diagonal (+181 m) so no rock within 900 m is ever culled, and use fade mode SELF over a ~100 m margin, so far batches dissolve instead of switching.
- Estimated cost: the batches in range go from about 12 to ~170 draw calls (3 kinds x ~56 cells within 1,080 m). That is within the 2,000-draw ceiling but not free. 512 m cells give ~57 draws, with rocks up to ~360 m inside the range still culled early. Small cells also fix the LOD waste, because each batch gets its own LOD.
- Fade SELF is slower than no fade (Godot docs), and it only costs inside the margin band.
- Data plus ~5 lines in `_rock_cells`, behind a new switch. Gauge: the `rockpop.py` model must read 0% missing within 900 m, plus a PC frame-time row (ON vs OFF, same walk).

**(b) Bake the rock footprint into the ground as the 3D rocks go (the terrain-feel redo).** Past the 3D range, each boulder is drawn as a darker, rock-coloured patch in the ground colour texture (or a decal-free splat channel), so the far field still reads as rocky. The 3D rock then fades in over it, with no hole and no pop.
- Cost: ~0 runtime draws (the ground already samples splat textures). A bake step per placement change. Texture resolution limits it: the 4 m splat texel is about one boulder, so it reads as speckle, not shape.
- More work: a tools-side bake plus a shader tweak, and it needs Costa's eye. It pairs with (a): (a) stops the near pop, (b) hides the far edge.

## Files
README.md, rockpop.py (python3 -I rockpop.py props.json), rockpop.txt.
