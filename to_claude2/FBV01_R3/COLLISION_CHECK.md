# Collision and continuity  /  Round 3

**Zero movement from Round 2.** I compared the indexed positions, normals, colours, transforms, mesh definitions, clip payloads and morph streams in all three files. Only texture coordinates, images and surface parameters changed in the building art. The recess measurements below come from the verified Round 2 comparison with the earlier models. The original perimeter of each stepped face is its highest point. All three models retain their original bounds, node order, parents, transforms, pivots, anchors and sampled animation data. [Round 2 measurements](evidence/baseline/checks.txt) · [Baseline identity](evidence/inputs/verification.md)

|Model and comparison|Node count|Clips|Recesses|Maximum inward|Long faces on strips|Bounds in metres, XYZ|
|---|---:|---:|---:|---:|---:|---|
|Command vs approved V2|184|2|279|47.003 mm|6,276|−32…32, −4.34…25.195, −39.768…39.768|
|Air Pad vs R3b|76|6|84|41.002 mm|3,028|−31…38, 0…39.0517, −23…26.23|
|Depot vs R2|59|9|186|41.002 mm|4,866|−30…30, 0…22.11, −22.5…22.4997|

[Mesh, clip and image readback](evidence/checks.txt) · [Original R3 to pilot](evidence/baseline/pilot_checks.txt) · [Collision sources](evidence/baseline/pilot_collision_pins.tsv) · [Inputs](evidence/inputs/sha256.tsv)

### Fit and continuity

- Measured walk, stair, tread, hatch top, lift and ramp change is 0 mm against the 20 mm rule. An indexed triangle comparison accounts for every removed face as a pair of steep triangles. Each replacement stays within that face’s projected convex hull. Maximum positive numerical excursion is 0.001 mm. The permitted relief is 60 mm. No projecting pipework or geometry was added to the paths. The original lip and stepped returns supply the thickness.
- All 22 collision GLBs match their recorded pins. At preflight, all original paths matched. During the final recheck, the Vehicle Depot source path was unavailable. I read the approved DFB-01 Wave 1B Round 2 Vehicle Depot collision GLB at the published path instead. Its SHA-256 is the same ff960bea…e2fce. [Preflight snapshot](evidence/inputs/verification.md) and [final full digest and path](evidence/checks.txt) record both reads. [Raw byte comparisons against the clone commit](evidence/routes.txt) cover layout, collision art, edge caps, requisition data, spawn data and survival configuration. The starter reports 742 shapes, three bodies and zero ring parts. The full layout reports 8,040 shapes, 58 bodies and 681 parts in 12 batches. Both report zero reserved intrusions. [Survival](evidence/r3.log) · [Full layout](evidence/ring_r3.log)
- No added mesh boundaries, odd edges, over-connected edges or zero-area triangles. The inherited counts over 1,000 aspect remain 48, 316 and 290 in table order. Retriangulating the older thin strips is outside this surface revision. There are no new GLB nodes. The seven existing station lights are children of the existing buildings and use the FBV_ prefix. The Command lights and supporting gate and corner are carried over.
- Metres, Y up, original local frames retained. The live Command origin is (0, 45.685, 0), Air Pad (81, 26.725, −77.942) and Depot (−83.1, 45.685, 77.942). Command extends below grade. The Air Pad uses its authored 19.2 m deck and the existing 18.96 m sink. The Depot origin is 2.1 m west of its cluster centre. Recentring the assets would break the approved placement.

### Doors, stairs and traffic

The [route ledger](evidence/routes.txt) repeats the 22 Command checks and samples both new approaches at intervals no greater than 5 cm. The body test uses a 28 cm horizontal margin, 21 cm step allowance and 2.18 m overhead envelope against the box records. The route check is a geometric screen. It does not exercise the networked controller.

|Pass|Result|
|---|---|
|[Air Pad walk](films/walk_air.mp4) from edge 14, including the three crew treads|210 samples, zero blocking boxes. The 2.8 m flight-office opening leads to the desk. The actual console remains at local (27.5, 19.2, 18.5).|
|[Depot walk](films/walk_depot.mp4) from edge 10 over the approach into stores|925 samples, zero blocking boxes. The personnel opening spans x 11.1 to 12.5. The console remains at (12.2, 0.25, 12.6).|
|[Ready room, transfer gallery and shutter approaches](evidence/access.txt)|157 and 93 samples clear on the two Air Pad routes. Each of the four Depot shutter checks encounters its own closed collider. The gallery check is in the source frame below the sunk survival terrain.|
|[Landing](films/flyin.mp4)|The 25.3 × 33.8005 m visual approaches the existing landing datum at (−1.75, 19.2, 0) and stops 1.25 m above deck. The parked craft is hidden for the staged flight and the matched empty-apron stills. Pad, hatch, landing space and lift clips are unchanged.|
|[Dispatch](films/rollout.mp4)|421 centreline samples with 1.404 m half-width encounter only the shut front service collider. The film advances the existing four-second opening clip, then stages a Coyote moving along +Z. All 512 morph data streams tested identical. This is visual proof of the open pose and route, without changing the closed-body game logic.|

Both walks begin just inside the gate lines. Survival omits the wall kit. The [full ring](stills/ring_depot_noon_overview.png) retains the closed gates. The paths have [Air Pad](evidence/air_walk.csv) and [Depot](evidence/depot_walk.csv) per-frame eye and ground records. Ground uses the nominal level if the short ray misses. The [placement notes](evidence/baseline/routes.md) include authored access, lower gallery, deck and large-vehicle limits. The separate historical heavy carrier witness is wider than the open perimeter gate. It is excluded from this dispatch.

### Negative controls

The [rejection log](evidence/routes.txt) records a 50 mm pivot translation, a pipe inserted at each doorway and 100 mm raised plates. All were rejected on throwaway data. The final-data controls compare against the validated indexed geometry and hierarchy. The [final-data checks](evidence/checks.txt) also reject a reversed axis. The [pilot controls](evidence/baseline/pilot_checks.txt) cover the original relief thresholds. No test fault was exported.

gpt-6.3-astra | Reasoning: high

