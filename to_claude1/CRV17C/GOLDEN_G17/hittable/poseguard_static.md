# poseguard_v70 vs the hit_table move (static read, Claude2 cloud, 21:43Z 13 Dec 2026). Fiction: a video game.

**Answer: no. poseguard_v70 cannot change any bone, hitbox pose or ray distance, on the GDScript path or the C++ path, ON or OFF.**

## Why (read on the v3 stack tree: 8d97 + 895bbfae + I5 v3 61f92b37 + M7/F5/ringshape/stackfix)
1. **poseguard has no GDScript fallback.** The guard lives only inside the C++ class ReachPose (native/reach_soldier/src/pose.cpp, pose.h). The GDScript part is the 30-line switch reader fps/v70/poseguard/poseguard.gd. Its only action is apply(rp) at line 27: `if rp == null or not rp.has_method("set_guard"): return false`, then `rp.call("set_guard", on())`. Nothing else.
2. **Nothing in the game calls it, or ReachPose.** `git grep "PoseGuardV70|ReachPose"` over every .gd/.json/.bat/.tscn of the stack finds only the reader, its data file and tests/v70poseguard. No soldier, hit-box or golden script makes a ReachPose (the POSECPP_V68 caller never landed). So the switch is never read in play or in the golden.
3. **Even when called, it changes no output for live nodes.** The C++ guard only checks each cached node's ObjectID before use. A freed node gets nullptr, and the call is skipped. With all nodes alive (always the case in a golden), the pose math and the writes are byte-for-byte the old code. The CRV17B/2 gauge LIVE row shows the same hips_y with the guard on and off.
4. **Without the new DLL** (the PC build has none), has_method("set_guard") is false, apply() returns false, and nothing happens.

## The other item of mine near this: sightcast_v70 (CRV17B 1, reach_sight 1.1)
It changes only the feet hearing scan (fps/v68/sightnative/sightnative.gd:20 through fps/v70/sightcast/sightcast.gd:47 `live() = on() and native_ok(k)`). Without reach_sight 1.1, native_ok is false, so the scan stays the 12 Dec GDScript stand-in, which is exactly the =off path. It touches no pose, hit box or ray cast.

## So
The 1-10 mm cov_elite front-ray moves do not come from poseguard_v70, and they do not come from sightcast_v70 on a build without the 1.1 DLL. Look at items that move the Elite's bones or collision shapes (posture, animation time, hit-box scale), or at farhitnow. The 6f bisect will name it. No =off proof was run here: this is a code read, not a golden run.
