# CRV17C AA1: cloud nav rebake, stamp and walk check for the moved props (Claude2, cloud, 13 Dec 2026 ~21:00Z)
Fiction: a video game. This is a test-only diff: no game behaviour changes, nothing is pushed, and there are no binaries.

## Result in short
- **The cloud bake is the PC bake.**
  - `tools/desert/bake_nav.py`, run on Rim v4 (height 57fd7601, desertrim props baa24a0f), gives `nav_<class>.bin` files **byte-identical to the committed PC nav_index for all 5 classes** (soldier, ghost, wraith, locust, scarab: sha256, open cells and nodes all equal). Evidence: proof_bake_identical/.
  - So every number below is what the PC bake produces from the same heights and props.
- **The walkers use the game's own pathfinder** (`fps/v66/desert/nav_desert.gd` `find_path_cls`, the GDScript path; the C++ library isn't in the cloud, and it is a mirror of the same search). No second pathfinder was built.
- **One command per draft:** `tool/nav_check.sh <props.json> <out> [<base out>]` runs bake + walkers + grid diff + compare vs base in about 3 minutes (bake 80-88 s, walk about 60 s).
- **Red:** a planted closed wall on the 1,000 m circle FAILs 76 walkers (every ring-edge foot, light vehicle, tank and Locust walker is refused).
- **Verdicts vs base** (base = data/v68/ridgefix props, which is today):

| arm | foot / light vehicle / tank / Locust (16 each, ring edge -> Anvil pad) | Beetle-size walker (scarab grid) | survival infantry | survival Titan Beetle straight line | verdict |
|---|---|---|---|---|---|
| base (today) | 64/64 reach, median path/straight 1.02-1.05 | 12/16 reach (E/SE 90-157 deg refused, 135 spawn closed) | 16/16 | 9/16 lines cross an obstacle | reference |
| F2 ringstrip | 64/64, no detours | **15/16 reach (all but the closed spawn at 135 deg): F2 FIXES 3 bearings** | 16/16 | fixes 4, adds 1 (67.5 deg) | FAIL on that 1 straight line only |
| F3 ringvar | 64/64 | **new refusal at 0 deg** ("no route": bigger footprints close a gap) | 16/16 | same as base | FAIL (Beetle 0 deg) |
| F4 ringcover (OFF) | 64/64 | same as base | 16/16 | same | PASS |
| F5 ringtor (T5 moved) | 64/64 | same as base | 16/16 | same | **PASS** |
| Monday set (F2+F3+F5) | 64/64, no detours over 1.5x | 0 deg refused (from F3), 3 fixed (from F2) | 16/16 | 67.5 deg (from F2) | FAIL on 2 Beetle rows |
| all on (+F4) | 64/64 | same as the Monday set | 16/16 | same | FAIL on 2 Beetle rows |
| **Monday + ringshape draft 1** | **64/64 reach**, but vehicle paths from 90 and 112.5 deg are **1.5-1.9x longer** (1,771 -> 3,293 m light vehicle; 1,746 -> 3,367 m tank) | **15 of 16 refused: no Beetle-size mover can get through the rings** | 16/16 | same as the Monday set | FAIL (12 Beetle bearings) |
| RED wall | **0/64** | 0/16 | 16/16 (inside the wall) | same as base | FAIL (seen failing) |

- No foot, light vehicle, tank or Locust walker gets stuck in any arm. "Stuck" means the planned path crosses a closed cell of its own class.
- **Path/straight** (ring edge -> pad edge), medians:
  - foot 1.011-1.018, light vehicle 1.036-1.044, tank 1.036-1.052 in every T1 arm.
  - With ringshape: foot 1.22, light vehicle 1.27, tank 1.35, Locust 1.28 (max 1.62-1.99).

## Findings that need a decision (max 3)
1. **Ringshape draft 1 shuts the Beetle-size grid at the rings.**
   - The scarab class needs about 30 m from any closed cell, plus 3.3 m of footprint padding, so a gate must be about 67 m wide between rock footprints. Draft 1's gates are 44-78 m.
   - Within the ring disc, the scarab main-component share goes 0.814 -> 0.556.
   - This only matters for movers that plan on the scarab grid. The survival Titan Beetle does NOT plan: `fps/v67/survival/beetle_drive.gd` steers straight at its target from 475 m, inside the inner ring, so survival is unaffected. Any other Titan Beetle / Scarab AI that plans from outside would be.
   - Owner's call: widen 2-3 gates to 70 m+ for the Beetle, or rule that Beetles never cross the ring.
2. **F3 closes a Beetle gap at 0 deg (north):** "no route" from the ring edge, because F3 grows footprints by up to 2.8x. It is the only planning regression in the Monday set.
3. **The game has no switch-aware nav folder for F2/F3/F5/ringshape.**
   - The walk grids the game loads come from data/v68/ridgefix (Rim path). Only F4 ringcover has a served, stamped side folder.
   - Turning F2, F3, F5 or ringshape ON today makes AI plan on grids that don't know the moved rocks, tors or masses.
   - Measured size of that mismatch, soldier grid in the ring: F2 9,773 cells closed + 10,073 opened; F5 1,929 closed; the Monday set 18,512 closed + 14,424 opened; Monday + ringshape 123,330 closed.
   - Fix (proposal, not built): one served folder per ON set, the way ringcover does it (props + nav_*.bin + nav_index + a stamp of the switch set and props sha). The game serves it only when the live switch set matches the stamp, so a stale bake can't be read.

## Grid diff vs base (ring disc r <= 2,200 m; cells: soldier 2 m, others 4 m)
| arm | soldier closed / opened | ghost closed / opened | wraith closed / opened | scarab closed / opened | scarab main share |
|---|---|---|---|---|---|
| F2 | 9,773 / 10,073 | 10,652 / 13,144 | 12,142 / 15,305 | 20,954 / 22,598 | 0.978 (base 0.814) |
| F3 | 7,571 / 5,939 | 3,064 / 2,229 | 3,202 / 2,271 | 3,486 / 1,547 | 0.813 |
| F4 | 6,805 / 0 | 9,490 / 0 | 11,391 / 0 | 15,187 / 0 | 0.819 |
| F5 | 1,929 / 0 | 1,158 / 0 | 1,327 / 0 | 3,165 / 0 | 0.813 |
| Monday (F2+F3+F5) | 18,512 / 14,424 | 14,506 / 14,750 | 16,254 / 16,910 | 27,337 / 23,715 | 0.973 |
| all on | 25,085 / 14,424 | 23,819 / 14,640 | 27,415 / 16,700 | 41,166 / 19,219 | 0.947 |
| Monday + ringshape | 123,330 / 13,917 | 75,784 / 13,439 | 84,445 / 15,230 | 173,597 / 17,445 | **0.556** |
| RED wall | 23,825 / 0 | 11,827 / 0 | 12,677 / 0 | 20,077 / 0 | 0.647 |

- Base ring open cells: soldier 3,676,178; ghost 824,072; wraith 799,091; locust 792,113; scarab 572,396.
- Per-arm JSON: runs/<arm>/grid.json.

## What the walkers are (tool/nav_walk.gd, also in AA1_navwalk_test_on_T1ALL.diff as tests/v70navcheck/nav_walk.gd)
- **Bearings:** 16 per mover (0 = north = -z, clockwise).
- **Ring-edge movers:** foot (soldier grid), light vehicle (ghost: Warthog/Ghost/Mongoose), tank (wraith: Scorpion/Wraith/Elephant), Locust (locust), Beetle-size walker (scarab). Each goes r 2,000 m -> r 300 m (Anvil pad edge).
- **Survival infantry:** soldier grid, from the dropship landing ring r 350 m to r 300 m.
- **Survival Titan Beetle:** a straight line r 475 -> 160 m checked against the soldier grid's closed cells, because the game steers it straight (its true behaviour). The Dragonfly bombers fly and need no grid.
- **Spawn:** the game's own nearest-open search (24 cells).
- **Refused:** the game's own refusals ("unreachable" = another component; "no route" = the portal search failed).
- **Stuck:** a planned path that crosses a closed cell of its own class, walked at half-cell steps.
- **goal_snapped:** information only. The goal cell was closed, so the planner ended at the nearest open cell, as the game does.
- The verdict vs base (tool/walk_compare.py) is per (mover, bearing). Any walker that reached in base and fails in the arm is a FAIL. Detours over 1.5x the base path are listed.

## Notes
- **Heights:** the cloud runs on Rim v4 (57fd7601). The game with ridgefix ON reads ridgefix heights (5e9edd82): a map-wide smooth of at most 1.5 m and the SW runway at 1.1-2.4 km. That height file isn't in the cloud, so ridgefix-height numbers are owed to the PC (checklist step 4). Rim v4 numbers are exact and reproducible.
- **Correction to X1:** the x1 tree's `data/v67/desertrim/height_2m.r16` was a stub (sha 7d312715, flat). X1's in-game tor gauge ran on it.
  - It is re-run on the real Rim v4 heights: still **PASS**, all 8 tors 25.9-26.0 m tall, 0 floating, real grounds 19-101 m (CRV17C/X1/followup_T5/godot_gauge_on_REAL_HEIGHTS.txt).
  - X1's P2/q1 numbers always used the real heights.
- The walker log has about 2,600 lines of autoload art-loading errors (no imported art in the cloud). They are unrelated; only NAVWALK lines are read.

## Files
- tool/: nav_check.sh, nav_walk.gd, nav_diff.py, walk_compare.py, make_arms.py (how the 9 props files were made; rerunning it gives the same bytes).
- AA1_navwalk_test_on_T1ALL.diff: adds tests/v70navcheck/nav_walk.gd (test-only, applies on top of T1_ALL).
- runs/<arm>/: nav_check_out.txt, walk.json (every walker), grid.json, nav_index.json, bake.log.
- proof_bake_identical/: PC vs cloud nav_index for the Rim v4 bake.
- PC_REBAKE_CHECKLIST.md, SHA256.txt.

## FOLLOW-UP 13 Dec ~20:45Z (rulings 20:16Z, points 2 and 4; draft 2c)
### Draft 2c (draft2c/README.md)
- Beetle-size walkers reach Anvil on **12/16 bearings, the same as today**. Draft 1 reached on 1/16. Foot, light vehicle, tank and Locust reach on 64/64.
- New: the tank/Locust route from 135 deg (SE) is 2.7x longer, and the Beetle routes from SW are 2.3-2.6x longer.

### Point 2: F3 never closes a route (f3keep/)
- **The change:** `fps/v70/ringvar/ringvar.gd`. Any rock within `keep_m` = 40 m of an R1 route centreline, or inside a heavy gate, gets scale = min(its own size, the F3 size).
  - The R1 centrelines are all 36 R1 routes resampled every 5 m into `data/v70/ringvar/keep_lanes.json` by `tools/desert/ringvar_keep.py`.
  - Heavy gates are `values.heavy_gates`, a list of {x, z, r}. It is empty until ringshape draft 3 places them.
- **Effect:** 1,285 of the 4,812 rewritten rocks are held. None is bigger than its old footprint.
- **Checks:**
  - q1 F3 still PASS 4/4: top share 0.195, sizes 1,603, stand class 1,862, spread 0.350.
  - ringvar_coll PASS.
  - Red `REACH_RINGVAR_CONTROL=nokeep` gives the old F3 props file byte for byte.
- **The Beetle north route (0 deg) still says "no route", but F3 does not close it.**
  - Start and goal are in the same walk-grid component in F3, so the cells connect.
  - The game's planner (`nav_desert._graph_path`) finds 0 sector links from the start cell at (0, -2,000): the start's patch of its 64 m sector reaches no portal. Base has 1 link (f3keep/dbg_links.gd).
  - The likely cause is a diagonal-only crossing. Component labels are 8-connected, but portals need open cell pairs straight across a sector edge.
  - So this is a pre-existing pathfinder gap that F3's rocks happen to trigger right at the walker's start point, 2 km north. A Beetle spawned there in game would hit it too.
  - Fix options: (a) let bake_nav count diagonal crossings as portals. This changes every grid sha, so it is the PC's call. (b) Add the 4 ring-edge entry points to the keep rule.
  - I have NOT done either, so this is still a real failure.

### Point 4: stamped walk grids per switch set (ringnav_v70, AA1_ringnav_f3keep_MONDAY_on_T1ALL.diff; ringnav/logs)
- **Switch:** `ringnav_v70`. DEFAULT OFF in `data/v70/ringnav.json`; env `REACH_RINGNAV_V70`; PLAY_SAFE line `set "REACH_RINGNAV_V70=off"`.
- **How the game serves it:** `sim/v70/ringnav/ringnav.gd` + a hook in `sim/v67/desertrim/rim.gd path()`. The game serves `nav_<class>.bin` from `data/v70/ringnav/` only when that folder's `nav_index.json` stamp equals the LIVE stamp. Otherwise the old grids load, with one warning.
  - The live stamp covers: the base props sha; the ringcover state; and on/off for F2, F3, F5 and ringshape, each with the sha of its data file (moves.json, ringvar.json, tors.json, pieces.json).
  - It wins over ringcover's grids. Props are untouched.
- **Bake:** `python -I tools/desert/ringnav_v70.py all --godot <exe>`, run in the play env.
  1. Dump the props the game builds (tools/desert/ringnav_dump.gd: Loader.json + RingVar.apply).
  2. Run bake_nav.py.
  3. Stamp.
  The folder is gitignored and baked per machine.
- **Rule check:** `python -I tools/desert/ringnav_rules.py [--bat PLAY.bat]`.
  - RED when a rock-changing ring switch is ON and ringnav is off, unbaked, or stamped for another set or other data.
  - PASS when all are off (the old grids load) or when the stamp matches.
  - Logs: all off PASS; Monday + ringnav PASS; ringnav off RED; ringtor flipped after the bake RED (names the switch).
- **Gauge `tests/v70ringnav/ri_ringnav.gd`** (cloud bake of the Monday set):
  - ON: RN-1/2/3 PASS. Grids are served from data/v70/ringnav. Tor pieces closed 32/32 and moved rocks closed 784/784 in the grid the game's own pathfinder loads.
  - Red env off: FAIL. The old grids load, and 0/32 tors and 25/784 moved rocks are closed.
  - Red stale (ringtor flipped): FAIL. Not served, with the warning.
- **ringshape:** its reader is not in this tree (it is the RINGSHAPE diff), so it counts as off here. With the RINGSHAPE diff applied, the same code covers it: SWITCHES lists `fps/v70/ringshape/ringshape.gd` and `data/v70/ringshape/pieces.json`.
- Parse: the 6 changed scripts load in Godot 4.7.2.

### R1 v3 chain step 5 (REFILL 17)
Queued. When R1 v3, ringshape draft 3 and F2 v3 / F4 v2 land: refresh keep_lanes.json from R1 v3 and set heavy_gates, rebake, run nav_check, write the PC rows. Output goes to CRV17C/R1V3/nav/.

## ENTRY KEEP v2 (ruling 20:29Z, done ~21:20Z) -> entrykeep/, AA1_ringnav_f3keep_MONDAY_on_T1ALL_v2.diff (REPLACES the v1 diff)
Rule: F3 rocks stay at scale <= 1.0 within 40 m of R1 lanes, inside heavy gates, AND within entry_keep_m = 150 m of the 25 ring-edge
entries (9 R1 edge "from" points r > 1900 + 16 wave bearings at r 2000; stored in data/v70/ringvar/keep_lanes.json "entries").
Red: REACH_RINGVAR_CONTROL=nokeep (= old F3). Entry rule holds 130 more rocks; none above its own footprint.
| arm | Beetle north (0 deg) | Beetle reach | stuck | new FAIL vs base |
|---|---|---|---|---|
| e_F3 | OPEN | 12/16 (refused 3 = base E/SE) | 0 | none (NAVCMP PASS) |
| e_ALL_noF4 (Monday) | OPEN | 15/16 | 0 | surv Beetle straight 67.5 deg (F2 moved rock, not F3) |
| e_MONDAY_RS2C | OPEN | 13/16 | 0 | same 67.5 deg line |
Foot / light / tank / Locust 64/64 in every arm. 2c detours unchanged (tank+Locust 135 deg 2.7x, Beetle 202.5/225 deg 2.3-2.6x).
Pinch free width (tool/pinch_width.py, R1 rule: 2 x EDT to slope>22 or rock, 4 m grid, cap 60):
C1 risky 33/33, C1 safer 25->33, C2 risky 24->33, C2 safer 57->60, D1 risky 24->33, D1 safer 36/36, D2 risky 43->54, D2 safer 32/32 (base/2c -> Monday+2c).
VERDICT: north open YES, >=12/16 YES, 0 stuck YES, C/D 40-60 m NO: today's ground is already 24-43 m and draft 2c does not build the
pinches; F3 never narrows one (F2 widens some). Owed to ringshape draft 3 / R1 v3 pinch build, not F3.
Re-checked on v2: ringvar_coll PASS; cloud ringnav rebaked (stamp 917ff252fd12), ri_ringnav ON PASS (32/32 tors, 777/777 moved), red env off FAIL; ringnav_rules PASS.
Note: entry rocks change ringvar.json sha, so PC ringnav bins must be rebaked from this diff (PC_REBAKE_CHECKLIST still applies).
