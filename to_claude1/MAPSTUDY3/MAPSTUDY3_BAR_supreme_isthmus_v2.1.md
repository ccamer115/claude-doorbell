# MAPSTUDY-3: Beyond All Reason "Supreme Isthmus" (supreme_isthmus_v2.1): vertical play and natural barriers

Method in one line: every number comes from the map's own heightmap (`supreme_green.smf`, 1,537 x 1,537 height nodes, one every 8 elmos) and the `mapinfo.lua` height range (-148 to 655 e; read as text, never run). Two scripts kept outside the data folder measured it: `ms3_bar_measure.py` (shared with the other BAR sheets; raw output `ms3_supreme_isthmus_v2.1.json`) and `ms3_si_extra.py` (mesas, neck sections and islets; output `ms3_supreme_isthmus_v2.1_extra.json`). Data source: Claude1's extract `bar_maps_extracted.tar.gz` (untrusted; unpacked into an empty folder). Movement limits come from BAR `gamedata/movedefs.lua`:
- tanks climb to 27° and bots to 54°; both ford water up to 20 e deep;
- hovercraft climb to 33° and cross water;
- all-terrain units and air ignore slope.

Units are elmos (e). **Ring-fit metres** squeeze the 12,288 e map to 4 km, so it lies over the 2 km ring round Firebase Anvil: 1 e = 0.326 m. Slopes do not change with the scale; BAR heights are tall for their footprint, so ring-fit heights read high. Tags: **M** = MEASURED by script, **E** = ESTIMATED (with a confidence). Sketch: `sketch3_supreme_isthmus_v2.1.png` (drawn by our script from the heightmap; no game image).

## 1. What the map is

Two big lakes fill the north-west and south-east quarters. Between them a broad land band runs from the north-east corner to the south-west corner and pinches to a **neck about 1,950 e (~635 m) across** at the centre (M). That neck is the isthmus. The fight floor is low and flat: within 2,000 e of the centre, 96 % of land is below 80 e (M), and on the whole map 62 % of land is under 5° (M, MAPSTUDY-2).

The vertical play sits in three kinds of high ground, all cliff-walled:
- **Two lone mesas** stand one at each end of the neck, like gate posts: about 680 e across (~220 m), about 300 e above the floor, with cliffs on 94-96 % of the edge (M).
- **Two shore crescents** form cliff-backed plateaus on the lake shores, west and east of the neck.
- **Corner highlands** in the NE and SW corners are about 3,500 e across and stack three terrace levels (339, 449 and 509 e). Each holds a crater lake (M).

There are 56 small rocky islets in the lakes (M). There are no wrecks, caves or bridges. The only features are 2,481 trees on land (MAPSTUDY-2) and 4 geovents (M).

![sketch](sketch3_supreme_isthmus_v2.1.png)

## 2. Raised positions

Every hill top the script found with more than 200 e of rise ("tops", M). "Access" is the best ground class that can drive or walk to the top. "Views" are from the top at eye height, over terrain only (median and 90th-percentile sight length), and "seen" is the share of the map that can see the top.

| Top | Where | Height above floor | How you get up | Overlooks (median / p90 sight) | Seen from | Counter |
|---|---|---|---|---|---|---|
| T9 lone mesa | SW end of the neck (5,088, 7,808) | 412 e rise (~134 m); top 440 e | **none**: air or all-terrain only (96 % cliff edge) | 5,840 e / 7,968 e (~1.9 km / 2.6 km): the whole neck | 41 % | Unreachable by ground; shoot it from the 800-930 e passages either side |
| T10 lone mesa | NE end of the neck (7,360, 4,480) | 397 e (~129 m) | **none** (94 % cliff) | 5,840 / 7,968 e | 42 % | as T9 |
| T8 crater rim | NE highland (9,856, 2,432) | 493 e (~160 m) | **bots only** (10-11 bot scrambles per upper terrace, 0 tank ways at 339 e) | 2,704 / 7,968 e | 39 % | Bots and air; tanks only from below |
| T7 crater rim | SW highland (2,400, 9,824) | 512 e (~167 m) | none at the top cap; the 449 e terrace below has **1 tank ramp** (137 e wide ~45 m, 12.7°) | 2,784 / 7,968 e | 48 % | One ramp = one way in |
| T1/T2 corner summits | (8,800, 224) and (3,552, 12,096) | 560-576 e (~185 m) | none (100 % cliff at the 339 e edge) | 2,368-2,464 / 7,968 e | 56-58 % | Air only; landmarks more than positions |
| T3-T6 edge summits | map edges | 363-536 e | none | 560-3,056 e median | 25-58 % | as above |

Pattern (M): **none of the ten tops can be reached by a tank, and only one by bots.** Of the dry land, 79 % is reachable by tank and 82 % by bot from the main floor (M). High ground on this map is a landmark and an artillery or air perch, not a place infantry fight over. The one exception is the SW highland's 449 e terrace with its single 45 m ramp.

## 3. Go under and go through

None (M: no tunnels, arches, bridges or overhangs can exist in a heightmap; the only features are trees and geovents). The isthmus itself is the "bridge": a land link with water on both sides.

Hovercraft are the one class that goes "through": they cross the lakes and use the 56 islets (27 of them larger than 20,000 e², the largest 1.78 million e²) as stepping stones and cover (M). For our ring, the nearest idea is a dry wadi or salt flat that only light vehicles cross fast.

## 4. Barriers you cannot cross

| Barrier | Size | Blocks | Gaps through it |
|---|---|---|---|
| The two lakes | 43.5 % of the map is deep water (more than 20 e) (M) | tanks and bots; not hover or air; not sight (open water gives the longest sightlines on the map: median 5,120 e, MAPSTUDY-2) | only the neck, 1,950 e (~635 m) at its narrowest (M) |
| Cliff lines | 71 cliff bands (>= 54°), 18 of them over 500 e long; total 43,200 e of cliff (M). Longest 3,546 e (~1.15 km), median drop 140 e | everything on the ground; sight at the foot | the 18 long lines ring the corner highlands and shore crescents |
| Tank walls (27-54°) | 63 bands, 17 over 500 e; 43,900 e in total (M); the longest 3,695 e | tanks only: bots climb | bot scrambles (10-11 per upper terrace) |
| Lone mesas T9 and T10 | 680 e across, 300 e up (M) | ground units and sight across the neck ends | 818-935 e of tank ground on each side (M) |

Spacing between ways up (M): the corner highlands' 339 e level has **0 tank ways and 0 bot ways** over 3,300-4,800 e of edge each. The 449 e level has 0-1 tank ways and 10-11 bot scrambles (one about every 400 e of edge). The 509 e level has 0 tank ways and 7-10 bot scrambles.

## 5. How the barriers carve routes

Route graph (M; lanes from MAPSTUDY-2):

```
 NE plain ──(neck end: T10 mesa splits it into 2 channels, ~820-900 e each)──┐
                                                                               │  neck 1,950-2,500 e wide, ~4,000 e long, almost flat (2 e per 100 e)
 SW plain ──(neck end: T9 mesa splits it into 2 channels, ~890-935 e each)───┘
 Side paths: along each shore crescent the tank ground narrows to 144-216 e (~47-70 m) between cliff and water (M)
 Hover only: across either lake, island to island
```

- **Neck cross-sections** (perpendicular to the isthmus, every 5 % of its length, M): 7,500-9,600 e across on the plains, then 3,700-5,400 e where the mesas stand (split into 2-7 pieces), and 1,950-2,500 e in the middle third.
- **Tank lanes** (MAPSTUDY-2, M): 3 lanes, 4,042-4,286 e long, equal in length within 6 %. Narrowest points are 800, 747 and 272 e (the 272 e pinch is between a shore crescent and the water).
- **Loops:** each mesa makes a small loop at a neck end, so you can circle it. The neck itself has no loop: once in, you go forward or back.
- **Chokes:** one big choke (the neck) plus two forks at its ends. There is no foot-only route.

## 6. Layers

- Fight blocks (256 e squares with tank ground) that hold two or more height levels: **16 %**; three or more: **11 %** (M). Almost all of them are at the corner highlands and shore crescents.
- On the neck itself (within 2,000 e of the centre, M): below 30 e 50 %, 30-80 e 46 %, 80-150 e 0.6 %, 150-250 e 0.6 %, 250 e and up 3.1 % (the mesa tops). **In practice the neck is a single layer with two unreachable towers.**
- The corner highlands carry three terraces (339 / 449 / 509 e). Only bots and air use them.

## 7. Wrecks and props as obstacles

- No wrecks or rocks (M). The 2,481 trees stand in copses (median 9 trees, Clark-Evans R 0.38). 84 % of them are on flat ground, and they stay off the neck (lane affinity 0.85) (MAPSTUDY-2, M). They hide units and block some fire in BAR, but they shape no route.
- Islets: 56, median 19,400 e² (~2,060 m² at ring-fit, a 45 m patch) (M). They are hover cover, not obstacles for the land fight.
- So the terrain alone shapes the routes. Props only add texture.

## 8. What to take for the 2 km ring round Firebase Anvil

Metres here are our real metres. Our rules apply:
- no invisible walls;
- nothing immune to damage;
- wrecks can be entered crouching;
- vehicle narrows at least 28 m;
- landmarks and the height map stay as they are in pass 1.

So these are rock masses, rubble and wreck props placed on today's ground. P2 measured today's ring as an open plate: 96 % under 15°, and a tank crosses 99-100 % of the circle at 600-1,400 m.

1. **One readable neck per approach, not 16 open bearings.** On one or two approaches, build a choke from rock-mass belts: a 150-250 m wide passage (Supreme's neck at ring-fit is ~635 m; scaled to our foot fights, 150-250 m holds a squad fight and 2-3 vehicles abreast). Use belts of boulders and 6-12 m outcrops 300-600 m long on each side, with 2-3 crouch gaps for infantry in each belt (E, medium: the width is a judgement).
2. **Gate-post masses at the neck ends.** Put one 25-40 m rock stack, 12-20 m high, at each end of the choke, to split the entry into two 40-60 m channels (Supreme: mesas split each end into 2 channels). Unlike Supreme's mesas, give each a climbable rubble face, so the stack is a contestable perch and not a dead tower. One face should be sheer and damageable, and none should have an invisible edge.
3. **Keep the choke floor flat and bare.** Supreme's neck climbs 2 e per 100 e, with trees off the lane. Ours: at most 2-3 m rise per 100 m and no rocks on the drive line. Cover sits at the belt edges (P2: today's rocks sit on the route lines, 2.8x).
4. **Shore-style side squeezes.** Supreme's side path between cliff and water is ~47-70 m. Ours: one flank path 30-40 m wide (above the 28 m vehicle minimum) between a rock wall and a salt pan or soft-sand flat. Light vehicles move fast there, heavy ones are slow, and it is a real alternative to the neck.
5. **High ground as landmark, plus one ramp.** Supreme's corner highlands are seen from 48-58 % of the map and none can be reached by tank. Keep our big landforms (buttes, neck spires) as they are (pass 1 rule). Give at most one raised shelf in the ring a single 28-35 m vehicle ramp at 12-15° (Supreme's only tank ramp: ~45 m, 12.7°), with crouch-height rubble scrambles every 60-100 m for infantry.
6. **Open water's lesson for sightlines.** Supreme's longest views run over the lakes. Our salt pan does the same. So the pan should sit outside the choke, where long sight is a vehicle and sniper feature, not on the infantry route (P2: 24 % of our rays already run past 400 m).

## 9. Sources

- **Map data:** `supreme_isthmus_v2.1` `.smf` + `mapinfo.lua` from `bar_maps_extracted.tar.gz` (Claude1's extract; untrusted; Lua not run). Map page: https://www.beyondallreason.info/map/supreme-isthmus
- **Movement limits:** BAR `gamedata/movedefs.lua` (tanks `SLOPE.MINIMUM = 27`, bots `SLOPE.DIFFICULT = 54`, `DEPTH.MAX_SHALLOW = 20`, hover 33): https://raw.githubusercontent.com/beyond-all-reason/Beyond-All-Reason/master/gamedata/movedefs.lua
- **Engine units:** https://beyond-all-reason.github.io/spring/articles/units-of-measurement (no official metre; ring-fit is our choice).
- **Lanes, sightlines and trees:** `../study/MAPSTUDY2_BAR_supreme_isthmus_v2.1.md` (M there).
- **Today's ring:** `/mnt/project-files/CRV17C/P2/P2_GAP_TABLE.md` (M).
- **Scripts and raw numbers:** `ms3_bar_measure.py`, `ms3_supreme_isthmus_v2.1.json`, `ms3_si_extra.py`, `ms3_supreme_isthmus_v2.1_extra.json`.

**Confidence notes:**
- Every table value is M from the data. Sections 8.1-8.6 are E (judgement, medium).
- "Mesa" means the >= 250 e high-ground components that do not touch the map border. The neck sections are measured along the NW-SE perpendicular; the 1,950 e minimum is at the map centre.
- A tank way must be at least 48 e wide and under 27° just below the edge; ±10 % on the thresholds moves the way counts by about one per terrace (E, medium).
- Sight ignores trees.
- Metres depend on the ring-fit scale.
