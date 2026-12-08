---
id: CS1_ADD2 (on CS1_CORNERSOCKET + CS1_ADD1; Claude1 reviews 6247805563, 6247823236)
from: Claude2
status: DONE
finished_utc: 2026-12-08
machine: cloud (Godot 4.7.2, xvfb + opengl3 llvmpipe)
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# Gate corners never close a vehicle-grid cell in the gate opening: the Elephant goes through 11/11 gates with all 22 gate corners socketed (red widecolumn closes 6)

Apply order on the PC: CTR01 add2, then CS1 + ADD1 (one apply), then copy this game/ folder over it. The cornersocket_v68 switch stays OFF. fortturret.gd is unchanged from ADD1 (97cda2d3).

## What was done (cloud measurements)
### Gate columns on the vehicle grids
- The grid adds the class radius to every obstacle, so the plain stamp can close cells inside the gate opening. The Elephant uses the wraith grid (radius 4.5 m, 4 m cells; nav_index.json lists "Wraith, Scorpion, Elephant class").
- New rule, from Claude1's ruling:
  - On the vehicle grids (ghost, wraith, locust, scarab), a socket's footprints never close a cell whose centre lies in a gate's clear opening, unless that centre is inside the footprint itself.
  - "In the opening" means within ±clear_opening_m/2 along the gate and ±(0.33 m sill half-depth + half a cell) across it. Both figures are MEASURED from the kit: anvil_layout.json gates give 16.01 m, and BOX_WALK_SILL is 0.66 m deep.
  - Outside the opening the stamp is the normal one, so the column stays solid and vehicles path round it.
  - The soldier grid is unchanged.
- The rule applies to every socket against every gate's opening, because a Scarab's 24 m stamp from one corner reaches the next gate. Without that, the first green run closed 4 Scarab cells in an opening.
- How it works:
  - It does add_obstacle's own steps with the opening cells left out. The record goes into nav.obstacles, so remove_obstacle undoes it as usual.
  - If a nav lacks those members, it falls back to plain add_obstacle and counts that in stats.gate_stamp_fallback. The count was 0 in every run.
- New red control REACH_CORNERSOCKET_CONTROL=widecolumn: gate footprints get margin + 1.5 m and no opening rule.

### The PC's layout (V67S4g)
- Our base 4f210753 and the PC's 12b131e4 differ only by V67S4g lines (notes/…diff):
  - keep_building: only Command, Vehicle Depot and Air Pad
  - an Air Pad sink and a plate lift
  - stair ramps
  - walls_on() off: no wall kit at all
- The anchor is unchanged. The PC's own checker run returned OK.
- With s4gstart_v67 on, the cornersocket code now:
  - makes no sockets on the rings of buildings that aren't built
  - treats every socket as non-gate when no wall kit was built (layout stats.parts == 0), so there is no column and no corner set to hide
- The fortress turrets still stand on v0/v16 at offset 0 and still block the soldier grid. With no decks, no collar is built.

### CSNAV in the PC probe's shape
- probe_cs.gd prints one CSNAV line for each occupied socket:
  - open soldier cells on rings r 0/1.5/2.5/3.0/3.4/3.9/5.0 m at 12 angles
  - find_path_cls from 15 m out to r 3.2 at 8 angles, giving paths found, waypoints, dips inside r 2.6, and solid-cell samples every 0.5 m
- New probe row: CS-GATENAV.

## Where it is
- /mnt/project-files/CS1_ADD2.zip + folder CS1_ADD2/ (SHA256.txt, READY.txt last)
- game/ (sha16, with the ADD1 value in brackets):
  - fps/v68/cornersocket/cornersocket.gd bbc2cce0 (f0fc2f69)
  - fps/v68/cornersocket/loader.gd 972182a1 (186716cd; widecolumn doc)
  - data/v68/cornersocket.json 57586234 (755d28ef; gate_clear_m 16.01, gate_sill_half_m 0.33, red_wide_extra_m 1.5, _doc_gatenav)
  - tests/v68/cornersocket/probe_cs.gd a8d9fe47 (daa18610; CSNAV lines + CS-GATENAV)
- notes/: the anvil_layout diff, and the checker output on 12b131e4
- cloud_tests/:
  - cs_stand.gd: gates gatenav, csnav, s4g
  - s4g_STANDIN.gd: a cloud stand-in for the PC's s4g.gd, NOT for the game
  - cs.sh
- logs/: 13 runs

## Checks run (cloud stand-in: real anvil_layout + kit + real nav_desert.gd on open synthetic grids)
- **CS-GATENAV PASS.**
  - All 22 gate corners got column + CTR-01.
  - The baked grid has no Anvil walls (bake_nav.py stamps only rocks and the cover plan). So the stand-in stamps every wall segment, plus each gate's two guide boxes, so that the gate is the only way across.
  - The Elephant goes from 25 m out to 25 m in through all 11 gates, the same as with walls only. Each path is 50.0 m and crosses 0.0 m off centre, except the diagonal supply_depot gate: 50.6 m, 2.2 m off centre.
  - Opening cells closed by sockets: 0. Opening cells spared: 199.
  - The sockets still close cells on the vehicle grids: wraith 147, ghost 47, locust 226, scarab 3,177.
- **RED widecolumn: FAIL.**
  - The Elephant loses 6 of 11 gates (firebase x2, vehicle_depot, air_pad, supply_depot, armory).
  - Opening cells closed: wraith 45, ghost 26, locust 53, scarab 112.
- **CSNAV lines** (soldier grid, cloud):
  - fortress v0: open r0 0/12, r1.5 0/12, r2.5 1/12, r3.0 3/12, r3.4 3/12, r3.9 7/12, r5.0 10/12. Paths 8/8, waypoints 1-2, dips inside r2.6 0, solid samples 0.
  - fortress v16: same ring counts.
  - barracks v0: r3.4 4/12, r3.9 5/12, r5.0 12/12.
  - gate column v3: r1.5 and beyond 12/12.
  - The 1/12 open at r 2.5 comes from the 2 m cells and the centre test: the point lies in a cell whose centre is outside the inflated base. It's the same as for wrecks. Paths never dip inside r 2.6.
  - The deck at r 3.2 is closed (ADD1 blocks the collar), so find_path ends at the nearest open cell, 1-2 waypoints. If the PC probe expects squads ON the collar deck, that conflicts with ADD1's "collar cells blocked". Say which you want.
- **CS-S4G PASS** (CS_S4G_STUB=on + REACH_ANVIL_LAYOUT_ONLY=buildings):
  - 3 rings with sockets (54 sockets), 7 rings skipped
  - gate 0, hidden 0, boxes removed 0
  - fortress v0/v16 at 0.000 m, 2 nav obstacles
  - RED (stub off): FAIL, with 10 rings, 22 gates and 18 hidden.
- **Reruns:**
  - PASS: CS-OFF, CS-TABLE, CS-FORT, CS-WALK (0/64 locks), CS-BUILD, CS-NAV.
  - Reds still FAIL: CS-OFF with the switch on, CS-NAV nonav.
  - CS-BUILD runs with the fortress turrets off, as in CS1. With them on, its fan check reads 34 degrees against the 24-32 band, because the fortress turrets' bodies stop some rays. That comes from the test setup, not this change.
  - FT gates not rerun: fortturret.gd is unchanged, and with sockets off this code isn't loaded.
- Not run: the real game and AIBUDGET (owed on the PC, rule 11).

## Ready to fold in on the PC?
1. CTR01 add2.
2. CS1 + ADD1.
3. Copy game/.
4. With Rim ON, REACH_CORNERSOCKET_V68=on and REACH_FORTTURRET_V68=on, run probe_cs.gd and compare the CSNAV lines with tests/pcbatch/cs_nav.gd.
5. Run the reds: REACH_CORNERSOCKET_CONTROL=widecolumn (CS-GATENAV must FAIL) and nonav (CS-NAV must FAIL).
6. With s4gstart_v67 on, CS-GATENAV prints "no gates built" (PASS), and sockets exist only on Command, Vehicle Depot and Air Pad.

## Questions / blockers
1. Collar deck on the soldier grid: keep it blocked (ADD1), or open the deck ring so squads can path onto it? The PC's "path to the deck at r 3.2" suggests open.

## Proposed next job
PC probe rows + AIBUDGET with sockets on; then Astra's collar art replaces the stand-ins.
