# MAPSTUDY-2 sheet: Beyond All Reason "boulder_beach_v1" (macro only)

Source data: the map's own files from Claude1's extract (`bar_maps_extracted.tar.gz`, sha256 cdca72ac...): the `.smf` heightmap and feature list, `mapinfo.lua` (read as text only, never run) and `mapconfig/featureplacer/set.lua` (read as text). **Every number on this sheet is MEASURED from that data** by a script, except where a line says ESTIMATED. Units: elmos (e, the engine's length unit). Metres are given at **ring-fit scale**: the whole map squeezed to 4 km wide so it lies over the 2 km ring around Firebase Anvil (0.488 m per elmo). BAR has no official metre scale ([engine units page](https://beyond-all-reason.github.io/spring/articles/units-of-measurement)), so read metres as "what this shape would be on our ring", not real-world size. Map page: BAR map list https://www.beyondallreason.info/maps (search "Boulder Beach")

![overhead sketch](sketch_boulder_beach_v1.png)

The sketch is drawn by our script from the heightmap and feature list (terrain classes, contours, lanes, chokes, peaks, scatter). No game image is used. Correction (13 Dec ~19:05Z): the dots drawn as "rocks" in this sketch include the 443 palms; only 47 are rocks (see the scatter section).

## What it is
Mirror-symmetric west vs east. Each side is a raised coastal shelf; between them is a wide, shallow, fordable channel (shallow ford covers ~12% of the map) with deep pools and round islets. Cliff-edged headlands push out into the channel and pinch the crossings. It is the only one of the three maps with any rocks, and there are only 47 of them (most of what looked like rock scatter is palms; see the correction below).

## Ground shape (MEASURED)
| Item | Value |
|---|---|
| Size | 8,192 x 8,192 e (ring-fit 4.0 x 4.0 km) |
| Height range | -139 to 462 e; median land 96 e (ring-fit relief ~293 m) |
| Water | 42% of map (30% deeper than 20 e = no tanks) |
| Land slope mix | flat <5°: 39% · gentle 5-15°: 29% · rolling 15-27°: 15% · steep 27-54° (bots only): 10% · cliff ≥54°: 7% |
| Where tanks can go | 59% of the map (slope <27°, water ≤20 e: BAR TANK movedef limits from [movedefs.lua](https://raw.githubusercontent.com/beyond-all-reason/Beyond-All-Reason/master/gamedata/movedefs.lua)) |
| Where bots can go | 65% (slope <54°) |
| Peaks (prominence >200 e) | 15, median spacing 1,735 e (~847 m) |
| Peaks visible at once from a lane (terrain only) | median 4, range 0-8 |
| Resource (metal) spots | 70, median spacing 644 e (~314 m) |
| Cluttered share of land | 25% of 256 e blocks hold 3+ features; the rest is open |

## Lanes and chokes (MEASURED)
Method: shortest tank path between the two sides' start positions (side A = west slots 0, 2, 4, 6, 8; side B = east slots 1, 3, 5, 7, 9 (clear from the layout)), then the next lane found after blocking a 500 e band around earlier lanes, kept while no longer than 2.2x the first. Width = distance between tank-blocking edges (cliff/steep/deep water) measured across the lane.

| Lane | Length | Narrowest | 10th pct width | Median width | Up/down per distance | Net relief |
|---|---|---|---|---|---|---|
| R1 | 7,541 e (~3,682 m) | 233 e (~114 m) | 323 e (~158 m) | 484 e (~236 m) | 44 e per 1,000 e (4.4 per 100) | 163 e (~80 m) |
| R2 | 7,501 e (~3,663 m) | 226 e (~110 m) | 318 e (~155 m) | 472 e (~231 m) | 45 e per 1,000 e (4.5 per 100) | 164 e (~80 m) |

## Sightlines (MEASURED, terrain only)
From points every ~4% along each lane, 24 directions, eye and target 1.7 m at ring-fit. Trees and water do not block.
Median 592 e (~289 m), 90th pct 3,880 e (~1,895 m), longest 7,984 e (~3,898 m) (capped at 8,000 e); 14% of rays reach past 3,000 e.

## Scatter: how features sit (MEASURED)
Clark-Evans R: 1.0 = random, below 1 = clumped. Lane affinity: share of features within 400 e of a lane divided by share of land within 400 e (above 1 = hug lanes, below 1 = avoid lanes).

| Class | Count on land | Per km² (ring-fit) | Typical gap to nearest | Clark-Evans R | Clumps (150 e link) | Lane affinity |
|---|---|---|---|---|---|---|
| rock (agorm_rock, 5 models) | 47 | 5 | 36 e (~17 m) | 0.34 | 23 clumps, median 2, max 3, 7 loners | 1.34 (but 0 rocks within 100 e of a lane) |
| palm (ad0_senegal, 14 models) | 443 | 48 | 43 e (~21 m) | 0.37 | 89 clumps, median 3, max 21, 15 loners | lane-shy: 17x fewer within 50 e |
| tree | 789 | 85 | 40 e (~20 m) | 0.43 | 51 clumps, median 5, max 168, 9 loners | 1.01 |

Models and variety: 55 distinct models, top five allpinesb_ad0_green_a_xs x91, allpinesb_ad0_brown_a_xs x90, allpinesb_ad0_brown_b_xs x74, allpinesb_ad0_green_c_xs x70, allpinesb_ad0_green_a_s x69.
**CORRECTED 13 Dec ~19:05Z.** The first version counted 490 "rocks". Read from each feature's own definition file (features/*.lua, as text), 443 of them are palms ("ad0_senegal", description "Palm Tree", category Vegetation) and only **47 are rocks** ("agorm_rock1-5", description "rock"). The script's name filter wrongly put "senegal" with the rocks. Numbers below are re-measured.
**Rocks: 47 boulders from 5 models** (top model 28 %), every rotation unique, all at scale 1.0. They sit in 23 tight groups (median 2, max 3, 7 alone; R 0.34). **No rock lies within 100 e of a lane** (6.8 % of land does); rocks crowd the 200-400 e band (2.2x land) and the slopes: 74 % stand on 5-27° ground, 19 % on 27°+, and their median distance to a steep or water edge is 58 e vs 144 e for land. So the rocks mark **slope and cliff feet beside the lanes**, not the open floor. Density is very low: ~5 per km² at ring-fit.
**Palms: 443 from 14 models** (7 shapes in a normal and a "_large" size; top model 9.9 %), every rotation unique, clumped (R 0.37, groups median 3). **Palms are what sweeps the lanes:** 0.2 % of palms within 50 e of a lane centre vs 3.6 % of land (17x fewer), easing to near-normal at 200-400 e; 58 % stand on flat ground. Pines (789 on land) are neutral to lanes (1.01).

## What it teaches for the Anvil ring
- Lanes are clean: no rock within 100 e (~50 m ring-fit) and 17x fewer palms within 50 e (~25 m). The clean strip itself is what marks the path.
- The few rocks sit in groups of 2-3 at the foot of slopes and cliffs, 100-400 e (~50-200 m) off the lanes: rocks belong to the landform, not the open floor.
- Variety: 5 rock models for 47 rocks (about 9 per model) and 14 palm models (7 shapes x 2 sizes) for 443 palms, every rotation unique. Repetition stays low because each model is used only a handful of times nearby.
- Crossings are narrow and long: two main lanes ~7,500 e long with narrowest points of 226-233 e (~110-115 m ring-fit) where headlands pinch, and the most up and down of the three maps (~4.4 e per 100 e).
- The headland cliffs block sight: the median sightline is just 592 e, though open water gives some long rays (90th pct 3,880 e).

## Gaps / caveats
Ring-fit here is 0.488 m/e (map is 8,192 e wide). Only two lanes passed the length filter; fords through the central islets are likely extra routes. featureplacement.lua in maps/ is not loaded by the map (the gadget reads mapconfig/featureplacer/set.lua), so it was ignored. Sightlines ignore trees and rocks.
