# Q1 cost from real counts (CRV17C S3, Claude2 cloud, 13 Dec 2026 ~19:15Z)

Source: the game's own data and rules on tree 8d973774 + main 895bbfae + v3. Props: data/v68/ridgefix/props.json. Meshes: DFB-01 manifest (triangles). Render values: data/v66/desert/desert.json. The render and collision rules are read from fps/v66/desert/desert_game_node.gd (_rocks, _rock_cells, _rock_bodies) and fps/v68/rockfit/rockfit.gd.

Scripts:
- /mnt/project-files/CRV17C/S3/s3_counts.py: counts today's ring, foot gaps and strips.
- /mnt/project-files/CRV17C/S3/s3_fixes.py: places a schematic candidate layout by Q1's numbers and counts it.
- Output: S3/s3_fix_counts.json.

These are counts, not frame times. Frame time is the PC row.

## How rocks cost (from the code, with PLAY.bat env: ROCKCELL, RIM, RIDGEFIX, ROCKFIT all on)
- **Draws:** each rock kind gets one MultiMeshInstance3D per 2,048 m map cell (rockcell_m), with one material per kind. So a rock costs a draw only when it adds a new (kind, cell) pair. Anvil sits on a cell corner, so the whole 2 km ring lies in 4 cells.
- **Collision:** one StaticBody3D per nav rock within 300 m of the player, re-chosen every 2 s. With rockfit on, each kind shares one HeightMapShape3D (13x11 nodes for a cleat, up to 73x32 for a cliff ramp).
- **Range:** boulders (longest side < 8 m) get visibility_range_end 900 m per whole cell. Outcrops and cliffs have no range.

## Today (ring 0-2,000 m)
| | count |
|---|---|
| Rock instances in the ring | 4,873 (sail 2,282, cleat 1,277, table 1,253, outcrops/cliffs 61) |
| Whole map | 27,357 instances in 244 MultiMeshes |
| Rock MultiMeshes touching the ring = colour-pass draws in a 360 view from Anvil | 26 |
| Triangles in the ring at full detail | 6.01 M |
| Collision bodies, worst player spot in the ring | 278 (at 1,900, -50); at Anvil 0 |

## Per fix
"New draws" counts new (kind, cell) MultiMeshes in the colour pass; shadow cascades repeat them. Triangle counts are at full detail.

| Fix | New instances | New draws | Triangles added | Worst bodies within 300 m | Q1 guess was |
|---|---|---|---|---|---|
| F1 belts + massifs (r 950 55 %, r 1,500 40 %, 4 x 200 m massif) | **404** (ramp 72, flute 64, brow 124, stair 72, saddle 72) | 8 | +1.04 M | 287 | 120-200 pieces |
| F2 clear strips | 0 (moves 219 rocks for a 10 m strip, 497 for a 20 m strip) | 0 | 0 | 278 | - |
| F3 variety (reassign only) | 0 | 0 (+4 per new mesh kind) | ~0 | 278 | - |
| F4 cover clumps (396 clumps, one per 45 m of gap over 54 m on 14 routes) | **1,584** at 4 rocks per clump (792-2,376 for 2-6) | 0 | +1.94 M | **363** | 200-360 rocks |
| F5 tors (7 x 4 cliff pieces) | 28 | 5 | +0.08 M | 278 | 6-8 tors |
| F6 breakers (3 x 4 keels) | 12 | 0 | +0.02 M | 278 | 2-4 clumps |
| **All** | **2,028 (+42 % on the ring)** | **8** | **+3.07 M (+51 %)** | **375 (+35 %)** | |

## What this changes in Q1
1. **Draws are not the cost.** All data-only fixes together add at most 8 colour-pass draws. That is noise against the 2,000 bar, because new pieces of existing kinds join MultiMeshes that already exist.
2. **Triangles and bodies are the cost.**
   - Triangles: +3.07 M at full detail. Godot picks a mesh LOD per MultiMeshInstance, and here that means a whole 2 km cell, so the cell around the camera likely draws near full detail. I have not verified this in the cloud. The PC row must read rendered primitives, not draws.
   - Bodies: worst case 278 -> 375 within 300 m, with 2 s churn when the player moves.
3. **F4 is about 5x bigger than Q1 guessed.** The P2 gauge reads all 14 cover-plan routes, not 3 lines.
   - The cheapest legal F4 reuses the 219 rocks that F2 moves: put them 5-8 m off the line, where they count as cover.
   - Then drop to 2-3 rocks per clump, about 800-1,200 new.
   - Alternative: lower the F4 target to hops ≤ 54 m (fewer clumps). That needs the terrain-plan thread's OK.
4. **F2 and F4 conflict at a 20 m strip.** The cover rule is "obstacle within 8 m of the line". A 20 m strip (10 m each side) pushes all cover out of range, so **use the 10 m strip**.
5. **F3's top-mesh target (≤ 0.25) cannot be reached with data only.**
   - Boulders are 98.7 % of ring rocks and there are only 3 boulder kinds, so the best possible top share is 0.329. Reaching 0.25 needs 4 boulder kinds, which means at least one Astra mesh (+4 draws each).
   - Proposal: relax F3 to ≤ 0.35 for the demo.
   - Scale and tilt variety is a **code change, not data**. Rock transforms use yaw only (_rocks/_rock_cells), and the rockfit shape is one per kind. Each would need a scale field plus a matching body scale (about 10 lines).
6. **PC check (possible existing bug, not a Q1 cost):**
   - The 12 boulder MultiMeshes around Anvil have their AABB centres 1,433-1,450 m from Anvil, while the range is 900 m.
   - If Godot measures visibility range from the AABB centre (my reading; not verified in the cloud), then every boulder in those cells is hidden while the camera is at Anvil, and they pop in a whole cell at a time.
   - Check: stand on the Anvil wall and look for boulders 200 m out, with REACH_ROCKCELL_V66=on vs off.

## PC row owed
On the same perf_game walk as the reference pck, measure Q1 ALL vs today: fps, rendered objects and primitives (Monitor RENDER_TOTAL_OBJECTS/PRIMITIVES/DRAW_CALLS), and physics step ms at the worst spot (1,900, -50).
