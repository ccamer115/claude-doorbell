# MAPSTUDY-2 sheet: Beyond All Reason "crimson_bay_v1.1a" (macro only)

Source data: the map's own files from Claude1's extract (`bar_maps_extracted.tar.gz`, sha256 cdca72ac...): the `.smf` heightmap and feature list, `mapinfo.lua` (read as text only, never run) and `mapconfig/featureplacer/set.lua` (read as text). **Every number on this sheet is MEASURED from that data** by a script, except where a line says ESTIMATED. Units: elmos (e, the engine's length unit). Metres are given at **ring-fit scale**: the whole map squeezed to 4 km wide so it lies over the 2 km ring around Firebase Anvil (0.326 m per elmo). BAR has no official metre scale ([engine units page](https://beyond-all-reason.github.io/spring/articles/units-of-measurement)), so read metres as "what this shape would be on our ring", not real-world size. Map page: BAR map list https://www.beyondallreason.info/maps (search "Crimson Bay")

![overhead sketch](sketch_crimson_bay_v1.1a.png)

The sketch is drawn by our script from the heightmap and feature list (terrain classes, contours, lanes, chokes, peaks, scatter). No game image is used.

## What it is
A C-shaped mainland wraps a bay, with two long islands to the west and east. A rugged central massif (up to ~650 e) and a broken southern highland split the land, so the north and south meet through a coastal corridor on the bay side, a pass over the massif, and a long road around the east.

## Ground shape (MEASURED)
| Item | Value |
|---|---|
| Size | 12,288 x 12,288 e (ring-fit 4.0 x 4.0 km) |
| Height range | -84 to 652 e; median land 90 e (ring-fit relief ~240 m) |
| Water | 39% of map (37% deeper than 20 e = no tanks) |
| Land slope mix | flat <5°: 46% · gentle 5-15°: 20% · rolling 15-27°: 12% · steep 27-54° (bots only): 18% · cliff ≥54°: 5% |
| Where tanks can go | 50% of the map (slope <27°, water ≤20 e: BAR TANK movedef limits from [movedefs.lua](https://raw.githubusercontent.com/beyond-all-reason/Beyond-All-Reason/master/gamedata/movedefs.lua)) |
| Where bots can go | 60% (slope <54°) |
| Peaks (prominence >200 e) | 10, median spacing 1,334 e (~434 m) |
| Peaks visible at once from a lane (terrain only) | median 1, range 0-2 |
| Resource (metal) spots | 121, median spacing 377 e (~123 m) |
| Cluttered share of land | 14% of 256 e blocks hold 3+ features; the rest is open |

## Lanes and chokes (MEASURED)
Method: shortest tank path between the two sides' start positions (side A = north mainland slots 3, 5, 11, 13; side B = south mainland slots 0, 2, 8. Island and sea slots were left out. This split is ESTIMATED; the lobby's real boxes were not in the extract), then the next lane found after blocking a 500 e band around earlier lanes, kept while no longer than 2.2x the first. Width = distance between tank-blocking edges (cliff/steep/deep water) measured across the lane.

| Lane | Length | Narrowest | 10th pct width | Median width | Up/down per distance | Net relief |
|---|---|---|---|---|---|---|
| R1 | 5,020 e (~1,634 m) | 358 e (~116 m) | 362 e (~118 m) | 604 e (~197 m) | 7 e per 1,000 e (0.7 per 100) | 29 e (~10 m) |
| R2 | 5,724 e (~1,863 m) | 115 e (~38 m) | 232 e (~76 m) | 809 e (~263 m) | 25 e per 1,000 e (2.5 per 100) | 69 e (~22 m) |
| R3 | 10,285 e (~3,348 m) | 608 e (~198 m) | 665 e (~216 m) | 1,002 e (~326 m) | 8 e per 1,000 e (0.8 per 100) | 68 e (~22 m) |
| R4 | 9,855 e (~3,208 m) | 160 e (~52 m) | 231 e (~75 m) | 488 e (~159 m) | 35 e per 1,000 e (3.5 per 100) | 84 e (~27 m) |
| R5 | 9,130 e (~2,972 m) | 96 e (~31 m) | 302 e (~98 m) | 636 e (~207 m) | 40 e per 1,000 e (4.0 per 100) | 90 e (~29 m) |

## Sightlines (MEASURED, terrain only)
From points every ~4% along each lane, 24 directions, eye and target 1.7 m at ring-fit. Trees and water do not block.
Median 2,560 e (~833 m), 90th pct 5,536 e (~1,802 m), longest 7,984 e (~2,599 m) (capped at 8,000 e); 42% of rays reach past 3,000 e.

## Scatter: how features sit (MEASURED)
Clark-Evans R: 1.0 = random, below 1 = clumped. Lane affinity: share of features within 400 e of a lane divided by share of land within 400 e (above 1 = hug lanes, below 1 = avoid lanes).

| Class | Count on land | Per km² (ring-fit) | Typical gap to nearest | Clark-Evans R | Clumps (150 e link) | Lane affinity |
|---|---|---|---|---|---|---|
| tree | 1444 | 149 | 37 e (~12 m) | 0.34 | 79 clumps, median 14, max 152, 3 loners | 0.97 |

Models and variety: 76 distinct models, top five euro_birch_tree_07_1 x42, euro_birch_tree_02_4 x37, euro_birch_tree_05_4 x34, euro_birch_tree_08_2 x32, euro_birch_tree_05_2 x32.
Vegetation only (birches, oaks, firs): 1,444 on land in tight copses (R 0.34, median copse 14 trees, only 3 loners). 74% stand on flat ground, and they sit further from slopes and shore than the average land point (median 215 e vs 148 e), so they fill flat meadows rather than lining edges. Lane affinity is about neutral (0.97). 76 distinct models; rotations nearly all different (1,454 unique out of 1,592).

## What it teaches for the Anvil ring
- Terrain blocks sight: the central massif means a median of just 1 peak is visible from a lane (0-2), and median sightlines are 2,560 e, half of Supreme Isthmus.
- Lanes of very different character: a flat coastal corridor (narrowest ~358 e, ~116 m ring-fit, nearly level at 0.7 e per 100), a climbing pass with a 115 e (~38 m) notch, and long eastern loops with 96-160 e pinches and 3.5-4 e of climb per 100 e.
- Three-plus routes of unequal length (5,000 to 10,300 e) give a short risky route and long safer ones.

## Gaps / caveats
Side split is our assumption (FFA-style start slots). Metres depend on the ring-fit scale. Sightlines ignore trees.
