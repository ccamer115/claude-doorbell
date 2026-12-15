# JOLT71: why Jolt failed PC row 7.1, and the fix (03:48Z 15 Dec, cloud, 11273cdc+v7a)

Two switches, both ON: **joltbody_v70** (closes the slowdown) and **goldenengine_v70** (closes the flight_tape red).
Diff: jolt71_joltbody_goldenengine_on_11273cdc_v7a.diff (sha256 8c629b075244). It applies clean on 11273cdc+v7a and touches different swreg lines from ORBITAL.
PLAY_SAFE: PLAY_SAFE_add.txt. PC row: tests/v70joltbody/PC_ROW_JOLT71.bat (Windows; copy also in this folder) or PC_ROW_JOLT71.sh (git bash); pass criteria are in their headers.

## 1. des_skirmish 100 soldiers slower on Jolt
- Cloud reproduction, same seed and 1919 frames, two runs each:

  | Engine | Frame | Physics server step |
  |---|---|---|
  | Godot Physics | 5.78 ms | 0.11 ms |
  | Jolt | 6.24-6.35 ms | 0.31 ms |

  Measured with stamp nodes at the start and end of the physics pass. The script physics pass costs the same on both (4.6-4.9 ms).
- Body census: the only physics objects in the skirmish are 101 CharacterBody3D (100 soldiers + the player). There are no RigidBodies, no Areas and no CCD, so sleeping doesn't apply. The ground lives in server RIDs.
- Micro-bench (bench/), 100 capsules moved by position every tick over a height map, us per tick:

  | Body | Godot Physics | Jolt |
  |---|---|---|
  | Kinematic (CharacterBody3D) | ~65-75 with an empty mask, 226 with a mask | 337-347 (mask has no effect) |
  | Static | 48 | 75-79 |

  So Jolt pays ~3 us a tick for each moved kinematic body. Setting it through the server or through the node costs the same.
- The floor walk places every soldier by position every tick, so its body never needs a kinematic push. Soldier hits are tested by soldier_hits.gd, not by physics.
- **Fix, joltbody_v70:** on the Jolt engine only, each soldier's body RID runs in BODY_MODE_STATIC.
  - Checked on Jolt, these behave the same: move_and_slide (isolated test: same path, floor and contacts), rays, shape queries, Area3D overlaps.
  - Godot Physics is left alone. Its Area3D does NOT see static bodies (tested), so the switch does nothing there.
- **Result (cloud, Jolt):**
  - Physics step 0.31 -> 0.11 ms, frame 6.24-6.35 -> 5.80-5.81 ms, which equals Godot Physics (5.78).
  - DESWALK gauges are identical. soldier_trace, hit_damage and boot_world dumps on Jolt are identical with the switch on and off (one parallel boot_world run flaked; the serial runs are identical).
- **Gauge** tests/v70joltbody/jb_gauge.gd (run in the Jolt copy): JB-STATIC, JB-RAY, JB-AREA, JB-SLIDE, JB-COST 5/5 PASS. Red REACH_JOLTBODY_V70=off: FAIL JB-STATIC. In the Godot tree it exits 3 (set-up stop).

## 2. flight_tape drift from tick ~540
- Reproduced in the cloud. The Godot dump equals the PC golden exactly. The Jolt dump is exact through tick 510, 0.28 m off at 540 and 1.9 m off at 720.
- Jolt is deterministic: two Jolt runs are identical.
- First difference, tick 17: the Drawbridge settles on the pad 0.6 mm higher on Jolt. That is Jolt's resting gap; an isolated capsule rests 0.8 mm higher too. The difference stays a constant 0.06 mm through the climb and turn.
- What grows it, tick ~531 (frame 738): the hover stand-in (cp66 proxy, 4 boxes) grazes the sand while descending at 9 m/s.
  - Godot Physics reports the contact on every tick (the body rests 0.2 mm inside the margin), and each contact tick bleeds lateral speed (17 -> 11 m/s in 6 ticks).
  - Jolt reports it every other tick (the body rests just outside), so the craft keeps more speed: 1-2 m further after 3 s.
  - There is no solver, substep, restitution or CCD involvement, because the craft is a CharacterBody3D.
- This is contact semantics that differ between engines, not a bug in either. A golden is a baseline for one engine.
- **Fix, goldenengine_v70:** when the tree boots Jolt (override.cfg or project.godot), run_golden.py judges and records the engine-sensitive tests (flight_tape only) against tests/golden/data/jolt/. The other 5 goldens stay shared.
  - tests/golden/data/jolt/flight_tape.json comes from the cloud Jolt run.
  - Gauge tests/v70goldenengine/ge_gauge.py: 4/4 PASS. Red =off: FAIL GE-JOLT, GE-SPLIT.
- Play-feel note for Costa: on Jolt a Drawbridge that scrapes its belly on the sand loses less speed than on Godot Physics. Nothing changed for that; it is worth a look in a Jolt play session.

## Gates
swreg GREEN, dupkeys GREEN, warnscan GREEN, playsafe GREEN (242 switches, both new ones OK).

## Cloud limits
- Cloud timing is a readout. The PC row is the timing that counts.
- run_golden refuses cloud runs because of stand-in script errors, so the goldens were compared as raw dumps.
- The PC should run self-test flight_tape on Jolt, and re-record if its Jolt dump differs from the cloud one.
