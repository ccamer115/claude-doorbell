# S4 spec: native motion + pose for the soldier tick (refill 29, Claude2 cloud, 15 Dec 2026)
Fiction: a video game. Base PC main 40c89b29. The scouting report is R4 (CRV17C/QUEUE_NEXT/R4/README.md): motion + pose is 2.65 ms of GDScript self time per tick at 200 soldiers, 21% of the fight. In the cloud the number is a proxy; the PC row gives the real ms.

## 0. The constraint that shapes the design
Within one physics tick, `director.step` runs `soldier.tick` for each soldier in spawn order. Each tick runs the brain, then motion, then aim, gun and fire, then the hit-rig pose.
- Soldier j (j > i) reads soldier i's NEW position, hit boxes and yaw in the same tick, through its brain's target picks, its fire rays and the physics space.
- So one native call for ALL soldiers after the loop (R4's "step_all") changes what later soldiers see. It **cannot be bit-identical** with today's fight, and the goldens (soldier_trace, wave_schedule) and replay digests would move.
- That is why the work is split:
  - **Phase 1** keeps the order and is byte-identical. It is built and gated: motionfuse_v70.
  - **Phase 2** is the cross-soldier batch. It is a deliberate fight change (think, then move, then act) and needs Costa's OK plus PC fight rows before it can be ON.

## 1. Phase 1: motionfuse_v70 (BUILT, ON)
**C++ (reach_soldier 0.6, `native/reach_soldier/src/motion_fused.cpp`), on ReachSoldierKernels:**
- `double motion_fused(Object s, Object m, Object st_or_null, PackedFloat64Array cfg, PackedFloat64Array args)`.
  - args = `[goal.x, goal.y, cap, dt, SUB_M, slide_scale, walk 0/1]`.
  - It reads s.rotation, s.velocity and s.global_position through the engine's native accessors. It reads move_goal, look_dir and turn_dps from s; path_rem, yaw_rate, acc, clamp_a, gait_cls, gait_dwell and store_slot_v66 from m; and p and last_world from st.
  - It builds the same 19 legs inputs and 13 walk inputs that cpp.gd legs_in and walk_in built, with the same float widths.
  - It runs the existing legs_walk or legs_core.
  - It writes every field legs_apply and walk_apply wrote: rotation.y, velocity, yaw_rate, faced_travel, acc, clamp_a, gait, m._pre, st.p, st.last_world, st.blocked_by, st.blocked_n and global_position. It also writes the store pose, as before.
  - It returns sp_prev0.
- `bool fused_walked()`: whether the C++ walk placed the soldier.
- `PackedFloat64Array fused_take_stats()`: [legs_calls, walk_calls, map_steps, slides, blocked, worst_dy] since the last take.
- `set_control(4)`: a gauge-only 1e-6 rad yaw drift.

**GDScript (`fps/v70/motionfuse/motionfuse.gd`):**
- `usable()`: the C++ legs are on, not in the shadow check, and the switch is on.
- `run(m, s, goal, cap, dt)`: replaces the legs_in, walk_in, legs_walk_run, legs_apply and walk_apply chain in motion_sim._sim_step.
  - The walk gate's tick-constant part is checked once per physics frame per director: floorwalk on, desert nav with a kernel, no controls, Bastion nav_on. That part used to cost several load() calls per soldier.
  - The per-soldier part (FloorWalk.state, MAP mode, the Mammoth or Bastion floor) runs in walk_in's order, so the side effects are the same.
- `flush()`: one call in director.step after the soldiers. It moves the counters into DesWalk.stats and Cpp.stats, so gauges read the same totals.
- Fallback: a library without `motion_fused` (reach_soldier 0.5 or older), the switch off, or the shadow check means exactly the old path.

**Proof (cloud, 40c89b29 rig with the baked desert nav and soldier stand-ins):**
- FUSE-SAME: in the 200-soldier fight (R4 des_skirmish, seed 2, 20 s window), a per-tick SHA-256 over every soldier's position, yaw, velocity, alive and hp is identical ON vs OFF. legs, walk and map_steps counters are identical too.
- Red: a 1e-6 rad drift turns it red. The old 0.5 library falls back, and its digest is the same as OFF.
- Timing: see HANDBACK.md (3-round ABAB, Motion.prof_us).

## 2. Phase 2 (SPEC ONLY): the cross-soldier batch + hit-rig pose in C++
Goal: remove the remaining per-soldier GDScript in motion + pose. R4 estimates about 2.1 ms saved at 200 soldiers. The largest single item is hitrig.pose (0.36 ms self).
- **Tick phases (director.step):**
  - A: for every soldier, tick_think (brain, BayExit, crouch/capsule, crew ride), plus the motion pre-part (cover goal, _path_cap), which writes goal and cap into the soldier store (new SoA columns: goal_x, goal_z, cap, dt_scale, walk_ok).
  - B: one call, `ReachSoldierStore.motion_all(kern_by_nav, cfg)`. It runs legs (+ walk) for every slot with walk_ok and writes pose, velocity, yaw and the motion state into store columns. The motion state (yaw_rate, acc, clamp_a, gait_cls, gait_dwell, faced_travel) moves INTO the store, so GDScript reads it only where something draws it.
  - C: `ReachSoldierStore.apply_nodes(nodes)`: native set_global_position, set_rotation and set_velocity per node. The node array is cached and rebuilt only when soldiers change.
  - D: for every soldier, tick_act (aim, gun, fire), then `ReachPose.pose_batch(...)` for the hit rigs. ReachPose already exists (pose.cpp, 1,013 lines, 0 callers) and needs a joint-equality check against hitrig.pose.
- **What changes:** brains and shots see everyone's start-of-tick positions instead of the "earlier soldiers already moved" mix. The result no longer depends on spawn order, which arguably improves Determinism. Hits land on boxes posed after everyone moved.
- **Gates before ON:**
  1. Kernel equivalence: motion_all on N slots equals N motion_fused calls, bit for bit (tests/v70motionfuse kernel row).
  2. pose_batch joints equal hitrig.pose joints, bit for bit.
  3. Fight equivalence by statistics, not bytes: 10 seeds x 200 soldiers, kills/shots/hit% within the noise of 10 seeds of today's order (the AIBUDGET table).
  4. Re-record the goldens (soldier_trace, wave_schedule), with Costa's OK, because it is a fight-feel change.
  5. PC AIBUDGET 200 frame row: p99 better than phase 1.
- **Effort:** L (2-3 days with the PC rows). Switch motionbatch_v70, PLAY_SAFE off line, red = phase B skipped (bodies don't move = MOVE row FAIL).

## 3. PC rows (phase 1)
- **MF1, DLL:** swap in reach_soldier 0.6 (crashtrail + joinerai + motionfuse, built in the cloud: dll/), then `native_stamp.py check .`.
- **MF2, equality:** `GODOT=<console exe> tests/v70motionfuse/run.sh 200 60` in Git Bash.
  - Pass: FUSE-SAME PASS.
  - Red: `REACH_MOTIONFUSE_CONTROL=drift` FAILs.
- **MF3, frame:** AIBUDGET-DESERT 200 soldiers, 120 s, ON then `REACH_MOTIONFUSE_V70=off`. Record frame mean/p99 and director soldiers ms. Pass: ON is no worse than off.
- **Goldens:** 6/6 SAME expected, because the fight is byte-identical.
