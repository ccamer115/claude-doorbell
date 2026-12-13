# CRV17B item 4: poseskip_v70 (HitRigV63 skips joint writes when nothing changed). Fiction: a video game.
Base: main 8d973774 + CRV17 stack (no overlap: hitrig.gd is touched only here). Godot 4.7.2 Linux headless, cloud. Nothing pushed.
Switch **poseskip_v70**: default ON in `data/v70/poseskip.json`; env `REACH_POSESKIP_V70=off` wins (PLAY_SAFE.bat). Reader `fps/v70/poseskip/poseskip.gd`.

## Diagnosis (read in code)
`soldier.gd:485` calls `HitRigV63.pose()` every physics tick for every soldier not riding, unless hitlod_v66 skips him. hitlod_v66 is OFF in data ("a design call: OFF until Costa rules"), and even ON it poses every tick within hitlod_near_m 250 m. `pose()` writes ~11 joint transforms (hips, 2 legs, 2 shins, torso, head, 2 arms, 2 forearms). Each write re-propagates to the Area3D hit boxes under it, which pushes their transforms to the physics server. At 200 soldiers that is ~2,000 writes a tick.
`pose()` is a pure function of the soldier's sim state (crouch, aim_dir, look_dir, yaw, velocity, speed_now, motion.acc, raise, model scale) plus data read once. A soldier whose state did not change since his last pose (standing, crouched in cover, waiting, dead-still guards) gets the exact same joints written again.

## Fix (exact, not an LOD)
With the switch on, `pose()` builds that state as a key. If it equals the key of the rig's last full pose, the joints already hold that pose, so it returns without writing. It always does the full pose after `copy_drawn()` (seat) and whenever a bench override (`Motion.override`) is live. Hit boxes stay bit-for-bit where the full pose would put them, so determinism and the golden traces are not affected. Going further (an LOD on moving soldiers, i.e. turning on hitlod_v66) is Costa's design call and is NOT done here.

## Gauge `tests/v70poseskip/poseskip.gd` (measured)
Two identical stand-in soldiers (11 parts, a hit box each, knee kit, kit arms), same seeded 600-tick state sequence with still spells; A uses the switch, B always does the full pose.
| Row | ON | red env =off | red `--control=dropkey` (key forgets look_dir) |
|---|---|---|---|
| EXACT: A's boxes == B's, every tick, bit for bit | 0 of 6,600 differ, PASS | PASS | **13 differ (worst 6.4 mm), FAIL** |
| SKIP: >= 40% poses skipped | 519 of 600 (86%), PASS | **0, FAIL** | PASS |
BENCH (info, stand-in rig, noisy cloud CPU, 3 runs): a still soldier 25-41 µs -> 1.6-3.0 µs per tick; a soldier whose state changes every tick pays ~+2-8 µs for the key (28-43 vs 36-37 µs).
**Guessed, not measured:** the share of still soldiers in a real fight (the 86% is the gauge's own sequence). The win is ~30 µs per still soldier per tick (with 100 still soldiers about 3 ms a tick on this CPU), with a small cost on movers. The PC's AIBUDGET 100-soldier run with/without the env var gives the real number (Rule 11).
