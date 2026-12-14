# SOAK2 Marines falling below the world: snap limit in spawnslide_v70 (no new switch)

## Cause
Code paths are confirmed. The 1 km snap distance is a guess.
1. The fly-in crash put the host at the s4g courtyard spawn (0, -50, 4). This is flyin _after_crash with crash_mode base or a retry, then _force_on_foot(spawn_at). spawnslide held the squad while the craft slid, as intended.
2. squad_v58 spawn_squad then made the Marines at the courtyard.
   - Each ring spot goes through d.nav.nearest_free(p). The Marine takes that cell's x/z, but its height is the player's (at.y + 0.05).
   - SOAK2 shows the Marines near (1050, -139), falling from about t146. This fits a nav snap about 1 km away that kept the -50 height, below the desert floor there.
   - Why nearest_free jumps 1 km from the courtyard is NOT measured. My guess is that the courtyard cells are solid in the cloud rig nav, which would make the 1 km jump cloud-only. The far-x/z-with-player-y bug is real on any tree.

## Fix
- spawnslide.spot(want, snapped): when spawnslide_v70 is ON and the snap moves a spot more than snap_max_m (8 m, flat), the ring spot on the player's floor is kept. Each such case is counted in stats.far_snaps. OFF takes the snap as before.
- Hook: squad_v58 spawn_squad, 1 line.
- Value: data/v70/spawnslide.json values.snap_max_m = 8. No new switch and no new PLAY_SAFE line (REACH_SPAWNSLIDE_V70=off already covers it).
- Diff: spawnslide_snap_on_REVIEW_STACK_spawnslide.diff (sha eea60377), 4 files. It goes on top of ../spawnslide_v70_on_REVIEW_STACK.diff. The squad_v58 hunk also applies on cdd5b0f4 after the spawnslide diff (checked).

## Checks (cloud, measured)
- g_spawnslide ON: PASS 7/7. New rows:
  - W6: a snap 1 km away keeps the ring spot, and a 3 m snap is taken.
  - W7: the hook is in place.
- Red (-- off): FAIL, rows W1 and W6 (W6: the far snap is taken).
- Not yet seen in game. To confirm: in the SOAK2 host probe, look for SpawnSlide stats.far_snaps > 0 and the Marines near the courtyard at y about -50. Known limit: inside a building with solid cells, the ring spot may sit in a wall (the Marine is stuck, not falling).
