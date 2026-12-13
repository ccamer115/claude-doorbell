# R1 routes, WHOLE 2 km ring (pockets A-E, one pass), v2. Claude2 cloud, 13 Dec ~19:55Z. Fiction: a video game.

Costa 19:16Z: "I just want it in a radius, maybe 2 kilometers around the base". This replaces the per-pocket drafts: pocket E (R1/E) is folded in and re-run by the same router, pocket B's partial draft (R1/B) is superseded, and my D draft is folded in.
Applied to every pocket: Claude1's terrain review of pocket E (19:19Z, items 1-7) and the B gate ruling (19:38Z).

Files: `routes.json` (36 routes + proposed callouts + B gate posts + split masses + checks), `R1_ring_routes.png` (hillshade, north up), `scripts/` (ring_v2.py = base_v2.py + router, then final.py, then draw_v2.py; deterministic, about 6 min on the cloud box).
Ground: Rim v4 heights (57fd7601) + ridgefix props. All numbers are MEASURED on that ground. Draft: nothing in the game reads it and nothing is built.

## What is in it
- **10 edge approaches**, each with a short risky vehicle lane, a safer vehicle lane and a foot cut: A1 Relic Alpha (NW), A2 N, B1 NE (toward Outpost Kilo), B2 E, C1 SE, C2 SSE, D1 S (past the butte), D2 SSW, **E4 SW (new, review item 5)**, E3 W.
- **3 short links** with one vehicle lane + one foot path each (review item 3): A3 Anvil-Salt Pan, E1 Anvil-Dry Wells, E2 Anvil-Pelican Wreck.
- **129 proposed callouts with a type**: 54 tor, 52 pedestal rock, 23 hull piece (E = hull pieces, A/C = pedestal rocks, B/D = tors). With them plus today's landmarks and tors, **no route runs more than 300 m without a callout** (max gap 164-300 m on all 36).
- **B neck gate**: tors T1 + T3 moved onto the B1 short lane at its pinch (248, -959), one each side, 50 m lane gap, staggered 90 m. T5 moved to compass 20 deg / 1.35 km = (462, -1269).
- **10 split masses**, one per pair, at 900-1,300 m from Anvil, with the room between the two lanes. That is the input for ringshape_v70.

## Rule checks (all 36 routes, measured)
| rule | result |
|---|---|
| every route >= 1.15x straight | 34/36. **E2 foot 1.04x and E1 foot 1.149x fail**: on these short links the foot cut has to stay 20-60 m off the lane AND be shorter than the lane, and there is little room for both |
| safer <= 2x straight, >= 1.2x its risky lane | all 10: 1.37-1.56x straight, 1.23-1.39x risky |
| a pair is two real routes | shared ground (within 60 m) 2-17%; Anvil arrivals 302-306 m apart on all 10 |
| vehicle lanes 30-60 m, never under 28 | min 28.8 m on every lane (4 m grid, +-4 m) |
| foot strip 3-6 m | >= 6 m everywhere |
| foot cut 20-60 m off the lane and shorter than it | median 26-49 m off; p10 8-34 m (the ends share the pad edge); 0.82-0.99x the lane length |
| turn radius (25 m lanes / 8 m foot) | foot 99-100% of samples; risky lanes 97-100%; safer lanes 90-99% (worst: C2 safer 90%, B2 safer 91%) |
| one named pinch per route | yes; edge approaches 649-1,099 m from Anvil; links: Pan Gate, Wells Gate, Wreck Neck |
| ends at pad edges | yes, 4 m outside (pad radius = pad_m, same as pocket E) |

## What the next steps (ringshape_v70) have to know
1. **The pinches have to be built.** Today the router finds a 30 m lane almost everywhere, so each pinch is just the narrowest open point (29-49 m today). The build sets 40-60 m with wreck (E) or rock (A-D).
2. **South of Anvil is crowded.** C2, D1 and D2 all use the gap north of the south butte, around (-170 to 100, 1,070-1,090). The D1 and C2 pinches land on the same spot. That gap is a real choke on today's ground. It is the natural central-mass pinch for pocket D, but the build must keep 28 m for every lane through it.
3. **Some safer lanes take wide loops.** B1 safer runs along the E ring edge and reaches Anvil from the east, so its split mass is 1.2 km wide. E4 safer comes in from the south. They are legal (<= 2x), but if the terrain owner wants tighter pairs, the fix is a waypoint, not a rule change.
4. **T5 sits beside the B1 short lane**, not the long safe one: here the B safer lane runs far east. Either move T5 east, toward (1,000, -900), or bend B1 safer past it.
5. Proposed callouts sit 30 m (foot) or 45 m (lane) off the line, on the side away from other routes. They are not yet checked against the masses still to come.

## Limits
- Heights are Rim v4. The live ridgefix height (5e9edd82, <= 1.5 m different inside the ring) is not in the cloud.
- Lane width and clearance come from a 4 m grid (+-4 m). Exposure (who sees the route) is not computed.
- Ring entry points are my picks at the 1,990 m circle (bearings in the script). Move them there.
