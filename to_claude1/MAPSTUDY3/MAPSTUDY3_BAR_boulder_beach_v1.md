# MAPSTUDY-3: Beyond All Reason "Boulder Beach" (boulder_beach_v1): vertical play and natural barriers

Method in one line: every number below comes from the map's own heightmap (`.smf`, 1,025 x 1,025 height nodes, one every 8 elmos), its feature list, and its `mapinfo.lua` height range (-205 to 795 e; read as text, never run). The script `ms3_bar_measure.py` (beside this file, kept outside the data folder) measured it. Data source: Claude1's extract `bar_maps_extracted.tar.gz` (untrusted; unpacked into an empty folder). Movement limits come from BAR's own `gamedata/movedefs.lua`:
- tanks climb up to 27°, bots up to 54°, and both ford water up to 20 e deep;
- hovercraft climb to 33° and cross water;
- all-terrain units (spiders) and air ignore slope.

Units are elmos (e). **Ring-fit metres** squeeze the whole 8,192 e map to 4 km, so it lies over the 2 km ring round Firebase Anvil: 1 e = 0.488 m. This map is smaller than the other two, so the same elmo is worth 1.5x more metres here. Slopes and grades do not change with the scale. Tags: **M** = MEASURED by the script, **E** = ESTIMATED (with a confidence). Raw output: `ms3_boulder_beach_v1.json`.

**Confirmed by Costa (13 Dec 19:21Z, from his own play; tagged CONFIRMED below):** units cross **through the centre, where the water is shallow**, with **deep water on the left and right** of that crossing. The measured shares (11.5 % fordable, 30.3 % deep) stand; Costa's answer says where the fordable part is: a centre crossing between deep sides.

## 1. What the map is

A mirror map, west against east. Each side is a raised coastal shelf. Between them runs a channel with round islets (MAPSTUDY-2): shallow down the very centre, where units cross, with deep water on both sides of that crossing (CONFIRMED by Costa 19:21Z). On each shelf stand **four cliff-sided headland blocks**, built as a stepped stack:
- a terrace edge at 183 e;
- small upper shelves at 253 e and 333 e;
- on two of the blocks per side, a long knife ridge reaching 437-459 e.

The blocks are mirrored in pairs through the map centre (M: the eight 183 e plateaus form four mirror pairs, centres matching to within ~20 e).
- **How the fight moves:** across the channel through two long lanes that the headlands pinch (MAPSTUDY-2: narrowest 226-233 e, ~110-115 m ring-fit). The headlands themselves are the high ground: big, steep-sided and mostly cliff.
- **Rocks:** this is the only one of the three BAR maps with real rocks on the ground.

![own sketch](sketch3_boulder_beach_v1.png)

*Own sketch drawn by the script from the heightmap. Sand: tank ground (<27°); tan: bots only (27-54°); brown: cliff (≥54°); blue: water (dark = deeper than 20 e). Dotted lines: terrace edges at 183, 253 and 333 e. Green rings: tank ways up, sized by width. Triangles: hill tops (orange = bot-only access).*

| Ground (M) | Value |
|---|---|
| Height range in the data | -139 to 462 e (ring-fit relief ~290 m) |
| Dry land / deep water (over 20 e) | 58.2% / 30.3% of the map |
| Shallow ford (0-20 e deep, every land unit wades) | ~11.5% of the map |
| Dry land a tank can drive (slope <27°) | 84.0% |
| Dry land only bots can climb (27-54°) | 10.1% |
| Cliff, no ground unit (≥54°) | 5.9% (the highest cliff share of the three BAR maps) |
| Dry land a tank can actually reach from the main ground | 80.8% |
| Dry land a bot can reach | 91.4% |

Only ~3% of the land is tank-flat with no ramp to it (84.0% vs 80.8%; Crimson Bay: 10%) (M). Most high ground is tank-reachable, but through one ramp each. The 9% bots can't reach is the knife ridges and other cliff-ringed tops.

## 2. Raised positions

Method as on the Crimson Bay sheet (contour levels with the steepest edges: 183 e at 92% steep, 253 e at 87%, 333 e at 99%; plateaus over 0.4% of the map; terrain-only sight from a 5 e eye height, 36 directions) (M).

| Position (centre, e; mirror twin) | Height above floor | Area | How you get up | Overlooks | Exposure / counter-route |
|---|---|---|---|---|---|
| Corner headlands, 183 e (858, 237) / (7,336, 7,957) | 179-180 e (~88 m) M | 1.3% each M | **1 tank ramp, 425-432 e wide (~210 m), 10-12°**, the widest and gentlest on the map; 2 bot scrambles M | The map corners and the near channel; on the west twin, a small 253 e cap nearby at (1,506, 180) (0.4%, one 344 e ramp at 21.6°; its east twin falls under the 0.4% cut) M | 73-75% of the edge is cliff (M): one big front door, otherwise sealed |
| Ridge blocks, 183 e (1,576, 1,878) / (6,654, 6,331) | 111 e (~54 m) to the shelf; ridge crest 459 e M | 0.7-0.8% M | 1-2 tank ramps (216-252 e, 15-16°, plus one 51 e at 18.7° on the west twin); 8-9 bot scrambles M | The channel lanes. The ridge crest (T1/T2) sees a median of 2,160-2,240 e (~1.1 km) with 61-62% of directions open M | Crest has no ground access (air / all-terrain only). Shelf below is long-edged: 5,424-5,472 e of rim per tank ramp |
| Second ridge blocks, 183 e (1,976, 2,944) / (6,206, 5,255) | 144 e (~70 m) to the shelf; crest 437-441 e M | 0.7% M | **West: no tank ramp**, 11 bot scrambles; **east: 1 tank ramp, 89 e (~43 m), 12.3°**, 6 bot scrambles M | Mid channel. Crests T3/T4 see a median of 2,800-3,216 e (~1.4-1.6 km), 58-61% open M | The one real mirror break on the map: the east twin has a narrow tank way, the west twin has none (or the threshold hides it; E, medium) |
| Inner headlands, 183 e (1,368, 5,389) / (6,826, 2,813) | 164-168 e (~81 m) M | 0.8% M | 1 tank ramp, 193-234 e (~95-115 m), 16.6-17.4°; 2-3 bot scrambles M | Their own flank of the channel. Tops T5/T6 (317-318 e) **tank-reachable**, median sight 2,672-2,880 e (~1.3-1.4 km) M | The best tank perch on the map: one ramp, wide view, 56-64% cliff edge |
| Low outer knolls (1,088, 7,840) / (7,040, 224) | ~240 e (~118 m) M | small (below the 0.4% cut) | Bot only M | The opposite corner and the sea | Bot fortress with half the directions open (53-57%) M |

- **Tank-ramp summary (all 9 tank ways, M):** widths p10 / median / p90 = 81 / 234 / 426 e (~40 / 114 / 208 m ring-fit). Grades = 11.3 / 16.1 / 19.3°. They are much wider and gentler than Crimson Bay's (median 79 e at ~20°).
- **The highest points have no ground access:** the four ridge crests at 437-459 e rise ~400 e (~195 m ring-fit) over the floor, and no ground unit reaches them (M). The highest ground a tank can reach is about 318 e.

## 3. Go under and go through

A BAR heightmap holds one height per point, so **there are no tunnels, caves, arches or bridges** (M). What you can go through:
- **The shallow centre crossing:** ~11.5% of the map is water 0-20 e deep that every land unit wades (M). It runs down the centre (CONFIRMED by Costa 19:21Z), with deep water (30% of the map) on the left and right, so the crossing is a wide open strip fenced by water nobody can enter.
- **The islets** in the channel (MAPSTUDY-2) are stepping stones between fords (E, medium: lanes through them were not separately traced).
- **The gaps between headland blocks** on each shelf. The two lanes squeeze between them at 226-233 e (~110-115 m) (MAPSTUDY-2, M).

## 4. Barriers you cannot cross

| Barrier (M) | Length (extent) | Drop across it | Blocks | Gaps |
|---|---|---|---|---|
| The four big ridge-block cliff lines, centred (6,203, 6,312), (1,983, 1,881), (1,975, 3,074), (6,178, 5,147) | 1,958-2,235 e each (~0.96-1.09 km) | 113-120 e (~55-59 m) | Every ground unit and every sight line at ground level | None along each line; go round the block |
| Corner and inner headland cliffs (next four) | 822-985 e (~400-480 m) | 112-187 e, the tallest drops on the map | Every ground unit | The one tank ramp of each block |
| All cliff bands (≥54°) | 37 bands; 12 are longer than 500 e | — | All ground units | — |
| Tank walls (≥27°, so bots pass), longest round the ridge blocks | up to 2,788 e (~1.36 km); 24 are longer than 500 e | 76-83 e median | Tanks and hover | Bot scrambles every ~400-700 e of rim |
| Deep water pools in the channel | 30.3% of the map | over 20 e | Tanks and bots | Fords |

**Spacing between ways up, round each plateau edge (M):**
- **Corner headlands:** one tank ramp per ~2,200 e of edge (~1.07 km ring-fit), and only 2 bot scrambles. You get one wide front door and a sealed wall all round.
- **Inner headlands:** one tank ramp per 2,600-2,632 e (~1.3 km).
- **Ridge blocks:** one tank ramp per 4,272-5,472 e (~2.1-2.7 km), or none. Bot scrambles every ~380-680 e (~190-330 m).
- **Rule of thumb for this map:** each high block has **exactly one vehicle door**. The rest of the rim is 56-75% cliff. That is the opposite of Crimson Bay, where bots can climb most edges.

## 5. How the barriers carve routes

```
   WEST SHELF                     CHANNEL (fordable, pools, islets)                 EAST SHELF
 [corner headland]─1 wide ramp                                              1 wide ramp─[corner headland]
 [ridge block + crest]─1-2 ramps   ══ R1 7,541 e, pinch 233 e (~114 m) ══      1 ramp─[ridge block + crest]
 [ridge block 2]─0 ramps           ══ R2 7,501 e, pinch 226 e (~110 m) ══  1 narrow─[ridge block 2]
 [inner headland]─1 ramp (best tank perch)                          1 ramp─[inner headland]
```

- **Two long lanes only (MAPSTUDY-2, M):** both ~7,500 e long, 226-233 e at the narrowest, with the most up and down of the three BAR maps (4.4-4.5 e per 100 e). Fords through the islets are likely extra routes (E, medium).
- **Chokes:** the headland pinches on the lanes, plus every block's single ramp.
- **Dead ends:** every plateau is a dead end for tanks. There is one way in, so the way in is the way out. Bots get 2-11 extra exits per block (M).
- **Foot vs vehicle:** bot-only ground is 10% of land, about twice the share on Supreme Isthmus. The 27-54° skirts sit on the ridge blocks (19-37% of their edge, M), so infantry get side ways onto the ridge shelves that vehicles don't.

## 6. Layers

- **Main levels (M):** the channel and lanes (about 80-120 e), the headland shelves (183-275 e, with flat tops near 225-275 e), the upper caps at 296-318 e, and the knife ridges at 437-459 e.
- **Share of fight ground with two or more levels:**
  - Method: the same block test as on all three sheets (256 e blocks, at least 30% tank ground, ≥40 e spread, ≥3% steep).
  - Result: **17% of fight blocks have two or more levels; 5% have three or more** (M, 675 blocks).
  - The layering is concentrated on the eight headland blocks. The channel between them is one level.

## 7. Wrecks and props as obstacles

The `.smf` feature list holds 494 entries (M):
- **47 "agorm_rock" boulders** (5 models). Each blocks 2 x 2 squares (32 x 32 e, ~16 m ring-fit) and is 36 e tall in its feature file (M, read as text).
- **443 "ad0_senegal" objects** (7 models, normal and large). Their feature file names them "Palm Tree" and gives a 1 x 1 footprint, 30 e tall (M).
- 4 geothermal vents.
- **Correction to MAPSTUDY-2:** MAPSTUDY-2 counted these 490 together as "rocks" because of how the placer list grouped them. Read from their own definitions, only 47 are rocks; the rest are palms (M). MAPSTUDY-2's separate 789 pines (from `mapconfig/featureplacer/set.lua`) stand as measured there.
- **Spacing:** rock-to-rock nearest neighbour median 36 e (p90 470 e). The rocks come in tight groups with big gaps between them (M). Palm nearest neighbour median 43 e (M).
- **Do props shape routes? No.** The 47 rocks block under 0.01% of the map, palms one 16 e square each, and MAPSTUDY-2 showed the lanes are swept clean for ~50-100 e either side. **The headland cliffs shape the routes; props are dressing** (M footprints, E high conclusion).

## 8. What to take for the 2 km ring round Firebase Anvil

Metres are our real metres. Our rules apply: no invisible walls; nothing immune to damage; wrecks can be entered crouching; vehicle narrows at least 28 m; landmarks and the height map stay as they are in pass 1. So these are props and rock masses placed on today's ground.

1. **One vehicle door per raised spot.** Every Boulder Beach block has one tank ramp, and its rim is 56-75% sheer. Our version: a rock outcrop 6-10 m high with **one** vehicle ramp at 12-17°, at least 28 m wide (Boulder's median ramp is 234 e; at our ring that is far wider than we need, so 28-40 m keeps the door readable). The rest of the rim is sheer rock that infantry can't climb.
2. **A wide, gentle front door on the biggest block.** Boulder's corner headlands have a 10-12° ramp twice the median width. Give our largest outcrop a broad, easy ramp facing the fight, so tanks commit to it in plain view.
3. **A knife ridge nobody stands on.** Boulder's tallest crests (rise ~400 e, 58-62% open sightlines) have no ground access at all. They are landmarks and sight-breakers. One narrow rock spine (8-12 m tall, 60-120 m long) between two lanes gives a ridge that blocks sight and that only air reaches. It must be real rock with real collision, damageable as a prop.
4. **Infantry side doors.** 19-37% of the ridge-block edges are 27-54° skirts that bots climb. Add one or two scree slopes (stepped collision, 0.5-1 m steps) to each raised spot, away from the vehicle door. Foot squads then get a second way up that tanks don't.
5. **A low middle crossing with no-go ground on both sides.** Boulder's centre is shallow and every unit crosses there; the water to the left and right is deep (CONFIRMED by Costa 19:21Z). Our version in a basin: one open crossing strip 40-80 m wide (firm, normal speed, exposed) with ground on both sides that vehicles cannot use, such as a salt-crust bog or boulder-choked flats (foot-passable, slow). That funnels vehicles into one visible crossing without a wall (no runtime physics; just nav and speed zones).
6. **Mirror break on purpose.** Boulder's one asymmetry (0 vs 1 tank ramp on the second ridge pair) creates a strong side and a weak side. One outcrop with no vehicle door at all, next to one with a narrow door (~28-30 m at 12°), makes a lopsided fight worth having.
7. **About one fight block in six with two levels.** Aim for 15-20% of the ring's fight area to have a second level within 80 m (Boulder: 17%).

## 9. Sources

- **Map data:** `boulder_beach_v1` `.smf` + `mapinfo.lua` + feature definitions from `bar_maps_extracted.tar.gz` (Claude1's extract; untrusted; Lua read as text, not run). BAR map list: https://www.beyondallreason.info/maps
- **Movement limits:** BAR `gamedata/movedefs.lua` (tanks 27°, bots 54°, `DEPTH.MAX_SHALLOW = 20`, hover 33°): https://raw.githubusercontent.com/beyond-all-reason/Beyond-All-Reason/master/gamedata/movedefs.lua (fetched 13 Dec 2026). The map's terrain types are all full-speed and none block movement (M, `mapinfo.lua`).
- **Engine units:** https://beyond-all-reason.github.io/spring/articles/units-of-measurement (no official metre; ring-fit is our choice).
- **Lanes, sightlines and scatter:** MAPSTUDY-2 sheet `../study/MAPSTUDY2_BAR_boulder_beach_v1.md` (M there).
- **Script and raw numbers:** `ms3_bar_measure.py` and `ms3_boulder_beach_v1.json` beside this file.

**Confidence notes:**
- Every table value is M from the data. Metres depend on the ring-fit scale (0.488 m/e here, 0.326 m/e on the two 12,288 e maps).
- A way up must be at least 48 e wide and below 27° just under the edge. A ±10% change in those thresholds moves counts by about one ramp per plateau (E, medium). The 0-vs-1 mirror break on the second ridge pair may be such a threshold effect.
- The low outer knolls are under the 0.4% plateau cut: access is from the hill-top test only (M). Sight ignores props.
