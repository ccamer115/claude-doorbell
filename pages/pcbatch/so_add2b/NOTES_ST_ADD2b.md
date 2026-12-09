# SHELLOPEN_V68 ADD2b (SHOTTRI_V68): rounds meet the E2's drawn hull; the convex shell stays for walking
Claude2, 9 Dec 2026. Claude1 07:17Z / 07:38Z 9 Dec. Fiction: a video game. Measured = run or computed here (cloud lab, Godot 4.7.2 headless,
--fixed-fps 60, bare E2 stand-in); GUESS = not measured. Desert rows (the real parked Vulture, its ramp clip) were not run in the cloud.

## 1. Design
- One shot-only body a craft (fps/v68/shottri/shottri.gd): a physics-server static body on layer 128 (VehFix's shot layer) with mask 0,
  attached to the craft's instance id, so a hit reports collider = the craft (damage, kill credit and hit marks as today). A child node
  (shottri_node.gd) moves it with the craft in the same physics tick and frees it with the craft.
- Shapes (data/v68/shottri/vulture_e2_shot_v68.json, from the drawn E2 model, both ramp poses): 28 concave triangle shapes, one per original
  convex part (each drawn triangle goes to the part that holds its centre; where parts of several damage zones overlap, the part it leaves
  soonest along its normal); ramp_up / ramp_down swap at the ramp clip midpoint like SHELLOPEN's shell. 18,489 triangles a pose (budget 20k).
  Back faces on (a round fired inside the cabin meets the wall from inside). Gear: 128 convex hulls, one per closed bit of each gear piece
  (one hull a gear piece overfilled; leaving gear out opened holes where today's gear boxes stop rounds). Fan rotors: 4 discs, the engine's zone.
  Left out on purpose, as the truth lines do: the 4 ramp-top ghost quads, the doorway strip and the ceiling light rails (thin fittings).
- One source of truth: VehFix.shot_exclusions(ex) next to shot_mask(). It returns ex + the convex bodies of every craft that has a shot body
  (so rounds skip the convex shell and meet the drawn hull) + the shot body of any craft already in ex (a craft's own guns skip its own hull).
  Downed crafts (layer 0 or hidden) are dropped once a physics frame. Hooked into all 15 shot queries (19 hook points, APPLY 3). With the
  switch off, or no craft with a shot body, it returns ex itself.
- Damage zones: shape index >= 1024 = the shot body; airdmg zone_of / piece_local and the craftw1 loader's zone_of ask shottri.gd for that
  shape's part zone / centre. Shape indices below 1024 are 1,024 disabled slots of one shared 1 cm sphere (not in the broadphase; memory only).

## 2. Measured (st01 PASS, st02 yaw 45 PASS; TODAY = the shell before SHELLOPEN, measured in the same run)
| row | ADD2b | today | ADD2 (no shot body) |
|---|---|---|---|
| MOUTH rifle / plasma (drawn-clear lines reach the player, ramp open) | 874 / 874 | 781 | 874 |
| MOUTH out (own rounds), BAY in / out | 574 / 574, 22 / 22, 11 / 11 | 525, 0, 0 | same as ADD2b |
| PODS (open / ramp back up), PLATE through (down / up) | 8/8, 8/8; 0 of 324, 0 of 144 | 0/8; 288 | 8/8, 8/8; 0, 0 |
| EYEDOWN / EYEUP: rounds fired in the cabin (300 lines each) | 0 air, 0 through | 43 / 51 air, 98 / 105 through | 50 / 70 air, 63 / 81 through |
| every pod / gear / strip / stair / hinge / cabin region (33 rows) | 0 air stops, 0 through | up to 195 air stops a region; HINGEIN 98, CABININ 87 through | pods / gear 109 - 179, stair 95, cabin 118, cabin-in 155 air stops |
| NEW HOLES (through now, not with today's shell) | 0 | - | 0 |
| ZONES (1,488 outside rounds, both hit within 0.5 m: 1,317) | same 1,302 + 5 overlap = 99.2% | - | - |
| MOVING (40 ticks at 30 m/s, script move) | shot body lag 0.00 ticks (convex 0.00) | - | - |
| OWNGUN (8 bearings from the cabin) | own gun 8/8 meet nothing of the craft; a soldier aboard 8/8 meet the wall | - | - |
3 region lines pass a ramp-top ghost quad (the game strips those quads from the model; not gated). E2 walk (bare, shut / open): PASS, the same
verdict lines as ADD2 (open sweep 636 / 328 vs 637 / 327). INFO (cloud/logs/st10_info_shellopen_off.log): shottri on with shellopen OFF also
gives MOUTH / PODS / PLATE / REGIONS 0; that probe run FAILs only on BUILT (no shellopen shell) and ZONES (reads 0 of 0: the row compares with
shellopen's TODAY flags). ADD2b is meant to run with shellopen on.

## 3. ZONES: why >= 98% and not 100%
The 10 rounds that differ (cockpit > hull 2, hull > engine_l 4, weapons > hull 4) land on a part edge where today's convex box reaches past the
drawn surface over a triangle given to the neighbouring part. 5 more land where parts of two zones overlap: today's zone there depends on the
way in, so both count as the same. Exact zones per hit point would need either triangles split at part boundaries (tried offline: ~23.9k
triangles, over the 20k budget, and still not exact) or the hit position passed to zone_of (a hook in airdmg's callers: not built; Q2).

## 4. Reds (each FAILs on purpose)
off: REGIONS FAIL 30. noback: rounds fired inside get out (EYEDOWN 115, EYEUP 133 through), PLATE 107 through, NEW HOLES 3. noexclude: air stops
back (REGIONS FAIL 33), OWNGUN 0 of 16. zoneshift: ZONES 1,030 of 1,317. One hook out (rifle hit ray): SHOTPATHS 14 of 15 names rifle.gd. All
hooks out: 14 files MATCH their sha before the first hook; SHOTPATHS 0 of 12.

## 5. Cost (st31's cloud twin: 3 parked E2 stand-ins, 300 rounds a tick at them, median of 3 runs; indicative, the PC row is official)
| config | convex shapes a craft (down / up) | us a round, ramp down (ray + exclude list) | ramp up | walk frame, us a tick (down / up) |
|---|---|---|---|---|
| today | 31 / 31 | 13.7 (12.4 + 1.4) | 14.8 | 290 / 278 |
| ADD1 | 131 / 31 | 18.6 | 14.3 | 277 / 275 |
| ADD2 | 401 / 168 | 34.7 (33.1 + 1.6) | 25.9 | 272 / 264 |
| ADD2b | 88 / 31 + 1 shot body | 44.0 (41.2 + 2.8) | 40.4 (37.9 + 2.5) | 258 / 285 |
- The walk frame does not change (noise 240 - 340 us). A round aimed at an E2 costs about 3x today and 1.3x / 1.6x ADD2. The exclude list adds
  about 1.2 us to every shot query in the game (was 8 us before the script was cached in VehFix and downed crafts pruned once a frame).
- Tried and dropped: one merged trimesh a pose (44.6 / 38.2 us, and zones would need a per-triangle table), shapes chunked by area (45 - 48 us).
  Without the gear hulls 35 - 36 us (the hulls cost about 4 us), but holes open where today's gear boxes stop rounds.
- GUESS: in a real fight only rounds that pass inside an E2's bounds pay the extra; how many do is not measured. Not tried yet: a lighter
  shot mesh (fewer triangles for flat panels) if the PC numbers bite (Q3).

## 6. Not in this addendum
Other walk-in craft (ADD3: Drawbridge first, same pattern: the 19 hook points are shared, each craft adds its data file and set-up call).
