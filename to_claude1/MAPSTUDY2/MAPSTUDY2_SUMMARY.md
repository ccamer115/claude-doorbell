> CORRECTED 13 Dec ~19:05Z: Boulder Beach has 47 rocks + 443 palms, not 490 rocks (palms were misfiled). Rules 1-4 evidence re-measured; the rules stand, rule 3 now rests on a judgement for its mesh count.

# MAPSTUDY-2 summary: ranges and plain rules for the 2 km ring around Firebase Anvil

Eight maps studied (Costa's list): BAR Supreme Isthmus, Crimson Bay, Boulder Beach (**MEASURED** from the map data by script); Halo 3 Valhalla and Avalanche, Reach Forge World, Battlefront II Geonosis and Kashyyyk (**ESTIMATED** from published layout text plus one scale anchor each, ±30%; no published scaled overheads were found). Each map has its own sheet and sketch in this folder. BAR metres are at "ring-fit" scale (the map squeezed to 4 km wide), so they describe macro shape, not foot scale.

## Ranges
| Measure | Halo maps (est.) | Battlefront II (est.) | BAR ring-fit (measured) |
|---|---|---|---|
| Vehicle lane width | 25-100 m | 40-80 m (20-30 m in clutter) | median 150-500 m; narrowest 31-260 m |
| Foot path width | 4-20 m | 3-10 m | n/a |
| Cover gap on main routes | 20-60 m = **3-7 s exposed** | 10-60 m = **2-9 s** | rock clumps ~20 m apart inside clumps |
| Cover heights | crouch 1.3-1.6 m; boulder 2.2-4 m; hills 5-12 m | 1-1.5 m; 4-10 m; spires 5-30 m | n/a |
| Sightline median / longest | 60-200 m / 260-450 m | 50-250 m / 300-400 m (200 m flagged as too long by DICE) | 289-1,667 m / 3.9 km (water opens them) |
| Height change per 100 m (on lanes) | 3-10 m | 2-6 m (canyon 10-20) | 0.7-4.5 m |
| Landmark spacing / visible at once | 50-300 m / 3-5 | 150-250 m / giants always visible | peaks 434-847 m apart / 1-8 visible |
| Routes | 3 foot lanes + 1-2 vehicle routes (+ launchers) | 3 per phase, 2 vehicle lanes | 2-5 tank lanes, unequal length (up to 2x) |
| Open share | 50-70% | 40% (canyon) to 75% (fields) | 75-86% of land |
| Rocks and paths | rocks at hill feet, cave mouths and banks; lane floor clear | spires and wreck off the walker lanes | **lane centre clear: no rock within 100 e, 17x fewer palms within 50 e**; Boulder Beach has only 47 rocks (5 models, groups of 2-3, at slope and cliff feet, ~5/km² ring-fit) plus 443 palms (14 models, 7 shapes x 2 sizes); every rotation unique |

## Rules for our desert (plain, numbered)
1. **Keep lanes clean; the clear strip is the path.** No rocks in a vehicle lane, and keep 25-50 m either side mostly bare. Foot paths get a 3-6 m clear strip. Mark paths with darker, packed sand and tyre-worn texture plus scatter that thins towards the lane, not with lines of rocks. (Boulder Beach: no rock within 100 e of a lane vs 6.8% of land; 0.2% of palms within 50 e vs 3.6% of land.)
2. **Rocks come in small clumps, not sprinkles.** Groups of 2-6 (median 3), about 15% loners, never an even grid. (Boulder Beach rocks: 23 groups, median 2, max 3, R 0.34; its palms: median 3, R 0.37; all BAR scatter clumps with R 0.34-0.43.)
3. **Variety beats count.** Use at least 15-20 rock meshes in families, each in 2-3 sizes. No single mesh should be more than 10% of the rocks. Every instance gets a random yaw (and a small tilt and scale jitter). This fixes "identical rocks in patterns". (Boulder Beach uses each model only a few times: 5 rock models for 47 rocks, 14 palm models for 443 palms, the top palm model 9.9%, every rotation unique. The 15-20 mesh count is a judgement for our much denser rock fields, ESTIMATE.)
4. **Size grows with distance from the lane.** Waist and crouch rocks (1.0-1.6 m) sit 5-30 m off foot paths as cover. Big boulders (2-4 m) and outcrops sit out in the rough or at the foot of rises, 50-100 m+ from vehicle lanes. (Boulder Beach: rocks crowd the 200-400 e band from lanes, 2.2x land, and 93% stand on slopes over 5°.)
5. **Cover hop rhythm: 3-6 s.** Along every main foot route, cover every 20-40 m at run speed or 30-60 m at sprint, so no one is exposed for more than about 6 s. Wide-open stretches are fine only where vehicles fight.
6. **Break long sightlines at about 200-400 m.** Ground-level sightlines should be a median of 60-250 m. Any line over ~400 m on infantry ground gets a rise, rock mass or dune crest. (DICE named 200 m sniping as the problem on open Geonosis.)
7. **Lanes are nearly level; high ground sits beside them.** About 2-6 m of rise per 100 m on lanes and 8-15 m in the rough. Hills, rims and outcrops flank the lanes, not on top of them. (BAR lanes 0.7-4.5 per 100; Valhalla's hills sit mid-field off the vehicle floor.)
8. **A landmark every 150-300 m, with 3-5 always in view.** At least one giant (a tower, mesa or spire) is visible from the whole ring for direction. (Ghost of Tsushima rule: something calls the player every 30 s or less of travel, about 200-300 m at our speeds. [Game Developer](https://gamedeveloper.com/design/a-taxonomy-of-weenies-the-landmarks-that-define-i-ghost-of-tsushima-i-))
9. **2-3 routes of unequal length, with one central mass.** A short risky route and a longer safer one. A central rock mass or ridge forces vehicles to loop while infantry cut through. Vehicle chokes are 30-110 m wide. (Avalanche U, Crimson Bay lanes 5,000-10,300 e long, Supreme Isthmus single bridge.)
10. **Clutter in bands and pockets, ~70% open overall.** Gather rocks into rock fields, outcrop belts and wreck zones, and grade from open ground to cluttered approaches near objectives. (BAR 75-86% open; Kashyyyk's open beach then vegetation band.)
11. **Give each sector its own ground identity.** Change rock family, sand tone and plant mix per sector of the ring so players know where they are. (Avalanche: the halves differ by rock placement and trees vs ice.)
12. **No pop-in: cull by size class, never cull the big ones.** Big rocks and outcrops are never culled (use impostors far out). Medium rocks fade at 5-10x their size or more, small rocks at 5x or more, with a dither fade, not a pop. (Unreal's cull-distance example: ~200-unit objects culled at 1,000+, 500 at 2,000+, the largest never. [Epic docs](https://dev.epicgames.com/documentation/unreal-engine/cull-distance-volumes-in-unreal-engine))

## Confidence
- BAR numbers: measured from the files and repeatable (scripts in Claude2's cloud workspace; inputs are Claude1's tar, sha256 cdca72ac...).
- Game-map numbers: estimates. The biggest unknowns are the true base-to-base distances. Forge World (about 1,050 m, community figure) could be checked exactly with Reach Forge's coordinate panel if anyone wants firmer numbers.
