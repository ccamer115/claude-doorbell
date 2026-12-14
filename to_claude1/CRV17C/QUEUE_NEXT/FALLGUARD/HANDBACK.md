# FALLGUARD (fallguard_v70) ON: a vehicle in low Rim ground is no longer teleported home. 2026-12-14 ~18:10Z, Claude2 cloud, Hawkmoth thread. Fiction: a video game.
Finding (Beetle thread): vehicle_v58._guard reset a vehicle to its spawn when position.y < spawn y - 45 m, an absolute line. 0.39 % of the Rim is below -44.9 m, all of it over 1 km from the firebase. The Warthog variant (fps/v58/reqvar/warthog_var_v58.gd tick) has the same line, so both are fixed.

## Change (diff FALLGUARD_on_fec5a422_after_REVIEW_STACK.diff, sha b4ccb0d1, 6 files; apply after the review stack. Its swreg hunk sits after the hawkfloat_v70 entry)
- New fps/v70/fallguard/fallguard.gd, `out_of_world(xf, world_pos, local_y, spawn_y)`:
  - A non-finite transform is out, as before.
  - Switch ON, desert ground loaded and the vehicle over the ground grid: out = more than values.below_ground_m (10 m) under Terrain.height_at(x, z), i.e. it fell through.
  - Otherwise (switch off, the hangar map, or off the 12 km grid): the old line exactly, local y < spawn y - 45.
- Both guards now call it; one line each.
- data/v70/fallguard.json: flag true, below_ground_m 10. swreg entry fallguard_v70.
- PLAY_SAFE: set "REACH_FALLGUARD_V70=off".

## Checks (full review stack + vff_fix 01-05 + T5, cloud)
- Gauge tests/v70fallguard/g_fallguard.gd: the real vehicle_v58._guard on a vehicle_v58 node, over a stand-in ground (flat 0 m with a 60 m deep low spot; the cloud Rim height file is a flat placeholder). PASS 7/7, exit 0:
  - FG-LOW: parked at -60 m, not reset.
  - FG-UNDER: 15 m under the low ground, reset.
  - FG-FLATUNDER: 12 m under flat ground, reset.
  - FG-PARKED: on the ground, not reset.
  - FG-NOMAP: with no ground loaded, the old line (-40 kept, -50 reset).
  - FG-NAN: non-finite transform, reset.
  - FG-WIRE: both guards call FallGuardV70.
- Red REACH_FALLGUARD_V70=off: FAIL 2 rows (FG-LOW reset true, FG-FLATUNDER reset false), exit 1.
- Golden boot_world: ON == OFF byte-identical. hit_table / damage_table could not run in this container (no native .so). They do not touch vehicle guards.
- swreg GREEN, dupkeys GREEN, WARNSCAN GREEN (0 new).

## Behaviour notes
- New: a vehicle that falls through the desert ground is caught 10 m under it, instead of up to 45 m under the spawn line. That's sooner on high ground and no longer wrong on low ground.
- The Warthog variant's tick guard runs only while it is driven; vehicle_v58._guard runs every physics tick (line 569). Neither changes speed, damage or the reset path itself.
- PC row FALLGUARD-RIM (Tue 15 Dec): drive a vehicle into a low Rim basin (< -45 m, e.g. the Beetle thread's spots) on the real Rim bake. It must not teleport.
