# CORNER-SOCKET: hex-corner turret socket standard CS-1 (APPROVED; updated 9 Dec)
**Update 9 Dec 02:25Z (Costa 02:24Z, via Claude1 ruling 6253097686):** "Yeah let's just block big turrets from taking that corner at all. No turrets honestly".
- **Gate corners are NOT sockets.** Building a turret there is refused for every type: the CTR-01, the kit turret and the MG nest. There is no gate column and no collar.
- **Gate corners keep today's corner set as built,** including the small kit turret that is part of the wall kit (Costa keeps it).
- **Sockets: 80, not 102.** The 22 gate corners are out.
- CS-1 was approved at 17:40Z on 8 Dec with Q2-A and Q3-A. Q1 (the gate column) is dropped.

Claude2, 8 Dec 2026. Job: Claude1 PR #3 review 6242094482 (14:03Z). Costa (14:02Z): "...these turrets, which are not exclusive to the fortress, have to blend well with the models... the corners of the models (hex corners) need to be able to take all the small turret types."
Measured on the V68 fold copy: `data/v66/desert/anvil_layout.json` (102 ring corners, 10 buildings) and `anvil_collision_art.json` (the approved art's own collision boxes), plus the CTR-01 models and pedestal hulls from CTR01_FORT_b. MEASURED = computed from those files. GUESS = marked.

## 1. The standard (sheet 1)
The turret sits **on** the hex corner. The wall ends there get shorter. Moving the turret outward is not used.
- **One socket per hex corner, owned by the grid, not by a building.** All rings that touch a corner share that socket. Its key is the corner's x/z. A corner takes one turret.
- **Mount point:** the base origin of the turret model sits on the corner, at ground level.
- **Rest facing:** pointing outward, away from the built hexes. For example, fortress v0 faces east at yaw 90, the same as CTR01_FORT_b. Where all 3 hexes are built, the turret faces the middle of its widest clear arc.
- **Reserved space** (MEASURED from the kit, see below):
  - **Base disc:** r <= 2.75 m, 0-3.0 m high. Holds the turret base only.
  - **Head swing:** r <= 3.0 m, 3.0-5.0 m high. Nothing else goes here.
  - **Collar ring:** 2.75-3.6 m, 0-2.4 m high. Holds the walk-round deck.
  - **Buildings:** no building geometry within 3.85 m of any corner below 6 m. Above 6 m it is allowed only if the arc check still passes. No current building has anything there.
- **Wall ends:** every wall, walkway and firing-step edge piece stops 2.75 m from the corner.
  - The R4 kit is already built this way. Its 12.5 m CORE ends exactly 2.75 m from each corner. The RETURN+TIP end boxes, the corner post or kit turret, the 2 sockets and the 2 landings fill the last 2.75 m. Call this the "corner set".
  - A turret replaces the corner set. Corners without a turret keep it, so they look exactly as they do today.
- **Sharing (1/2/3 buildings):** each built hex adds its own collar sector (120 deg) and the turret is the same. This is cleanest with no wall between two built hexes (Q2 ★).
  - 1 built hex = outer corner. There are 2 walls at 120 deg.
  - 2 built hexes = inner corner. There are 2 walls at 240 deg.
  - 3 built hexes = inside the base. There are no walls.
- **Firing arc:** computed automatically. Rays are cast every 2 deg at muzzle height (CTR-01: 3.94 m) out to 150 m against every wall and building box. The arc is shown as a fan while placing.
  - Placement is never refused for a small arc, only flagged (Costa: buildable any time).
  - **Line of fire:** the turret never fires through its own walls or buildings. The per-shot ray check already in fortturret stays. Air targets use the same per-shot ray, so a boxed-in corner still works as AA.
- **Gate rule (Costa 9 Dec):** a corner that ends a gate edge is not a socket. It keeps today's corner set, including the small kit turret, and building any turret there is refused. The opening starts 0.995 m from the corner, and the Tortoise has 0.87 m to spare on each side. A CTR-01 there would need its base 9.3 m up (CS1_GATE_ALTS).

## 2. Audit: 102 ring corners = 80 sockets + 22 gate corners (full table in CORNER_SOCKET_audit.csv)
| Building | Corners | Sockets (CTR-01 fits*) | Gate corners (no socket) | Nearest building | Clear arc |
|---|---|---|---|---|---|
| Firebase Command | 18 | 14 | 4 | 5.4 m | 126-192° |
| Vehicle Depot | 18 | 16 | 2 | 3.9 m | 180-276° |
| Air Pad | 18 | 16 | 2 | 9.8 m | 154-292° |
| Supply Depot | 12 | 10 | 2 | 6.6 m | 172-280° |
| Barracks / Armory / Research / Reactor | 6 each | 4 each | 2 each | 5.9 / 8.1 / 5.9 / 5.8 m | 158-256° |
| Shield Tower / Sensor Tower | 6 each | 4 each | 2 each | 9.9 / 8.4 m | 210-270° |
| **All** | **102** | **80** | **22** | **3.90 m** (Vehicle Depot v8) | **126-292°** |

\* CTR-01 is centred on the corner at its rest facing, with the corner set removed. The gap to the wall core that stays is **0.289 m at all 80 non-gate corners** (MEASURED).
- **What must move:** at a turret corner only, the corner set comes out:
  - the kit turret, MG nest or post;
  - 2 sockets and 2 landings;
  - the wall, walkway and firing-step end pieces, 2.75 m each side.
- **No building model moves.** The nearest is 3.90 m from a corner, and the keep-out is 3.85 m.
- **Gate corners (22): no socket (Costa 9 Dec).** They keep today's corner set, including the small kit turret R4, which fits 0.17 m outside the opening. Building a turret there is refused. A CTR-01 would reach 1.665 m into the gate opening.
- **Today, with no cut, 0 of 102 corners take a CTR-01.**
- **Cutting only the separate pieces is not enough.** Removing the post, sockets and landings but leaving the wall pieces whole still overlaps the walkway end by 0.66 m² at v0/v16. Split end pieces are needed (Astra, section 4).
- **What-if, all 3 hexes built (not in the layout yet):** I checked all 216 ordered triples of the six 1-hex models.
  - Clear arc 154-250° (median 198°).
  - Nearest building 5.82 m, so it passes.
  - Not checked: corners where 3 seven-hex buildings meet, and building yaws other than the locked ones.

## 3. Small turrets that must fit (MEASURED from the models)
| Turret | Footprint | Fits |
|---|---|---|
| CTR-01 auto turret (Astra R2) | base r 2.71 m, head swing r 2.97 m (yaw axis 0.72 m forward of base centre), 4.48 m tall, muzzle 3.94 m | all 80 sockets |
| Kit corner turret R4 (unsc_turret_R4) | r 0.82 m, 3.19 m tall, muzzle 2.93 m | all 80 sockets; the gate corners keep their kit turret as part of the wall kit (not buildable there) |
| MG nest R4 | r 0.93 m (1.31 m pad), 2.28 m tall | all 80 sockets (not at gate corners) |
| Not small: point-defence gun unsc_pd (survival base guns) | 35 m long, 8 m tall | full-hex class (reserved hexes) |
"Small" = fits the socket envelope: base r <= 2.72 m below 3.0 m, swing r <= 3.0 m, <= 5.0 m tall. Any new small turret must fit it. The Amalgam plasma turret is an enemy gun and is not a base build.

## 4. Brief for Astra's PM (Astra owns this art; nothing in Astra Drops was touched)
1. **Split the R4 wall kit edge pieces** (titanium wall, walkway, firing step) into a CORE piece (12.5 m) and END pieces (2.75 m each end).
   - Same look; exported as separate objects. The collision already splits this way (RETURN+TIP boxes).
   - The gate stays as it is.
2. **CS-1 corner collar** in UNSC style: boxy, hard edges, wall-kit materials. 120° sector pieces:
   - **W-W:** an outer corner with walls on both edges. The wall line is closed up to the turret base with no slit. The walkway runs around the inner side at deck height 0.70 m, at r 2.75-3.6 m, with a rail.
   - **W-O, left and right:** a wall on one edge only.
   - **O-O:** inside the base. A low apron, 0.3 m or less.
   - **Outside apron:** a skirt, r 3.0 m or less.
   - Collision as clean upright prisms. Bevelled hull slivers lock the player capsule; the CTR01_FORT lesson was 44 of 630 walks.
   - No invisible walls; openings stay open.
   - LOD0-2 and PROVENANCE. Draw budget: 6 or fewer per socket (GUESS).
3. **CTR-01 socket adapter:** the intact, damaged and wreck models all sit on the collar centre, with the base inside r 2.72 m.
4. **Gate corners:** there is no gate column (dropped 9 Dec) and no collar. Gate corners keep today's kit corner set, including the small kit turret.
5. **No changes to the 10 building models.**

## 5. Game side (after Costa's picks; switch cornersocket_v68 OFF until gated)
- **Socket table at load:** built from the ring corners in anvil_layout.json. The same x/z merges into one socket. Each entry holds:
  - its built and walled sectors and gate flag;
  - the classes it allows;
  - its rest yaw and arc;
  - its corner-set hide list.
- **Placement any time:**
  1. The build item "Turret" snaps a ghost to the nearest free socket within 10 m of the aim point (GUESS).
  2. The ghost shows the arc fan.
  3. Placement is refused only if the socket is taken, the turret class does not fit (gate), or a building keep-out is broken.
  4. On placing, the game hides the corner set, spawns the collar sectors and spawns the turret at offset 0.
  5. A destroyed turret leaves its wreck on the socket. Building again replaces it.
- **CTR01_FORT_b:** stays as delivered (switch OFF; the PC rows still run). Once Astra's split kit lands:
  - The fortress spawns its 2 turrets through sockets v0/v16, which are measured as PASS (gap 0.289 m, arcs 174°/174°).
  - offset_m goes from 2.75 to 0, and the kit turrets R4 at v0/v16 go with the corner set.
  - AiTarget, kill credit and damage are unchanged.
  - Rerun FT-WALK (with the collar), FT-LOS, the nav bake at the two corners, and AIBUDGET (rule 11).
- **Layout rule change for Claude1:** J-11 has "one free hex between rings". Costa's neighbours mean rings will touch, and Q2 decides how.

## Checks run (cloud)
- **Frame check: PASS.** The building setback is re-measured from the collision boxes and matches the layout's own number for all 10 buildings, within 0.041 m.
  - Red control: every building turned 15° makes it FAIL (10 of 10).
- **CTR-01 fit, red control:** nothing cut gives 0 of 102 PASS. With the cut it is 80 of 102.
- **NOT run:** anything in Godot (the walk, nav and AI rows need the collar art). Building distances are measured on collision; the visual mesh is within 0.05 m of collision per the layout's own checks.

## Costa's answers
- CS-1 was approved at 17:40Z on 8 Dec. Q2-A: no wall between side-by-side buildings. Q3-A: walk-round collar deck.
- Q1 (gate column) was dropped on 9 Dec at 02:24Z: no built turrets at gate corners. They keep today's kit set, including the small kit turret.

Files: CORNER_SOCKET.md and CORNER_SOCKET_audit.csv (this update; the CSV adds a `socket` column, yes on 80 corners and no on the 22 gate corners). The 8 Dec sheets are unchanged, but sheet 2's gate-corner panel and the 'Questions for Costa' line are out of date. Next: cornersocket_v68 CS1_ADD10 (gate corners refuse every build; the kit turret stays).
