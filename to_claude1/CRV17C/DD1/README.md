# DD1: video-study takeaways as ring pieces built from existing assets (Claude2 cloud, 13 Dec 2026)

**Files**
- `pieces.json`: the catalogue, 6 pieces. Each has asset ids and paths, sizes, tilt and placement rules, collision checks, draw and body cost, and whether it is data only or needs art.
- `DD1_pieces.png`: one side section per piece, with scale bars.
- `terrace_spots.json`: natural ground steps found on the Rim v4 heights.
- `scripts/`:
  - `clear.py`, `prof.py`: underside clearance scan of a hull's collision proxy.
  - `terrace.py`: natural-step search on Rim v4 heights.
  - `make.py`, `pic.py`: write the catalogue and draw the picture.

The reference maps inform shapes and sizes only. Every arrangement is original. Nothing in the game reads this yet. It feeds ringshape draft 3 and R1 v3.

## The six pieces
| # | Piece | Built from (existing) | Status |
|---|---|---|---|
| 1 | Lean-to wreck (walk-under hull) | Seraph (Dragonfly) hull + outcrop_keel prop + scatter | DATA ONLY. The PC must bake LOD1 trimesh collision. |
| 2 | Arched-plinth hut | nothing suitable exists | NEEDS NEW ART (Astra brief in the json). A greybox stand-in is data only. |
| 3 | Terrace wall with 3 m stair gaps | wall kit unsc_titanium_R4 at height_scale 1.2, or outcrop_stair x0.4 | DATA ONLY. Except at the one natural step, it needs a ground patch, which needs the height ruling. |
| 4 | Climbable tilted crash plates | PELSITE_DEBRIS_WING_L / BOOM_L / POD_L + boulder_table prop | DATA ONLY. The PC must read the wing size. |
| 5 | Ravine trench | pre-made ground patch (Terrain.stamp) + cliff_brow/flute lips at x0.3 | DATA ONLY, but needs the height ruling and a nav rebake. |
| 6 | Undercut rock maze | boulder_sail tilted 15-25°, cliff_brow x0.35-0.5, outcrop_stair rim | DATA ONLY, using the scale and tilt mechanism rockvary/ringvar already have. |

## Measured in this job
- **Seraph walk-under.** Scanned on the game's own Seraph collision proxy (5 convex parts), 0.5 m grid:
  - Rolled 15°: a stand-under strip 2.0-3.8 m clear, about 4 m wide and 19-24 m long, plus 62 m² of crouch-only space. The high wing edge sits at about 3.6-3.8 m, which an outcrop_keel (3.8 m tall) can prop.
  - Flat (roll 0): crouch only (max 1.7 m).
  - Rolled 25°: floats (7 m² touching the ground), so rejected.
  - The 5 convex parts would fill the gaps between wing and hull, which makes invisible walls. The piece needs the art's LOD1 trimesh, as pelsite_wreck95 did for the Pelican.
- **Longsword (Bombard) flat:** 1,104 m² of stand-under its wings, max 5.5 m, on the same proxy scan. That is landmark scale, too big for a neck.
- **No walk-under building exists.** Collision scan of the towers, reactor, depot and kit pieces: 0 m² stand-under at 2.2 m.
- **Natural terrace steps on Rim v4** (ring radius 350-2,000 m): only ONE 2.3-3.3 m step with flat ground above and below that runs 30 m or more. It is in pocket D at (-169, 1161) and is 42 m long. Slopes of 13-22° cover 5.2% of the ring.
- **Rock sizes** (manifest): sail 4.0 x 3.0 x 2.5, table 5.5 x 2.3 x 4.0, keel 10 x 3.8 x 5, stair 20 x 7 x 9 (walkable top at 5.9 m), brow 25 x 11.9 x 13.3 ("projecting brow, lower undercut").
- **Wall kit titanium** collision: 16.2 x 2.25 x 0.49 m, 20 boxes.

## Rules applied to every piece
- Vehicle lanes stay at least 28 m wide (the R1 router's rule): pieces sit at least 14 m plus half their size from lane centrelines. Foot gaps of 3 m are meant to block vehicles.
- **Clearance (GUESS):** stand 2.0 m, crouch 1.3 m. The crouch capsule is 1.15 m and the radius 0.35 m.
- **Lips at most 0.25 m:** the player controller has no step-up (pelsite #95 run).
- **Walk slopes at most 30°** (GUESS, below Godot's default limit of 45°).
- **No invisible walls:** collision follows the drawn shape. Trimesh for hulls and plates, rockfit scaled and tilted with the draw for rocks, the wall kit's own collision, walk-only ramps on layer 512.

## Open items for the PC
1. Seraph LOD1 trimesh collision, then run the crawl and stand line probe (g95-style).
2. Read the sizes of PELSITE wing_l and boom_l.
3. Confirm terrain_collide includes ground patches.
4. Nav rebake after any patch.
5. Draw counts for the Seraph wreck. The craft's material count can't be read in the cloud; 2-4 draws is a GUESS.

A height-map ruling is needed for the ravine and for terrace walls away from the natural step.
