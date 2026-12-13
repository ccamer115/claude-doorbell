# P2: today's 2 km ring around Firebase Anvil vs the MAPSTUDY-2 ranges (gap table)
Claude2, cloud, 13 Dec 2026 ~19:00Z. A baseline for the terrain redo. Fiction: a video game.

**What was measured.** The ground the demo plays: Rim v4 heights (sha 57fd7601) and the live ridgefix_v68 data (props, cover plan and map in data/v68/ridgefix/; ridgefix is always on when the Rim is on). The live ridgefix height file (5e9edd82) is not in the cloud. Inside the ring it differs from Rim v4 by at most 1.5 m of smoothing and the SW runway earthwork (at most 0.83 m), and the ridge roads lie outside 2.8 km, so the heights here are within about 1.5 m of the live ground. Ring = 300 m < r <= 2,000 m (inside 300 m is the fortress pad). Speeds come from fps/data/tuning.json: player run 4.5 m/s and sprint 9 m/s. Vehicle and foot slope limits come from the nav bake (tools/desert/bake_nav.py): Wraith/Scorpion class 22° with a 4.5 m radius, Ghost/Warthog 28°, soldiers 38°.
**All numbers in the "today" column are MEASURED** by script (scripts/, outputs P2_metrics_part1/2.json), unless a row says ESTIMATE. The study columns are as in MAPSTUDY2_SUMMARY: Halo and Battlefront II columns are estimates (±30%); the BAR column is measured at ring-fit scale.
Bearings: 0° = east, 90° = south (x east, z south, north = -z). Picture: `P2_ring_today.png` (hillshade, boulders, foot routes, least-cost tank paths, landmarks).

## Headline (plain)
1. **The ring is one open, gently rolling plate.** 96 % of it is under 15° and less than 1.3 % is steeper than a tank can climb. A tank can cross 99-100 % of the circle at 600-1,400 m from Anvil. There is no barrier, no central mass and no choke: an attacker can come straight in from any of the 16 bearings, along 15 distinct least-cost paths.
2. **Rocks are strung along the spokes.** The cover plan put its boulders along straight lines from Anvil to each POI, so there are 2.8x more rocks within 10-30 m of a planned route than on average ground. From above and from the ground this reads as "lines of rocks". The study rule is the opposite (the lane is the clear strip). Rocks are also not kept off the tank paths (ratio 1.2; Boulder Beach has no rock within 100 e of a lane and 17x fewer palms within 50 e). Density differs hugely too: our ring has 397 rocks per km², Boulder Beach about 5 per km² at ring-fit (47 rocks in groups of 2-3 at slope feet).
3. **Rock variety is the weakest point.** 3 meshes make up 98 % of the rocks, and the top mesh alone is 47 %. There are only 2 height classes (1.4 m and 2.2-4 m). The sector mix is the same everywhere (about 47/27/26 % in every 45° sector). M7 (size, shape and tilt) and N2 (fade) address part of this (Monday).
4. **Sightlines and open share already sit in range.** Median sightline 202 m, open share 73 %. But 24 % of rays run past 400 m, and the clutter is not grouped into bands.
5. **Landmarks are thin and one-sided.** 18 landmark candidates in the ring, median spacing 408 m. A spot sees a median of 3 within 1.5 km, but 10 % of spots see at most 1. The built landmarks (wreck, ruins, spire) all sit in the SE quarter. The SE neck spires work as giants: they are seen from 81-88 % of the ring.

## Gap table
| Measure | Today (measured) | Halo (est.) | BF2 (est.) | BAR ring-fit | Verdict |
|---|---|---|---|---|---|
| Vehicle lane width (Wraith class, clear of slope >= 22° and props) | 15 least-cost paths: median width 32-198 m (median of the path medians 82 m), p10 8-57 m | 25-100 m | 40-80 m (20-30 in clutter) | median 150-500; narrowest 31-260 | Widths are in range, but there are no lanes: open ground everywhere, narrowed only by rock scatter |
| Foot path clear strip (planned routes, nothing within either side, capped at 40 m each side) | median > 80 m, p10 53-73 m | 4-20 m | 3-10 m | n/a | Not a path: no defined foot paths exist; the routes are straight POI lines on open ground |
| Cover gap on main routes (cover = object >= 1 m within 20 m of the route line) | hops median 26 m (2.9 s sprint); p90 124 m (14 s); worst 556 m (62 s); 24 % of gaps > 54 m (6 s) | 20-60 m = 3-7 s | 10-60 m = 2-9 s | ~20 m inside clumps | **Partly met**: typical hops are fine, but every route has 160-560 m bare stretches (Artifact Beta, Listening Post and Ashwell lines worst) |
| Nearest cover from a route point | median 19 m, p90 44 m, max 271 m | - | - | - | cover_plan's own figure (worst on route 64 m) uses another measure; at 20 m offset, 10 % of route points are more than 44 m from cover |
| Cover heights | rocks: 1.4 m crouch 26 %, 2.2-4 m boulder 73 %, > 4 m 1 %; nothing at 1.6-2.2; terrain: local relief in a 200 m window median 18.7 m, 74 % of ground >= 12 m | crouch 1.3-1.6; boulder 2.2-4; hills 5-12 | 1-1.5; 4-10; spires 5-30 | n/a | Classes are present, but every rock of a mesh is the same size (9 distinct sizes in total) |
| Sightline median / long (eye 1.7 m to target 1.7 m, 400 spots x 24 rays) | median 202 m, p75 384 m, p90 664 m; 24 % > 400 m | 60-200 / 260-450 | 50-250 / 300-400 | 289-1,667 / 3.9 km | **Median met**; the long tail is too long (rule 6: break lines over ~400 m) |
| Height change per 100 m on lanes | tank paths median ~4.4 m (range 2.2-13.8); foot lines 1.1-11.5 | 3-10 m | 2-6 m | 0.7-4.5 | Met on most paths; the SE path toward the Watch Plateau climbs 13.8 m |
| Height change per 100 m in the rough | median 3.9 m, p75 8.1 m, p90 13.1 m | (8-15 m rule 7) | - | - | The rough is barely rougher than the lanes: high ground does not flank the lanes |
| Slope classes of the ring | < 5°: 57 %, 5-15°: 40 %, 15-22°: 2.1 %, 22-28°: 0.4 %, 28-38°: 0.5 %, >= 38°: 0.8 % | - | canyon 10-20 m/100 | BAR land 0.7-4.5 /100 | Almost no vertical play inside 1.4 km (input for MAPSTUDY-3) |
| Routes / barriers | Tank passes 100 % of the circle at 600 and 1,000 m, 99 % at 1,400 m, 96 % at 1,800 m (8 gaps >= 28 m, 4 blocks >= 50 m, longest 142 m, at the SE plateau foot (bearings 31-48°) and the south butte (87-107°)); 15 distinct least-cost tank paths from 16 bearings | 3 foot + 1-2 vehicle routes | 3 per phase, 2 vehicle lanes | 2-5 lanes, up to 2x unequal | **Not met**: no route shaping; least-cost paths are 1.0-1.2x the straight line, so there are no short-risky vs long-safe choices |
| Landmark spacing / visible | 18 in the ring (8 terrain highs >= 25 m prominence, 5 POIs, 1 hulk 6 m, Glass Flats ruins, 1 outlier spire, fortress); nearest-neighbour median 408 m, p90 640 m; visible within 1.5 km: median 3, p10 1, min 0 | 50-300 m / 3-5 | 150-250 m / giants always | 434-847 m / 1-8 | **Partly met**: spacing too wide (rule 8: 150-300 m); the W and N halves have only soft rises and POI pads |
| Giant visible from the whole ring | SE neck spires (tops 301-323 m): seen from 88 % and 81 % of spots; the 211 m Watch Plateau top centre 0 % (its rim hides it) | always | always | - | **Met** (SE only; nothing anchors the W) |
| Open share | 73 % of 64 m blocks hold < 3 cover objects; 61 % hold none; 72 % of ground is > 25 m from any obstacle; dense blocks (>= 10) 1.3 % | 50-70 % | 40-75 % | 75-86 % | **Share met; banding not met** (clutter is spread along spokes, not gathered into fields and belts) |
| Rocks and paths | 4,873 rocks in the ring (397/km²); 3 meshes = 98 % (sail 47 %, cleat 26 %, table 26 %); yaw unique 3,390/4,873; each mesh has a single size; clumps (12 m link) median 2, loners 39 % of groups, Clark-Evans R 0.31; rocks near tank paths x1.2 (25 m 1.08, 50 m 1.20); near planned routes x2.8 | rocks at hill feet, lane floor clear | spires off the lanes | no rock within 100 e of a lane, palms 17x fewer within 50 e; 47 rocks (~5/km²) in groups of 2-3 at slope feet; 5 rock + 14 palm models | **Not met** (variety, lane clearing); clumping matches (median 2; Boulder Beach rocks median 2); density 80x higher than Boulder Beach |
| Sector identity | rock mix per 45° sector: sail 44-50 %, the same in all 8; ground splat not measured (PNG not in the cloud tree); packed tracks only on the plateau ramps and butte roads | halves differ | phase identity | - | **Not met** (ESTIMATE for the sand: from the bake scripts, the splat is driven by slope and height, not by sector) |
| Pop-in | boulders: 2,048 m cells, 900 m by cell centre, pop (L4); bodies for undrawn rocks 34 % (M7 check); with N2 (Monday): 256 m cells, nothing within 900 m culled, fade 100 m, undrawn bodies 0; outcrops and cliffs never culled | - | - | - | **Met only with N2 on** (Monday) |

## The 12 rules, today
| # | Rule (short) | Today |
|---|---|---|
| 1 | Lanes clean; the clear strip is the path; paths marked by packed sand, not rock lines | **NOT MET.** Rocks line the route spokes (x2.8) and sit on the tank paths (x1.2); no packed-sand path marking in the ring |
| 2 | Rocks in small clumps of 2-6, ~15 % loners | **PARTLY.** Clumps median 2 (p90 5), R 0.31 (BAR 0.34-0.43); loners 39 % of groups, too many |
| 3 | 15-20 meshes, none over 10 %, yaw + tilt + scale jitter | **NOT MET.** 3 meshes = 98 %, the top one 47 %; yaw only. M7 adds per-rock size, shape and tilt (Monday); meshes still owed |
| 4 | Size grows with distance from the lane | **NOT MET.** The same size mix everywhere; big outcrops are rare (54 in the ring) |
| 5 | Cover hop 3-6 s on main foot routes | **PARTLY.** Median hop 2.9 s at sprint, but 24 % of hops exceed 6 s and the worst run 18-62 s |
| 6 | Break sightlines at 200-400 m; median 60-250 m | **PARTLY.** Median 202 m met; 24 % of rays > 400 m |
| 7 | Lanes nearly level, high ground beside them | **NOT MET.** Lanes 2-6 m/100 (fine), but the rough is no higher (median 3.9 m/100): no flanking high ground inside 1.4 km |
| 8 | A landmark every 150-300 m, 3-5 in view, one giant | **PARTLY.** Giant met (SE spires); spacing 408 m; median 3 in view, 10 % of spots see <= 1 |
| 9 | 2-3 unequal routes, one central mass, chokes 30-110 m | **NOT MET.** Open from every bearing; no central mass; no chokes inside 1.8 km |
| 10 | Clutter in bands and pockets, ~70 % open | **PARTLY.** 73 % open, but the clutter runs in thin lines, not fields |
| 11 | Each sector its own ground identity | **NOT MET.** The same rock mix in all 8 sectors (sand not measured) |
| 12 | No pop-in: cull by size, never the big ones | **PARTLY**; **MET with N2** (Monday) |
Score today: 0 met, 6 partly, 6 not met. With M7 + N2 landed: rule 12 met, rule 3 partly.

## Biggest gaps, in order of what a player feels
1. No route shaping (rules 9 and 7): the approach is a 360° open plate.
2. Rocks strung along straight spokes (rule 1): the "lines of rocks" look, and cover sitting on the travel line.
3. Rock sameness (rules 3, 4 and 11): partly cured by M7; still 3 meshes.
4. Long bare stretches on routes (rule 5) and 400 m+ sightlines (rule 6) in 1 ray of 4.
5. Thin landmarks in the W and N halves (rule 8).

## Method notes and limits
- Lanes: 4 m grid; Wraith class open = slope < 22°, no prop footprint and clearance >= 4.5 m. Least-cost paths from the pad edge to 16 points on the ring edge (cost 1 + slope/22 x 2). Width = 2 x distance to the nearest closed cell along the path, 400-1,900 m from Anvil.
- Cover = any nav prop >= 1.0 m tall (rocks, buildings, hulks). Terrain folds are not counted as cover, so the gaps here are an upper bound for players who use the dune stripes.
- Sightlines: 2 m height grid plus prop tops. A ray ends where a 1.7 m target is first hidden.
- Landmarks: terrain highs with >= 25 m prominence in a 400 m window, merged within 250 m, plus hulks, glass cities, spires, the oasis and POIs. A POI with no structure counts at 8 m. ESTIMATE: what counts as a landmark is a judgement.
- The cloud has no splat PNGs, so ground texture identity is not measured.
- Re-run: `python -I scripts/ring.py` then `ring2.py` and `sketch.py` (they need the Rim v4 height from /mnt/project-files/height_2m.r16.zip.part0* and a source tree at ~/m7/t7; edit the paths at the top).
