# MAPSTUDY-2 sheet: Beyond All Reason "supreme_isthmus_v2.1" (macro only)

Source data: the map's own files from Claude1's extract (`bar_maps_extracted.tar.gz`, sha256 cdca72ac...): the `.smf` heightmap and feature list, `mapinfo.lua` (read as text only, never run) and `mapconfig/featureplacer/set.lua` (read as text). **Every number on this sheet is MEASURED from that data** by a script, except where a line says ESTIMATED. Units: elmos (e, the engine's length unit). Metres are given at **ring-fit scale**: the whole map squeezed to 4 km wide so it lies over the 2 km ring around Firebase Anvil (0.326 m per elmo). BAR has no official metre scale ([engine units page](https://beyond-all-reason.github.io/spring/articles/units-of-measurement)), so read metres as "what this shape would be on our ring", not real-world size. Map page: https://www.beyondallreason.info/map/supreme-isthmus (24x24, 16 players, author Nikuksis)

![overhead sketch](sketch_supreme_isthmus_v2.1.png)

The sketch is drawn by our script from the heightmap and feature list (terrain classes, contours, lanes, chokes, peaks, scatter). No game image is used.

## What it is
Two big lakes cut the square diagonally. The only land link between the north-east and south-west halves is one diagonal land bridge (the isthmus) about 4,000 e long. Each half is a broad, mostly flat plain (62% of land is under 5°) rimmed by cliff-walled plateaus in the corners and two crater lakes. Small rocky islets dot the lakes.

## Ground shape (MEASURED)
| Item | Value |
|---|---|
| Size | 12,288 x 12,288 e (ring-fit 4.0 x 4.0 km) |
| Height range | -109 to 639 e; median land 67 e (ring-fit relief ~244 m) |
| Water | 46% of map (44% deeper than 20 e = no tanks) |
| Land slope mix | flat <5°: 62% · gentle 5-15°: 16% · rolling 15-27°: 8% · steep 27-54° (bots only): 5% · cliff ≥54°: 8% |
| Where tanks can go | 49% of the map (slope <27°, water ≤20 e: BAR TANK movedef limits from [movedefs.lua](https://raw.githubusercontent.com/beyond-all-reason/Beyond-All-Reason/master/gamedata/movedefs.lua)) |
| Where bots can go | 52% (slope <54°) |
| Peaks (prominence >200 e) | 17, median spacing 2,277 e (~741 m) |
| Peaks visible at once from a lane (terrain only) | median 8, range 4-10 |
| Resource (metal) spots | 90, median spacing 474 e (~154 m) |
| Cluttered share of land | 19% of 256 e blocks hold 3+ features; the rest is open |

## Lanes and chokes (MEASURED)
Method: shortest tank path between the two sides' start positions (side A = even start slots 0-14 in the north-east, side B = odd slots 1-15 in the south-west; that split is ESTIMATED from the start-slot layout, the lobby's real boxes were not in the extract), then the next lane found after blocking a 500 e band around earlier lanes, kept while no longer than 2.2x the first. Width = distance between tank-blocking edges (cliff/steep/deep water) measured across the lane.

| Lane | Length | Narrowest | 10th pct width | Median width | Up/down per distance | Net relief |
|---|---|---|---|---|---|---|
| R1 | 4,042 e (~1,316 m) | 800 e (~260 m) | 1,177 e (~383 m) | 1,534 e (~499 m) | 20 e per 1,000 e (2.0 per 100) | 41 e (~13 m) |
| R2 | 4,164 e (~1,355 m) | 747 e (~243 m) | 769 e (~250 m) | 1,113 e (~362 m) | 20 e per 1,000 e (2.0 per 100) | 40 e (~13 m) |
| R3 | 4,286 e (~1,395 m) | 272 e (~88 m) | 657 e (~214 m) | 928 e (~302 m) | 20 e per 1,000 e (2.0 per 100) | 43 e (~14 m) |

## Sightlines (MEASURED, terrain only)
From points every ~4% along each lane, 24 directions, eye and target 1.7 m at ring-fit. Trees and water do not block.
Median 5,120 e (~1,667 m), 90th pct 7,568 e (~2,464 m), longest 7,984 e (~2,599 m) (capped at 8,000 e); 70% of rays reach past 3,000 e.

## Scatter: how features sit (MEASURED)
Clark-Evans R: 1.0 = random, below 1 = clumped. Lane affinity: share of features within 400 e of a lane divided by share of land within 400 e (above 1 = hug lanes, below 1 = avoid lanes).

| Class | Count on land | Per km² (ring-fit) | Typical gap to nearest | Clark-Evans R | Clumps (150 e link) | Lane affinity |
|---|---|---|---|---|---|---|
| tree | 2481 | 288 | 30 e (~10 m) | 0.38 | 117 clumps, median 9, max 98, 21 loners | 0.85 |
| ground | 0 on land (almost all in water) | | | | | |

Models and variety: 56 distinct models, top five cycas5 x211, cycas4 x200, cycas3 x200, cycas7 x187, cycas2 x167.
Vegetation only (palms, oaks, birches); no rock features. Plants are strongly clumped (R 0.38: copses of about 9, biggest 98) and 84% stand on flat ground. They sit slightly closer to cliffs and shores than open land does (median 195 e vs 272 e), so copses read as edge dressing, and the bridge itself stays almost bare (lane affinity 0.85). Every placed object has its own rotation (2,595 unique values out of 2,638). The 157 'anemone' plants are all under water.

## What it teaches for the Anvil ring
- One big readable choke beats many small ones: the whole front funnels into a single land bridge with a narrowest point of ~750-800 e across its main lanes (~245-260 m ring-fit) and a 272 e (~90 m) pinch at its edge.
- The bridge has almost no relief (about 2 e up or down per 100 e travelled, ~40 e net), so the fight is about position across the width, not height.
- High ground lives at the corners and rims, far from the main lane, and acts as a landmark: 4-10 peaks are visible from every point on the bridge (median 8).
- Open water gives very long sightlines (median 5,120 e); land cover is clumped copses, not even sprinkle.

## Gaps / caveats
Metre values depend on the ring-fit scale choice. Sightlines ignore trees. Lanes are tank lanes; bots can also climb the 27-54° slopes (5% of land).
