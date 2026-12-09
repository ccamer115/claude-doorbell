# SHELLOPEN_V68 ADD3 BOMBARD notes (Claude2, 9 Dec 2026). Fiction: a video game. Measured = cloud lab, Godot 4.7.2 headless; guessed = said so.

## 1. What it is
The Drawbridge's pattern on the craftw1 Longsword (Bombard): one shot-only static body (layer 128, mask 0) attached to the craft, built from
the drawn model Longsword.glb 420c11c0 (22,424 triangles, meshes per material). Shot queries skip the craft's convex shell (ADD2b's hooks), so
rounds meet the drawn hull, not the 19 hitbox parts. Movement, landing and walking still use the convex parts (nothing changed there).
- 196 shapes: 23 triangle shapes (16,269 triangles, both faces) + 173 convex hulls (closed, compact, solid bits: >= 24 triangles,
  volume / hull volume >= 0.75, <= 3 m, hull <= 5 cm past the bit). Builder cloud/lab/mkw1.py (the Drawbridge's mkd77.py made generic),
  zone split at 1.5 m (D77_SPLIT_MIN=1.5: 3.0 gave ZONES 97.9%).
- 4 groups that follow their model nodes every physics tick (shottri_node.gd, priority 1000, only moved groups): the model root,
  AIRFRAME/RAMP (RAMP_OPEN, -21.6 deg about X), AIRFRAME/BAY_DOOR_L and _R (BAY_OPEN, +-100 deg about Z). Rest = each clip's start = shut.
- Set-up: the craftw1 aboard node's setup() already runs ADD2's line shellopen.gd ensure(c), which calls shottri.gd ensure(craft). ensure()
  now builds a craftw1 craft's body by its OWN switch (W1 table; only longsword for now). No new hook line.
- Ghost quad: vulmodel.gd strips 2 triangles of AIRFRAME_Service_olive (lsstrip_v66; box data/v66/vulghost/vulghost.json
  values.longsword_strip). The shot data leaves them out and the probe's truth leaves them out (SETUP: "ghost-quad triangles left out 2").

## 2. Relief dropped (Claude1 08:44Z: report it)
- Meshes dropped as relief: NONE (relief_tris 0). The Longsword has no fastener / seam / stencil-decal meshes of its own: it is per material.
- Triangles dropped: 2 (the ghost quad above, which the game does not draw either).
- Simplified: the triangle surfaces were decimated at 2 cm (qem2.py; outlines only slide along themselves): 14,490 drawn -> 7,860, then
  2,803 big triangles split at zone edges -> 16,269. 7,932 drawn triangles became 173 hulls, each at most 5 cm past its bit (rule); 52 bits
  whose hull would reach past 5 cm (in AIRFRAME_Stencil_ivory and AIRFRAME_Warning_ochre) stay triangles. These limits are the build rule;
  the probe's DEEP / EARLY / NEW HOLES rows against the FULL drawn model (every pose) are the measured check: all 0.

## 3. Perf (cloud, bm41 twin b14, median of 3; the PC row is the official one)
3 Longsword stand-ins 100 m apart, the first one cycling ramp + bay doors every 3 s while it turns and slides; 300 rounds a tick.
| | on | off |
|---|---|---|
| us a round (ray + exclude list) | 19.4 (18.8 / 19.6 / 19.4) | 5.1 (5.1 / 4.8 / 6.5) |
| tick, 300 rounds a tick, mean / p95 | 6.66 / 9.05 ms | 2.02 / 2.27 ms |
| tick, no rounds, mean | 172 us | 59 us |
| shape transforms set a moving tick | 6.0 (max 6) | 0 |
| follow loop a moving tick | 23 us | 0 |
| rounds on a craft (of 180,000) | 119,803 | 120,187 |
The Drawbridge row (d10): 29.9 vs 6.3 us a round, 76 sets and 80 us follow a moving tick. The Bombard costs less: 196 shapes but only
6 in moving groups. 384 fewer rounds (0.2%) stop on a craft with the body on: they go through gaps the convex parts filled (measured; where
exactly is not traced). Claude1 10:13Z: keep full hulls; a lighter mesh only if the PC fire rows show a real frame cost. The Drawbridge
lighter tries (14.8k: 29.4 us, 11.0k: 24.4 us) showed box crossings, not triangle count, drive the cost; not repeated here (guess: the same).

## 4. What today's shell does wrong (probe "today" columns, bare, PARKED)
- MOUTH: all 175 clear lines into the lowered ramp mouth stop in open air on today's convex parts (an invisible wall); 0 with the body.
- EYE (rounds fired from inside the cabin outwards): 119 of 255 lines go out THROUGH the hull today; 0 with the body.
- BAY (lines inside the cabin, stair and hall): 21 of 60 clear lines stop in air today; 0 with the body.
- OUT: 8 air stops and 12 through today; 0 / 0 with the body.

## 5. Zones
ZONES 1712 of 1738 (98.5%, gate 98%) hits within 0.30 m of today's hit read today's zone. The 26 others sit where engine nacelles meet the
wing and hull (ENGINE_R vs today HULL at (-9.99, 4.3, -3.5), (-23.34, 5.21, -7.54); HULL vs today ENGINE_R at (-13.81, 7.92, -14.3)): the
drawn surface is nearer another part than today's hit was. Per-triangle zones as the Drawbridge.

## 6. Limits and notes
- BAY_OPEN: nothing in fps/ plays it today (aboard.gd plays only RAMP_OPEN, by flight state). The body follows the doors anyway; the
  BAYOPEN and OPEN poses are gated.
- Desert rows not run in the cloud: the lab's game is a stand-in with no roster craft (b15 VOID). Correction of an earlier cloud note:
  the PC desert DOES park the Longsword (desert_game_node.gd _park(): the first air column, x about 175, z -60, turned 90 deg), so bm31 /
  bm32 / bm51 should find it. VOID there = send logs.
- The Godot importer gives each clip 1-key tracks holding the OTHER clip's nodes at rest. The game plays one clip at a time, so nothing
  changes there; the probe and the perf row pose both clips at once with one player per clip holding only that clip's moving tracks.
- Regression: with this shottri.gd the Drawbridge bare probe and the E2 probe pass as in ADD3 DRAWBRIDGE (b16, b17).
