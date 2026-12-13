# V1 pocket E (W/SW: Pelican Wreck + Dry Wells): draft routes on today's ground. Claude2 cloud, 13 Dec ~19:20Z. Fiction: a video game.

Files: `routes_E.json` (9 polylines plus the numbers below), `pocket_E_routes.png` (hillshade, north up), `scripts/pocket_e.py` + `scripts/draw_e.py` (deterministic).
Ground: Rim v4 heights (57fd7601) + ridgefix props (33,478). This is a draft: nothing in the game reads it and nothing is built.

## In plain words
- Pocket E today is **open, gently rolling sand with scattered boulders**. Every route found a 30 m+ lane almost anywhere.
- **There is no natural pinch** and **almost no callout landmarks**: only Pelican Wreck sits within 120 m of any route.
- So the routes below are where the ground itself wants you to go: low ground, benches, around the knolls. The **pinches and callouts are what the pocket's wreck-and-hamlet pieces must build**.
- Each pinch and each "callout needed" spot is marked on the picture and in the json.

## Routes (3 approaches, each with a short risky vehicle route, a longer safer vehicle route, and a foot path; all end at pad edges)
| route | from -> to | length | x straight | lane width min / p10 / median | pinch (proposed name, place) | callouts needed (gap > 300 m) | up+down |
|---|---|---|---|---|---|---|---|
| E1 short risky | Anvil pad edge -> Dry Wells pad edge | 582 m | 1.22 | 32 / 33 / 51 m | **Wells Gate** (-272, 376) | 2 | 32 m |
| E1 safer | same | 740 m | 1.55 | 32 / 33 / 41 m | Wells Gate safer line (-296, 300) | 2 | 42 m |
| E1 foot | same | 552 m | 1.16 | >= 6 m strip | Wells Gate squeeze (-280, 308) | 2 | 32 m |
| E2 short risky | Anvil pad edge -> Pelican Wreck pad edge | 489 m | 1.16 | 32 / 33 / 43 m | **Wreck Neck** (-316, -272) | 1 | 23 m |
| E2 safer | same | 618 m | 1.47 | 28.8 / 32 / 36 m | Wreck Neck safer line (-284, -332) | 2 | 34 m |
| E2 foot | same | 487 m | 1.16 | >= 6 m | Wreck Neck squeeze (-320, -268) | 1 | 23 m |
| E3 short risky | W ring edge (-1980, 120) -> Anvil pad edge | 1,939 m | 1.15 | 32 / 49 / 60 m | **Hamlet Gap** (-1192, 236) | 8 | 127 m |
| E3 safer | same | 2,359 m | 1.40 | 32 / 32 / 36 m | Hamlet Gap safer line (-1868, 96) | 10 | 122 m |
| E3 foot | same | 1,948 m | 1.16 | >= 6 m | Hamlet Gap squeeze (-1868, 108) | 8 | 113 m |

**Rules check**
- Every route is at least 1.15x the straight line. Each safer route is 1.2-1.3x its risky one, and 1.40-1.55x straight, inside the 2x cap.
- Vehicle lanes never go under 28 m: the minimum is 28.8 m, on E2 safer near the wreck pad. Foot paths keep a clear strip of at least 6 m.
- Routes end 4 m outside the pad edge (Anvil 300 m, Dry Wells 120 m, Pelican Wreck 40 m). No route enters a pad.

**How the lines were found**
- **Short risky:** the shortest drive on the ground (slope cost only). Where that came out under 1.15x, it got the smallest bend through the lowest nearby ground that reaches 1.15x.
- **Safer:** prefers low ground (under the 300 m-window mean) and staying within ~15 m of cover (rocks, or slopes of 30 deg and up). It is at least 1.2x the risky route, and bent to the other side of the risky one where needed, with no doubling back.
- **Foot:** may climb to 38 deg and slip between rocks. It still needs a 3 m clear strip; it found 6 m+.
- **Width:** the router keeps every vehicle lane at least 30 m clear of steep ground (22 deg or more) and rocks. That is why "min 32 m" shows up everywhere: the ground is wider than that, and the pinch is the narrowest *open* point.

## What the pocket build has to add (from these lines)
1. **Three pinches.**
   - Wells Gate (E1) and Wreck Neck (E2) are close to Anvil's pad, about 130-190 m out. That fits "more clutter near the wall".
   - Hamlet Gap (E3) is mid-pocket at (-1192, 236). Build the hamlet's huts and wreck pieces to squeeze it to 28-40 m for vehicles, with 4-8 m foot slots. Keep the drive floor bare (summary item 5).
2. **Callouts every 150-300 m.** Today they are missing everywhere except at Pelican Wreck. The yellow triangles mark 1-10 spots per route, 20-40 m off the line, where a hut, a wreck piece or a rock stack would serve. E3 needs the most: 8-10 along 2 km.
3. **The safer lines need cover to be safer.** Today they are safer only because they keep lower and nearer the existing boulders. Their cover must come from the pocket's own pieces placed at the line's edges, never on the drive line (P2: today's rocks sit on routes x2.8).
4. **Tor T4 from T1 F5 (ringtor_v70, OFF)** stands at (-541, 58), between E3 and E1, 60-150 m off both lines. It would make a natural callout for the inner end of E3. If pocket E's design wants that ground for huts instead, move it (data only).

## Limits
- The heights are Rim v4. The live ridgefix height file (5e9edd82, <= 1.5 m different inside the ring) is not in the cloud.
- Lane width is measured on a 4 m grid, so +-4 m.
- Exposure (who can see the route) is not computed. "Safer" means lower and nearer cover.
- The W ring entry point (-1980, 120) is my pick for where an enemy enters pocket E. Move it in the script if the terrain plan names another.
