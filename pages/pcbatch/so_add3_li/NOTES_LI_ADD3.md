# SHELLOPEN_V68 ADD3 LICH notes (Claude2, 9 Dec 2026). Fiction: a video game. Measured = cloud lab, Godot 4.7.2 headless; guessed = said so.

## 1. What it is
The Drawbridge's pattern on the craftw1 Lich: one shot-only static body (layer 128, mask 0) attached to the craft, built from the drawn model
Lich.glb 2a380668 (67,900 triangles). Shot queries skip the craft's convex shell (ADD2b's hooks), so rounds meet the drawn hull, not the 36
hitbox parts. Movement, landing and walking still use the convex parts (nothing changed there).
- 132 shapes: 30 triangle shapes (16,897 triangles, both faces) + 102 convex hulls (closed, compact, solid bits: >= 24 triangles, volume /
  hull volume >= 0.75, <= 4 m, hull <= 5 cm past the bit). Builder cloud/lab/mkw1.py (CFG lich), env SHOT_HULL_MAX=4.0 SHOT_WELD=1,
  D77_SPLIT_MIN=3.0, tolerance 8 cm (the moving groups' meshes 2 cm). Log cloud/logs/mkw1_lich_h4w.log.
- 5 groups that follow their model nodes every physics tick (shottri_node.gd, only moved groups): the root Lich, BOARD_DOOR (BOARD_EXTEND,
  8 m out), its child GRAVLIFT (LIFT_DOWN), PIVOT_ENGINE_L / _R (MODE_TO_FLIGHT). Data rest = every clip at its start (hover, bridge in,
  lift up). The body is built from the live pose (the real controller starts with the engines 72 deg from that rest: c81, INFO).
- Set-up: the craftw1 aboard node's setup() runs ADD2's line shellopen.gd ensure(c) -> shottri.gd ensure(craft), now with the Lich's own switch.

## 2. Relief dropped and limits (measured)
- Relief left out: NONE. The Lich model has no relief meshes (0 triangles dropped); every drawn surface is in the hull.
- Decimation: the 57,220 non-hull triangles -> 14,278 at 8 cm (outlines kept), then the zone split -> 16,897. 2 cm everywhere gave
  37,710 triangles (over the 20k cap), so 8 cm, with 2 cm on the moving groups (8 cm there left a 1.32 m DEEP line at the lift edge).
- 2 bits over 4 m stay triangles (Vector_bell_L / _R). Weld moved 0 vertices on the Lich (Longsword 12, D77 242 moved / 15 dropped triangles).
- Truth = the FULL drawn model (all 67,900 triangles) at each pose; the gate counts lines past 0.30 m (DEEP / EARLY) and any THROUGH.

## 3. CRACK gate and the Drawbridge fix (Claude1 11:18Z)
- CRACK = a solid line the body misses or meets > 0.30 m deep while all four 1 mm-shifted copies hit within 0.30 m (a seam, not a gap).
  Gated 0 in both probes (D77 and craftw1). Red kept: dropgroup:<node> switches a real group off; it must still FAIL (c46 / c56 / c66).
- The 0.89 m line on the old Drawbridge data (OUT M25) was NOT a vertex seam: the ray grazed the rim of the 3.09 m LauncherJournal, which the
  3 m hull cap left as decimated triangles. Hull cap 4 m (and the weld Claude1 asked for) -> 0 DEEP, 0 CRACK at every pose on all three crafts.

## 4. Finding: the game's clip players (fixed in the probes here; game fix = CLIPSTRIP_V68, a separate package)
Godot's glTF importer gives every clip a 1-key track for every node any OTHER clip animates. vehsweep clips.gd _player_for() adds the FULL
library to each clip's player, so the last player seeked holds the other clips' nodes at their rest key. Lich: BOARD_EXTEND plays, then
LIFT_DOWN's player puts BOARD_DOOR back to 0.00 m: the bridge never slides out in the game (Claude1 11:18Z: a real game bug, GO on a fix).
The shipped Drawbridge probe had the same trap (wings and engines at rest in every pose); the corrected probe and both perf drivers here build
each clip's player from a copy holding only that clip's multi-key tracks.

## 5. Perf (cloud, indicative; the PC rows decide)
Lich: on 27.5 us a round vs off 10.2 (median of 3; 3 Lichs, 300 rounds a tick); quiet tick 211 vs 92 us; 13 shape sets a moving tick,
follow 26.8 us a moving tick. Rebuilt Drawbridge 30.2 vs 5.9 (101 sets now the wings move); rebuilt Bombard 19.1 vs 5.1.

## 6. Not done here (cloud limits)
Desert rows (li31 / li32 / li51) need the real game on the PC: the cloud lab game is a stand-in with no roster craft.
