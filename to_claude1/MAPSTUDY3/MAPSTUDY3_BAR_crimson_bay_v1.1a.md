# MAPSTUDY-3: Beyond All Reason "Crimson Bay" (crimson_bay_v1.1a): vertical play and natural barriers

Method in one line: every number below comes from the map's own heightmap (`Crimson.smf`, 1,537 x 1,537 height nodes, one every 8 elmos) and its `mapinfo.lua` height range (-208 to 652 e; read as text, never run). A script kept outside the data folder (`ms3_bar_measure.py`, beside this file) measured it. Data source: Claude1's extract `bar_maps_extracted.tar.gz` (untrusted; unpacked into an empty folder). Movement limits come from BAR's own `gamedata/movedefs.lua`:
- tanks climb up to 27°, bots up to 54°, and both ford water up to 20 e deep;
- hovercraft climb to 33° and cross water;
- all-terrain units (spiders) and air ignore slope.

Units are elmos (e). **Ring-fit metres** squeeze the whole 12,288 e map to 4 km, so it lies over the 2 km ring round Firebase Anvil: 1 e = 0.326 m. Slopes and grades do not change with the scale. Tags: **M** = MEASURED by the script, **E** = ESTIMATED (with a confidence). Raw output: `ms3_crimson_bay_v1.1a.json`.

**Confirmed by Costa (13 Dec 19:21Z, from his own play; tagged CONFIRMED below):** the south-west corner **is a fort**, and there is **something like a dockyard in the middle** of the map. Both are built set pieces, not natural ground. The heightmap numbers here were measured, so they do not change.

## 1. What the map is

A C-shaped mainland wraps a deep bay, with a long island on each side. The mainland is cut by two rugged highlands: a **central massif** in the north half and a bigger **southern highland** in the south-east. Each is a stack of terraces. A sloping skirt that only bots can climb leads up to tank-drivable shelves at about 290-360 e. Small summit caps sit on top at the map's 652 e ceiling. A smaller massif stands in the north-west, and a cliff-ringed hill tops each island.
- **Built shapes:** a walled fort in the south-west corner (CONFIRMED by Costa 19:21Z; outline from the heightmap, M), and a dockyard-like set piece in the middle (CONFIRMED by Costa; we read it as the three pairs of piers that stick out into the bay, E high).
- **How the fight moves:** at ground level, round the massifs and along the bay shore. The high ground is a separate layer, reached by a handful of narrow tank ramps and many bot-only scrambles.

![own sketch](sketch3_crimson_bay_v1.1a.png)

*Own sketch drawn by the script from the heightmap. Sand: tank ground (<27°); tan: bots only (27-54°); brown: cliff (≥54°); blue: water (dark = deeper than 20 e). Dotted lines: terrace edges at 293, 363 and 583 e. Green rings: tank ways up, sized by width. Triangles: hill tops (orange = bot-only access).*

| Ground (M) | Value |
|---|---|
| Height range in the data | -84 to 652 e (ring-fit relief ~240 m) |
| Dry land / deep water (over 20 e) | 60.7% / 36.7% of the map |
| Dry land a tank can drive (slope <27°) | 80.9% |
| Dry land only bots can climb (27-54°) | 16.1% |
| Cliff, no ground unit (≥54°) | 2.9% |
| Dry land a tank can actually reach from the main ground | 70.6% |
| Dry land a bot can reach | 96.2% |

The gap between "tank can drive" (80.9%) and "tank can reach" (70.6%) is about **10% of the land**: flat tank ground on plateau shelves that has no tank ramp to it (M). For bots almost everything is reachable (96%).

## 2. Raised positions

How the plateaus were found:
- The script scans contour levels every 10 e and keeps the levels where the edge is steepest: 293 e (87% of its edge is ≥27°), 363 e (88%) and 583 e (87%) (M).
- Every enclosed area above a level that is larger than 0.4% of the map counts as a plateau.
- "Rise" is the plateau's median top height minus the median land 150-450 e outside it.
- The hill tops are local maxima within 400 e that rise at least 60 e over the 10th-percentile ground within 1,200 e.
- Sight is terrain-only, from a 5 e eye height (~1.7 m ring-fit), over 36 directions.

| Position (centre, e) | Height above floor | Area | How you get up | Overlooks | Exposure / counter-route |
|---|---|---|---|---|---|
| Southern highland, 293 e shelf (7,580, 10,670) | 331 e (~108 m) M | 5.7% of map M | 5 tank ramps, 58-204 e wide, 17.6-21.7°; 43 bot-only scrambles M | The south coast and the eastern road | Bots can climb anywhere on 60% of its edge (M). A tank holding it has to watch 5 ramps. |
| Central massif, 293 e shelf (6,880, 5,220) | 293 e (~95 m) M | 2.3% M | 5 tank ramps, 58-261 e wide, 17.1-23.7°; 32 bot scrambles M | The coastal corridor and the pass (MAPSTUDY-2 lanes R1/R2) | Same picture: 65% of its edge is bot-climbable (M) |
| North-west massif (4,575, 3,380) | 243 e (~79 m) M | 0.5% M | 1 tank ramp, 115 e (~37 m) wide, 23° (near the 27° limit); 17 bot scrambles M | The north mainland; its summit T5 sees a median of 4,704 e (~1.5 km ring-fit) with 65% of directions open M | Most exposed top on the map; a one-ramp dead end for tanks |
| West island hill (1,640, 6,650) | 298 e (~97 m) M | 0.7% M | **No tank way**; 13 bot scrambles M | The west bay and island | A bot-only fortress; tanks must shell it from below |
| South-east corner highland (11,670, 11,200) | 376 e (~122 m) M | 2.0% M | **No tank way** at 293 e (the one 57 e ramp at 363 e only links two of its own shelves); 21 bot scrambles M | The east sea | Bot / air only |
| Summit caps at 583 e (three, around (7,480, 9,920), (7,630, 11,170), (11,890, 11,570)) | 160-238 e (~52-77 m) above their shelf M | 0.5-0.7% each M | 0-2 tank ramps, 58-79 e, 22-23°; 7-18 bot scrambles M | Their own highland; flat tops hide the lowland from their centre (median sight 160-420 e M) | You have to walk to the rim to see down, and the rim is exposed |
| Walled fort, south-west (≈3,230, 12,190) | 105-198 e ridges M (height); a fort, CONFIRMED by Costa 19:21Z | small | Bot only (ridge sides ≥27°) M | The south-west shore | A built set piece, not natural (CONFIRMED) |

- **No hill top is tank-reachable at its highest point (M: all 10 tops test "bot only").** Tanks reach the shelves; the last 100-250 e to a summit is bot or air ground.
- **Top heights:** summits reach 652 e; the highest rises over the local floor are 422-524 e (~137-170 m ring-fit) (M).

## 3. Go under and go through

A BAR map is one height value per point, so **there are no tunnels, caves, arches or bridges** (M: the format cannot hold an overhang). The only "go through" features are:
- **Notches through the massifs:** the pass over the central massif has a 115 e (~38 m) narrowest point (MAPSTUDY-2 lane R2, M). Every vehicle fits.
- **The shallow ford bands along the shore** (water 0-20 e deep, M): every land unit wades through.
- **The pier pairs in the bay**, the mid-map dockyard (CONFIRMED as "almost like a dockyard" by Costa 19:21Z; the pier reading is E, high): raised strips that run out into deep water. Tanks can drive out onto them, but they lead nowhere.

## 4. Barriers you cannot cross

| Barrier (M) | Length (extent) | Drop across it | Blocks | Gaps |
|---|---|---|---|---|
| North-west coast cliff, centred (2,830, 2,240) | 5,617 e (~1.83 km) | 144 e (~47 m) | Every ground unit; sight from the beach | None along it; go round the ends |
| Cliff bands round the central massif and highland (the next 19 bands longer than 500 e) | 977-2,145 e each (~320-700 m) | 77-126 e | Every ground unit | Each band breaks between scrambles and ramps (section 5) |
| Tank walls (≥27°, so bots pass): longest is the southern highland skirt | 6,446 e (~2.1 km) | 50 e median | Tanks and hover only | 5 tank ramps; bots cross almost anywhere |
| All bands ≥54° (cliff) | 106 bands; 20 are longer than 500 e; total extent ~43,000 e | — | All ground units | — |
| Deep water (the bay and the outer sea) | 36.7% of the map | over 20 e deep | Tanks and bots (amphibious units and hover cross) | Shore fords |

**Spacing between ways up, round each plateau edge (M):**
- **Central massif:** one tank ramp per 1,622 e of edge (~530 m). The two longest stretches with no tank ramp are 3,289 e and 2,753 e (~1.07 km and ~0.9 km). Bot scrambles average one per ~250 e.
- **Southern highland:** one tank ramp per 2,301 e of edge (~750 m). The longest stretches without one are 5,704 e and 2,781 e (~1.86 km and ~0.9 km).
- **So the rule of thumb for this map:** tank ramps every 0.5-0.75 km of plateau edge, clustered so that one side of each massif has none for about 1-2 km. Bot ways come about every 80 m (ring-fit).

## 5. How the barriers carve routes

Route graph (ground level from MAPSTUDY-2's measured tank lanes; the high-ground links measured here):

```
 NORTH MAINLAND ──R1 coast corridor (358 e narrowest, ~116 m; flat)───────── SOUTH MAINLAND
      │   └──R2 pass over the massif (115 e notch, ~38 m; climbs)────────┘
      │   └──R3-R5 east loops (96-608 e pinches; 9-10 km long)────────────┘
      │
  [Central massif shelf 293-363 e] ← 5 tank ramps (58-261 e, 17-24°), 32 bot scrambles
  [Southern highland shelf]        ← 5 tank ramps (58-204 e, 18-22°), 43 bot scrambles
  [NW massif]                      ← 1 tank ramp (115 e, 23°), 17 bot scrambles  (dead end)
  [West island hill, SE corner]    ← bots / air only
```

- **Loops:** three ground routes north-south of very unequal length (5.0, 5.7 and about 10 km of elmos; MAPSTUDY-2, M). Each highland is a loop node of its own: up one ramp, across the shelf, down another.
- **Chokes:** the R2 notch (115 e) and the eastern pinches (96-160 e). Every tank ramp is a choke by nature (median 79 e wide, ~26 m ring-fit) (M).
- **Foot vs vehicle:** bots treat the highlands as open ground (a crossing every ~250 e). Tanks get a few ramps.

## 6. Layers

- **Main levels (M):** the lowland (median about 90-160 e), the shelf (about 290-380 e) and the summit caps (above 583 e).
- **Share of fight ground with two or more levels:**
  - Method: blocks of 256 e that are at least 30% tank ground. A block counts if its tank ground spans at least 40 e of height (5th to 95th percentile) and at least 3% of it is steep (≥27°).
  - Result: **25% of fight blocks have two or more levels; 9% have three or more (a spread of 100 e or more)** (M). This is the highest of the three BAR maps.

## 7. Wrecks and props as obstacles

- **No rocks or wrecks are placed.** The feature list in the .smf holds only 5 geothermal vents (M).
- **Trees:** 1,444 trees on land in tight copses (MAPSTUDY-2: Clark-Evans R 0.34, median copse 14 trees, typical gap 37 e). Each tree blocks a single 16 e square and is 30 e tall in its feature file (M, read as text).
- **Conclusion:** on this map **the terrain alone shapes the routes**. Props are cover and sight-breakers, not route-shapers.
- **Terrain types:** "Concrete" ground moves units 1.25x faster (`mapinfo.lua`, M), so the roads and piers are fast strips.

## 8. What to take for the 2 km ring round Firebase Anvil

Metres are our real metres. Our rules apply: no invisible walls; nothing immune to damage; wrecks can be entered crouching; vehicle narrows at least 28 m; landmarks and the height map stay as they are in pass 1. So these are props and rock masses placed on today's ground.

1. **Terrace skirts that infantry can climb and vehicles can't.** Crimson's plateaus are 60-65% "bots only" at the edge, with a scramble every ~80 m. Our version: rock-rubble skirts 4-8 m high round 2-3 raised spots in the ring, climbable on foot along most of their length (real collision steps of 0.5-1 m). Vehicles go up only by a ramp.
2. **Few vehicle ramps, clustered.** Use 2-3 vehicle ramps per raised spot, each at least 28 m wide, at 15-20° (Crimson's tank ramps: median 26 m ring-fit, 17-24°). Leave one side of each spot rampless for 300-600 m (Crimson: 0.9-1.9 km of edge without a ramp, at ring-fit).
3. **One dead-end lookout.** Like the north-west massif (one 23° ramp, 65% open views), give one rocky knoll a single vehicle ramp and the widest views. It is strong but has a single way out.
4. **One infantry-only hill.** Like the west island hill (0 tank ways), make one rock mass that only infantry can climb (no ramp). Vehicles must shoot it from below or go round.
5. **A long, unbroken cliff line as a sight wall.** Crimson's longest cliff is ~1.8 km (ring-fit) with no gap. A 300-500 m rock wall in the ring (real rock, damageable cover, no invisible edge) splits the lowland and forces the long way round.
6. **Fast strips.** Crimson's concrete roads move units 1.25x faster. Our compacted tracks between landmarks can be the quick, exposed way, against the slow rough ground under cover.
7. **Two layers on about a quarter of the fight ground.** Aim for 20-25% of the ring's fight area to have a second level within 80 m (Crimson: 25%).
8. **Built set pieces as named places** (CONFIRMED on Crimson by Costa: the SW fort and the mid-map dockyard are what he remembers). Give the ring one walled outpost in a corner of one pocket (a defensible compound with 2-3 gaps, walls 3-5 m, shootable and climbable where it looks climbable) and one industrial yard in the middle ground: raised work platforms or loading strips 2-4 m up that vehicles can drive onto but that lead nowhere. Both are callout names and both are props and wrecks on today's ground (no height change).

## 9. Sources

- **Map data:** `crimson_bay_v1.1a` `.smf` + `mapinfo.lua` from `bar_maps_extracted.tar.gz` (Claude1's extract; untrusted; Lua not run). BAR map list: https://www.beyondallreason.info/maps
- **Movement limits:** BAR `gamedata/movedefs.lua` (`SLOPE.MINIMUM = 27` for tanks, `SLOPE.DIFFICULT = 54` for bots, `DEPTH.MAX_SHALLOW = 20`, hover `SLOPE.MODERATE = 33`): https://raw.githubusercontent.com/beyond-all-reason/Beyond-All-Reason/master/gamedata/movedefs.lua (fetched 13 Dec 2026).
- **Engine units:** https://beyond-all-reason.github.io/spring/articles/units-of-measurement (no official metre; ring-fit is our choice).
- **Lanes, sightlines and tree scatter:** MAPSTUDY-2 sheet `../study/MAPSTUDY2_BAR_crimson_bay_v1.1a.md` (M there).
- **Script and raw numbers:** `ms3_bar_measure.py` and `ms3_crimson_bay_v1.1a.json` beside this file.

**Confidence notes:**
- Every table value is M from the data.
- The way-up count depends on two thresholds: a way must be at least 48 e wide (a 3-square tank) and below 27° just under the edge. Narrower or steeper ways are counted as bot scrambles. A ±10% change in the thresholds moves counts by about one ramp per plateau (E, medium).
- "Fort" is CONFIRMED by Costa (13 Dec 19:21Z). "Pier" is a shape reading from the sketch (E, high); Costa calls the middle structure "almost like a dockyard".
- Sight ignores trees.
- Metres depend on the ring-fit scale.
