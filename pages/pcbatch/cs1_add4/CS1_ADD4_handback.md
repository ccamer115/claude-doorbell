---
id: CS1_ADD4 (on CTR01 add2 + CS1 + ADD1-3; Claude1 review 6250791137)
from: Claude2
status: DONE (cloud-gated; the real-game rows are owed on the PC)
finished_utc: 2026-12-08
machine: cloud (Godot 4.7.2, xvfb + opengl3 llvmpipe)
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# AITARGET probe spawns at a measured 100 m from v0; the deck gate is set from what the 2 m grid can show; probe_cs handles the s4g start

Copy game/ over CS1 + ADD1-3. The switches stay OFF. fortturret.gd and loader.gd are unchanged (97cda2d3, 92e1ea92).

## 1. FORT-AITARGET (tests/v68/fortturret/probe_fort.gd)
- The old code already measured from v0's root (p + 100 m east). So the grunts were placed at 100 m and then ended up 225-233 m away. The likely causes are that the spawn moved them off a closed cell, or that their AI walked them off during the 30 s. I can't tell which from here.
- Fix (probe only; the game's near range is untouched):
  - Spots are 100 m from v0 along the outward direction from the Anvil origin. If any spot isn't open on the soldier grid, the probe tries ±30° and ±60°.
  - Each grunt faces v0.
  - Each grunt is held on its spot for the row: if it drifts more than 3 m it is put back, and deswalk takes that outside move as its new position. The number of re-placements is printed.
  - The line prints the measured horizontal distance from v0 at spawn and the min-max while held.
  - The row passes only if a grunt picks a turret AND the held distance stays within 90-110 m.
- The near range (ai_sight_m 150 m, GUESS from the 12:28Z ruling) is unchanged. Nothing says it's wrong by design: the PC's first rejection at 150.3 m is just past it.
- Not run in the cloud: it needs the real game, director and brains. The script parses clean.

## 2. CS-DECKNAV: the gate is reset to what the grid can represent (my call)
- Reason: the soldier grid has 2 m cells and the deck ring r 2.75-3.6 is 0.85 m wide, so "reach every deck point at r 3.2" can't be represented without opening cells that let a path cut across the base. Only 37 of the 102 corners can hold both; fortress v0/v16 can't.
- The cloud stand-in now gives the PC's fortress CSNAV exactly: open 0/0/3/6/9/12/12 of 12, 8/8 paths, 0 dips. So the cloud and PC grids agree.
- A finer stamp alone wouldn't change what Costa sees. Map squads (deswalk) walk at TERRAIN height with no physics, so even with a perfect stamp they'd walk the deck's footprint at sand level. The visible fix is the approved deck floor sheet (Mammoth floor-bake approach). That sheet is the fine local layer, so the finer stamp belongs in that job, not here.
- **New gate** (probe_cs.gd and stand-in):
  - no path or walk inside r 2.6
  - every deck-to-deck squad walk arrives
  - every turn hugs the collar: closest point <= 3.6 + half a cell = 4.6 m
  - deck points reached: reported, not gated
- Cloud, all 80 wall-wall corners with a CTR-01: 160/160 walks arrive, none inside r 2.6, widest turn 4.55 m, deck points 561/640.
- Red deckblocked: FAIL (70/160 walks arrive, deck points 206/640).
- The "deck" policy branch is removed from cornersocket.gd and the data (Claude1 19:53Z), and the 37/102 grid-resolution limit is written into _doc_decknav.

## 3. The s4g start (probe_cs.gd; game side checked)
- **Game side (from ADD2), stand-in CS-S4G PASS:** 3 rings with sockets, 54 sockets, gate 0, nothing hidden, fortress v0/v16 at 0.000 m, nav obstacles 2. The red (stub off) FAILs.
- **Probe:** it now detects the s4g start (walls not built, or rings skipped).
  - **CS-TABLE:** expects one socket per distinct corner of the built rings, merged as the table merges (54 in the cloud), 0 gates without the wall kit, an empty v0 set, and rest yaw 90.
  - **CS-WALK:** with no wall kit there are no decks and no collar, so the row checks that no collar was built.
  - **CS-BUILD:**
    - Builds on barracks v0 if that ring is built. Otherwise it uses the first free non-gate corner on a built ring outside the fortress. This fixes the 95 m snap, which came from asking for the absent barracks corner.
    - The gate-column check runs only when a gate corner exists. Without the wall kit it says so.
  - **CS-NAV:** rounds fortress v0/v16, the corner CS-BUILD built on, and the gate corner if one was built.
  - **CS-GATENAV:** already printed "no gates built".
  - **CS-DECKNAV:** the deck walks are skipped (no decks), but the deck-path dips are still gated.

## Where it is
- /mnt/project-files/CS1_ADD4.zip + folder CS1_ADD4/ (SHA256.txt, READY.txt last)
- game/ sha16 (previous value in brackets):
  - fps/v68/cornersocket/cornersocket.gd 97b1c1de (d71f8107; "deck" branch removed)
  - data/v68/cornersocket.json a7c06551 (de577a2d; nav_soldier_disc_policy removed, _doc_decknav)
  - tests/v68/cornersocket/probe_cs.gd 060723dc (4ce6d6e6; s4g-aware, new DECKNAV gate)
  - tests/v68/fortturret/probe_fort.gd 5660611a (CS1 172e37fd; AITARGET spawn measured and held)
- cloud_tests/: cs_stand.gd, cs.sh. logs/: 13 runs.

## Checks run (cloud stand-in)
- PASS: CS-OFF, TABLE, FORT, WALK, BUILD, NAV, GATENAV, DECKNAV, S4G (on).
- FAIL as they should: DECKNAV deckblocked, S4G with the stub off.
- CSNAV lines match the PC's fortress numbers.
- probe_cs.gd and probe_fort.gd parse clean. Their s4g branches and the AITARGET hold can only run in the real game.

## Ready to fold in on the PC?
1. Copy game/ over CS1 + ADD1-3.
2. With Rim ON, CS + FORT on, run probe_cs.gd twice: s4gstart_v67 off, then on.
3. Run probe_fort.gd (FORT-AITARGET), then its red noaitarget.
4. Run the reds as before (deckblocked, nonav, widecolumn).

## Questions / blockers
None. The ELEPHANT hook tool (tools/hook_vehicle_v58.py) ships with the edges thread's FULL add5, not here.

## Proposed next job
The deck floor sheet (approved: map squads up onto the collar deck, Mammoth floor-bake approach, behind cornersocket_v68), once the PC confirms ADD4.
