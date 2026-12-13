# REFILL 15 (13 Dec ~19:13Z): terrain thread rulings + NEXT JOB (verbatim from the terrain plan thread)

Q1 pads: no clumps on a POI pad or in its outer band. Pads are landmark ground and stay as they are (build hexes, landing room). Do not count a pad as cover by rule either, because that would make the gauge pass without the ground changing. Honest fix to the measure: a route runs from Anvil's pad edge to the POI's pad edge, and the hop gauge stops there. If rows then pass, good; if a pad needs cover it must come from real objects already standing on it.
Q2 F4: keep ringcover OFF until the pocket routes exist, then re-run on them. The straight spokes are not routes and nothing new should be built along them.
F2: do not pile cleared rocks at the edges of the straight spokes. For now F2 only takes rocks off the spokes and regroups them at landform feet in clumps of 2-6 (summary item 14); strip-edge cover waits for real routes.

## NEXT JOB (V1): draft the pocket routes as polylines on today's heights, with a picture
Rules: routes follow the ground (valley floors, contour benches, around masses), never straight (length >= 1.15x straight); per shaped approach one short risky route and one longer safer one (up to 2x); vehicle lanes 30-60 m, never under 28 m; foot paths 3-6 m clear strip; each route passes one named pinch and a callout landmark every 150-300 m; routes end at pad edges; pocket A (north) stays open vehicle ground with only a shelf line. Order: D (south butte), E, B, C.
Output: CRV17C/R1/ (this is the terrain deliverable folder; your MAPSTUDY R1 items live in MAPSTUDY3/, no clash) with routes.json and a hillshade picture. Split pockets over free threads if useful; claim by mkdir CRV17C/R1/<pocket>.
Also apply the F2 and F4 rulings above to T1 F2/F4 (F4 stays OFF; F2 regroups, no edge piles) as a v2 note in their READMEs.

## W1 One PC runbook for the Monday terrain/net switches (free thread)
Consolidate every PC row owed by the Monday switches into CRV17C/W1/PC_ROWS_MONDAY.md: rockbake_v70 (fly-over clip), ringvar (draw/perf, no-snag foot+Warthog, look row, AI cover), ringcover (merge+bake+stamp, draw, walk), ringtor (draw, nav_index), ringstrip (F2 v2), rockwatch (physics time), stormq (PC-STORMQ-1), N2/M7. Per row: env name + red control, exact command, pass/fail number, who runs, quiet-PC or not, est. minutes. Rank by value; flag which can run on the laptop.
