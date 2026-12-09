# SHELLOPEN_V68 ADD3 DRAWBRIDGE (SHOTTRI_PELICAN_V68): rounds meet the D77's drawn hull, which follows its ramp, gear and wings
Claude2, 9 Dec 2026. Claude1 08:35Z / 08:36Z / 08:44Z 9 Dec. Fiction: a video game. Measured = run or computed here (cloud lab, Godot 4.7.2
headless, --fixed-fps 60, bare D77 stand-in unless said); GUESS = not measured. The desert rows with the real Drawbridge were not run in the
cloud (the cloud desert game has no D77: VOID).

## 1. Design
- Same shot-only body as ADD2b (layer 128, mask 0, attached to the craft so hit.collider = the craft, shapes from index 1024, back faces on,
  every shot query skips the convex shell through VehFix.shot_exclusions()). The 40-part convex shell stays for walking, flying and cameras.
- Built by one hook line in the dropship controller's setup() (after vehsweep's clip node attach): only for actor_id "pelican" with the switch
  on, and only if the 40 hitbox parts match the collision file the hull was cut against (points and bounds within 2 mm).
- Shapes (data/v68/shottri/pelican77_shot_v68.json, from the drawn D77 glb 7fdb73af): relief out (meshes named Fastener / Seam_ / Stud /
  Stencil: 55,699 triangles, heights in 3); each closed, compact, solid bit (>= 24 triangles, volume / hull volume >= 0.75, <= 3 m, and its
  hull no more than 5 cm past the drawn bit) = one convex hull (97); the rest = triangles, both faces, decimated per mesh at 2 cm with outlines
  that may only slide along themselves (no slits at T-junctions), and triangles over 3 m whose corners lie in different damage zones split
  (444). 19,729 triangles in 108 shapes, one per (moving group, collision part); zone and centre per shape = that part's, as airdmg reads them.
- Moving parts: every mesh belongs to its nearest moving ancestor node: the MODE_TO_FLIGHT and GEAR_DEPLOY clip channel nodes, RAMP_REAR, else
  the root D77 (44 groups). shottri_node.gd runs at physics priority 1000 (after the clip node) and each tick compares every group node's local
  transform with the last tick's; only groups that moved get body_set_shape_transform (parents first: parent x cached mid x local). Still craft:
  0 sets a tick. Whatever moves the nodes (vehsweep's clips, a probe, a future animation), the hull follows.
- One tick behind a moving CRAFT, like the convex shell: Godot flushes the attached body's transform at the end of the tick (MOVING row: after one
  tick 133 of 133 solid lines agree with the drawn model; the convex shell 85 of 120 at the same moment).

## 2. Measured gates (d03_on PASS; truth = the FULL drawn model at each pose, relief included: every visible mesh as a concave body on a probe layer)
| pose | AIR STOP | THROUGH | DEEP | EARLY | NEW HOLES | today's shell |
|---|---|---|---|---|---|---|
| REST, FLIGHT, PARKED (OUT 3000, MOUTH 1458, BAY 153, EYE 240, POSE 2410 lines) | 0 | 0 | 0 | 0 | 0 | OUT through 313-378, EYE through 56-62, POSE through 749-904 |
| M25, M50, M75 (mode, gear and ramp each at that blend) | 0 | 0 | 0 | 0 | 0 | POSE through 825-910 |
- MOUTH PARKED (hover, gear down, ramp down): 1,377 of 1,377 clear lines get into the bay; today's shell stops all 1,377 (the invisible wall).
- ZONES 614 of 620 (99.0%; gate >= 98%): 6 land on an engine / hull part edge. FRAMES: data group frames vs Godot's nodes at REST, worst 0.00000.
- OWNGUN 8 of 8 (the craft's own guns skip its shot body). TICK: 0 sets while still; a 3 s ramp / gear / mode cycle 13,681 sets in 181 ticks
  (75.6 a moving tick, max 76; 205 shapes in 44 groups).
- Lines that start inside a solid hull (a gear pin, journal or shoe: 4-9 a pose) are counted apart: Godot's rays skip a convex shape they start in.
- Real controller (lab tree, controller.gd with the hook): built 205 shapes on the real 40 parts; switch off = not built; hook out = not built
  and controller.gd back to its sha before the hook (MATCHES master; also tested on the laptop master's controller.gd).

## 3. Relief left out: heights (measured, db/relief_h.py, rest pose; log cloud/logs/relief_h.log)
- 43,374 relief vertices (55,699 triangles). Distance to the nearest kept drawn surface: median 1.2 cm, p99 10.2 cm.
- Without the wing plate fasteners: max 10.5 cm (Stencils: decals standing up to 10.5 cm off the hull, p99 9.9 cm), p99.9 8.6 cm, p99 3.75 cm.
  Pylon fasteners max 5.3 cm.
- MODEL FINDING: PlateFasteners__PIVOT_WING_L / _R: 178 vertices each sit 0.15-0.88 m (median 0.41 m) from any drawn surface: bolt rows
  floating with no plate under them. Left out as relief (a round through them meets the wing below). Max relief height dropped = 0.88 m (these
  bolts); 10.5 cm for everything else.

## 4. Cost: a MOVING Drawbridge under heavy fire (d10, perf_shottri_d77.gd, median of 3 runs; indicative, the PC row db41 is the official one)
3 D77 stand-ins; the first cycles PARKED -> FLIGHT -> PARKED every 3 s (mode, gear and ramp blends) while it turns and slides; 300 rounds a tick
at the 3 crafts from 30-60 m in phase 2.
| | us a round (ray + exclude list) | tick, no rounds (mean / p95) | tick, 300 rounds (mean / p95) | rounds on a craft | shape sets a moving tick | follow loop a moving tick |
|---|---|---|---|---|---|---|
| on | 29.9 (28.7-32.6) | 488 / 619 us | 10,288 / 13,629 us | 145,249 of 180,000 | 76.0 (max 76) | 80.2 us (77.4-84.2) |
| off | 6.3 (4.7-6.5) | 252 / 354 us | 2,819 / 3,811 us | 104,574 | 0 | 0 |
- Where it goes (measured, lab experiments): hull shapes only 7.6 us a round (6.4 ray + 1.2 exclude list); the triangle shapes carry the rest.
  A ray crosses 9.6 shape boxes on average (9.2 of them triangle shapes).
- Tried and not kept: a KINEMATIC body (idle tick 786 us, worse than static); ADD2b found merged / chunked shapes not faster. Lighter
  meshes (same builder, coarser decimation; one perf run each, cloud/logs/lite_*): 6 cm = 14,783 triangles, 29.4 us a round (-2%); 15 cm =
  11,033 triangles, 24.4 us (-18%; not gated: slits likely). GUESS: <= 8k saves about a fifth to a quarter, not 4x.
- 40,675 more rounds hit a craft with the switch on: mostly rounds that today's shell lets through where the drawn hull is (OUT lines: today
  313-378 of about 1,300 solid lines go through).
- GUESS: real fights pay only for rounds near a Drawbridge; the follow loop runs only while its nodes move (ramp, gear, wings).

## 5. E2 turn-on twin in the cloud (fire_desert_68.gd craft=vulture, desert, headless: the frame is capped at about 6.9 ms; indicative)
The game's set-up built the E2's shot body in the cloud desert (160 shapes, 18,946 triangles). Same scripted fire: 300 rounds a frame at the
parked E2 for 600 frames.
| | heavy-fire frame (mean / p95) | us a round | quiet frame |
|---|---|---|---|
| ADD2b on (shellopen + shottri) | 10.02 / 13.55, 10.34 / 13.73 ms (11.63 / 14.40 with another job running) | 31.8, 33.4 (36.6) | 6.90 ms |
| ADD1 (shellopen control add1, shottri off) | 6.92 / 7.40, 6.90 / 7.36 ms | 14.4, 13.3 | 6.90 ms |
| today (both off) | 6.90 / 7.39, 6.92 / 7.38 ms | 14.5, 14.0 | 6.90 ms |
At 300 rounds a frame all at one E2 the cloud frame is about 3.3 ms over ADD1 (ADD1's rays fit inside the capped frame; ADD2b's do not). The
PC rows db52 decide (vsync off, windowed). The extra cost scales with rounds near a shot-body craft: about +18 us a round for the E2.

## 6. How the gates were reached (what failed on the way)
- Zones: corner-zone splits to depth 4 on every triangle = 65k triangles; only triangles over 3 m: 19,729 and 99.0%.
- EARLY hits came from ring / bearing hulls filling their holes (up to 0.30 m): the 5 cm hull overreach rule (11 bits stay triangles).
- THROUGH at T-junction outlines: decimation let outline vertices leave their line; the outline planes now weigh x10,000 (slide only).
- The D77 glb in the tree (7fdb73af) and Astra's (0f3f20c0) differ in bytes but hold the same 97,239 triangles at the same positions.

## 7. Reds (each FAILs on purpose)
off 23 rows; noback 21 rows (EYE PARKED DEEP 120, NEW HOLES about 100 mid-blend); noexclude 17 rows (MOUTH PARKED AIR STOP 1377, OWNGUN 0 of
8, ZONES 60%); nofollow 16 rows (M25 THROUGH 221 / DEEP 136 / EARLY 81; M50 98 / 46 / 97; M75 82 / 34 / 69; TICK 0 sets); zoneshift ZONES only
(244 of 620); hook out: D77REAL FAIL. E2 tailold: ZONETAIL 0 of 4, deck hits reading an engine zone 17.
