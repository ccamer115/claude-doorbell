# Z_SHOTS (C++ soldier lane, R4 hot spot #3 shots/hits): hitnative_v70 ON. The soldier hit-ray is one native call, the fight is identical bit for bit, and the ray part is 22% faster in the cloud. 15 Dec, cloud.

## What moved
- SoldierHits._box_ray (fps/soldier_draw/soldier_hits.gd) now makes one call, ReachSoldierKernels.hit_query (reach_soldier 0.7, native/reach_soldier/src/hit_ray.cpp). That call does three things:
  - keeps the per-tick soldier grid (built at the first ray of each physics frame, with cells in first-seen order),
  - picks the candidates (grid cells, the LONGRAY corridor, or the whole list),
  - runs the box test.
- Everything runs in the same order and the same float widths: Vector3/Transform3D in float32 (godot-cpp's math is the engine's), scalars in double. The boxes are read live, as before.
- Switch hitnative_v70 is ON (data/v70/hitnative.json). PLAY_SAFE line: `set "REACH_HITNATIVE_V70=off"`. An older library without hit_query falls back to the old loop. I checked this with the 0.6 library: same digests.

## Measured (cloud, 200-soldier des_skirmish fight, fixed 60 fps)
- **HIT-SAME.** The per-tick fight digest (positions, yaw, velocity, alive, hp) matches between ON and OFF. So does the hash of EVERY _box_ray answer (collider, position, normal), and so do the box test counts.
  - 20 s run: fight e9d0b111, rays 36f600b3.
  - 30 s run: fight f1a17403, rays bf0619ee.
- **Red.** REACH_HITNATIVE_CONTROL=drift (a 1e-6 drift in the hit t) gives HIT-SAME FAIL, exit 1 (logs/red_drift.txt).
- **ABAB x3, 30 s each, _box_ray ms per tick.** OFF 0.700 / 0.651 / 0.677, ON 0.513 / 0.507 / 0.559. That is about -0.15 ms (-22%). Cloud CPU, so treat it as a proxy.
- **First cut, kept for the record.** Moving only the box math to C++ was bit-identical but NOT faster (0.698 -> 0.763).
  - A native probe showed why: per ray the box math is tiny (1.4 box tests per ray on average).
  - The cost is engine-side node reads: the grid build (global_position of all 200 soldiers once a tick, ~0.15 ms) and the property reads per candidate (hitboxes, collision_layer, fill, half, global_transform).
  - So the R4 guess of ~1.2 ms saved for the whole cluster does not hold for this part. The rest of the 1.53 ms is npc60 near-miss grid, fx sample and bolt update, which are separate passes.
- **What would cut deeper:** a soldier store gather. Hitrig would write box transforms and body points into ReachSoldierStore when it poses, so rays never touch nodes. The Z_COVER (spread/aigren) and perception threads hit the same wall. That needs a pose-time write, so it is a bigger job, not done here.

## Files
- hitnative_v70_on_v7e_s4_u4.diff (14 files, `git apply --check` OK). It applies on v7e + S4 motionfuse + U4 crashsym.
- s4_motionfuse_u4_crashsym_on_v7e.diff: S4 + U4 rebased onto v7e (only the generated docs/v70_switches.md conflicted, and it was regenerated).
- PLAY_SAFE bats:
  - PLAY_SAFE_40c89b29_v7e_hitnative.bat = v7e bat + the HITNATIVE line.
  - PLAY_SAFE_40c89b29_v7e_motionfuse_hitnative.bat = v7e bat + both lines.
- dll/: reach_soldier 0.7, cloud mingw build (Linux debug .so, Windows debug + release DLLs; imports KERNEL32 + msvcrt only). NATIVE_STAMP.json and bin/DLL_SHA256.txt are updated in the diff (source 4d4901f5).
- Gauge: tests/v70hitnative/run.sh [n] [secs] and hit_fight.gd. Logs are in logs/.

## Gates (v7e + S4 + U4 + this diff, with the both-lines bat)
GREEN: swreg, swdoc, dupkeys, u5scan, deadcode, rmflag, exledger, playsafe (318), growscan, nativestamp, perspath, comdrift, flagdoc, gaugecov.
hdr: only fps/v70/perfmon/perfmon.gd is stale. That is the R4 rig in the cloud tree and is not in the diff.

## PC rows
- HN1: copy dll/*.dll into bin/ (or run native/reach_soldier/build.sh, which now keeps PDBs per U4), then `native_stamp.py check .` should be GREEN.
- HN2: `tests/v70hitnative/run.sh 200 60` should give HIT-SAME PASS and real ms ON vs OFF.
- HN3: the AIBUDGET 200 frame A/B with REACH_HITNATIVE_V70=off vs on. Goldens 6/6 SAME are expected (the answers are bit-identical).
