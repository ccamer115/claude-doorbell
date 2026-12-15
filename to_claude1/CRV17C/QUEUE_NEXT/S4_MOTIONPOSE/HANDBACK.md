# S4 MOTIONPOSE (refill 29) - motionfuse_v70: one fused native motion call per soldier, bit for bit
status: DONE (cloud), PC rows MF1-MF3 owed. Finished 15 Dec, cloud.

## Result
- motionfuse_v70 ON (data/v70/motionfuse.json). PLAY_SAFE: `set "REACH_MOTIONFUSE_V70=off"`.
- New C++ `ReachSoldierKernels.motion_fused(so, m, st, cfg, args)` does legs_in + legs_core/legs_walk + legs_apply + walk_apply in ONE call
  (was 3-4 GDScript<->C++ crossings + array building per soldier per tick). reach_soldier 0.6.
- GDScript side fps/v70/motionfuse/motionfuse.gd; motion_sim.gd takes the fused branch only when `usable()`;
  falls back to the old path when the DLL lacks `motion_fused` (checked with the 0.5 library: fuse=false, same digest).
- Why not a cross-soldier batch: inside one tick soldier j reads soldier i's (i<j) NEW position (brain, fire rays, hit boxes),
  so a batch over all soldiers cannot be bit-identical. Phase 2 (batch + hit-rig pose in C++) is spec only, a fight change: SPEC.md.

## Measured (cloud CPU, 200-soldier des_skirmish fight, 20-60 s, fixed 60 fps)
- Equivalence: per-tick SHA-256 over every soldier's position, yaw, velocity, alive, hp. OFF = ON = e9d0b111ef08 (40c89b29 and v7d), 50,305 fused calls, walk counters equal.
- Red REACH_MOTIONFUSE_CONTROL=drift (1e-6 rad yaw): FUSE-SAME FAIL exit 1 (both bases; v7d digest 71a3cd0d vs e9d0b111).
- ABAB x3 on 40c89b29 sim_step ms/tick: off 2.380/2.292/2.384, on 1.890/1.905/1.972 = about -0.43 ms (-18%). v7d: off 2.272 vs on 1.836; 2.247 vs 1.870.
  Cloud ms are a proxy; R4's 2.65 ms motion+pose figure is the PC number. Pose is untouched in phase 1.

## Files
- motionfuse_v70_on_40c89b29_v7d.diff (USE THIS; applies on REVIEW_STACK v7d, 16 files, git apply --check OK) + PLAY_SAFE_40c89b29_v7d_motionfuse.bat (= v7d bat f4727b09 + MOTIONFUSE line).
- motionfuse_v70_on_40c89b29.diff + PLAY_SAFE_40c89b29_motionfuse.bat: same change on bare 40c89b29 (pre-v7d, uses slide_scale_v59).
- dll/: reach_soldier 0.6 (crashtrail + I6 joinerai + motion_fused), Linux debug .so, Windows debug + release DLLs (cloud mingw; imports KERNEL32 + msvcrt only).
  NATIVE_STAMP.json and bin/DLL_SHA256.txt updated in the diff (source 149460da8e52; win debug 735441df, release 5eb1190e).
- tests/v70motionfuse/run.sh [n] [secs] (gauge), mf_fight.gd. SPEC.md (phase 1 built, phase 2 spec). logs/.

## Gates (v7d + diff + bat)
GREEN: swreg, swdoc (written), dupkeys, u5scan, deadcode, rmflag, exledger, playsafe (311 switches), growscan, nativestamp.
hdr: only fps/v70/perfmon/perfmon.gd stale = my R4 rig test dir in the cloud tree, not in the diff.

## PC rows
- MF1: copy dll/*.dll into bin/, `python tools/v70/nativestamp/native_stamp.py check .` GREEN (or rebuild on PC + restamp).
- MF2: `tests/v70motionfuse/run.sh 200 60` FUSE-SAME PASS on Windows (floating point same compiler both arms, so must match).
- MF3: AIBUDGET 200 frame A/B with REACH_MOTIONFUSE_V70=off vs on; goldens 6/6 SAME expected.
