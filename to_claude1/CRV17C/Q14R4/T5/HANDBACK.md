# T5 (Claude1 refill 4): signal, timer and tween leaks on the review stack. 2026-12-14 ~17:50Z, Claude2 cloud, Hawkmoth thread. Fiction: a video game.
Result: NO LEAK FOUND in what the cloud can run. Nothing in game code changes, so there is no new switch and no PLAY_SAFE line. Delivered: a leak gauge with a red that fails on purpose (tests only), plus the scan and its findings. One PC row is owed (troops).

Tree: fec5a422 + REVIEW_STACK_on_fec5a422.diff (row 125) + REVIEW_STACK/vff_fix 01-05. Stand-in glb/png files and copied r16 files let main.tscn and the desert boot.

## Diff
- T5_leaks_gauge_tests_only_on_fec5a422.diff (sha 7a735cf5): new tests/v70leaks/lk.gd + lk.sh. Test-only, so it applies anywhere (checked on bare fec5a422). WARNSCAN GREEN on the stack.
- Run: `GODOT=<godot> LK_S=600 LK_EVERY=60 tests/v70leaks/lk.sh <tag>` (exit 0 = PASS). Red: `LK_RED=plant` must exit 1.

## What the gauge does
It boots the desert survival as a LAN host, the same way as tests/v70hostbench, and runs it under --fixed-fps 60 for LK_S game seconds. Every LK_EVERY seconds it records:
- nodes, orphan nodes, objects, resources and live tweens;
- a census of every signal connection in the tree, by emitter class.signal, plus the SceneTree's own signals, counting any connection whose callable is no longer valid.
It judges the second half of the run:
- LK-DANGLE: 0 invalid callables in every sample.
- LK-CONN: no key grows more than 10.
- LK-ORPHAN: orphans grow by at most 5.
- LK-TWEEN: never more than 64 live tweens.
Two debug options: LK_DETAIL=key,... names the target of each connection, and LK_DUMP=1 lists who listens to the window's size_changed.

## Measured (logs/)
| run | result |
|---|---|
| on600 (10 game min, 6 launches) | PASS 4/4, exit 0. Invalid callables 0, orphans 11 -> 11, tweens 0, biggest growth over the second half Window.size_changed +4 |
| red600 (LK_RED=plant) | FAIL 2 rows, exit 1: LK-CONN Window.size_changed +129, LK-ORPHAN 71 -> 121 |
| base900 (15 game min, 10 launches) | nodes 20,334 at the start, 21,207 at the peak, 20,488 at the end (the ships' nodes are freed). Connections 1,572 -> 1,600, invalid 0, tweens 0 |
| dump300 | every Window.size_changed listener is a live node: the Label3D that the engine wires up for each spawned craft, pad sign and HUD control. The +7 over 10 min is new craft and their name labels, not dead listeners |

## Static scan (fps/, sim/, game code)
57 lambda connects, 17 create_timer, 2 create_tween, 0 Timer.new / Tween.new. fps/v70 + sim/v70 have only 3 connects in total, and all are self-freeing (queue_free on a timer or on finished).
For each pattern below I checked whether a dead object could be called, or a connection left on a long-lived emitter:
- Timers whose lambda captures a node: lanveh _board, s4g retry_seat, kerelfall _banner, voices.started, sndpick.thunder, survdrop _gun, session _early_retry, world _on_peer_left, crashobj, wraithfx, desert_map. Every one checks is_instance_valid (or a generation number) before it uses the node.
- Long-lived emitters:
  - tree.node_added in arms_v58: one connection per arms node, with an is_instance_valid read.
  - bodyreg: a guarded singleton.
  - radar walls: an is_connected guard.
  - feel_director: a method of self.
  - surv.blast in strike/node and survend: self methods or lambdas, which Godot drops when self is freed. Measured flat: 2 connections for the whole run.
- Tweens: groundstep (owner-bound, the callback checks the meta) and feel_director (the tween's own node frees itself).
- client_world name label: one connection on the soldier's own model node, freed together with it.
Godot 4 removes a connection when its target object (a method's object, or a lambda's self) is freed. The gauge's 0 invalid callables in every sample confirms nothing outlives its target.

## Not covered (PC row owed)
- In the cloud, landed troops do not live: there is no soldier nav bake, so alive_cov stays 0. The troop spawn/death/despawn path and wave-end cleanup are not exercised. PC row T5-LEAKS-TROOPS, Tue 15 Dec: on the PC tree, run `LK_S=1500 LK_EVERY=100 tests/v70leaks/lk.sh pc_on`, then the red.
- Joiner side (client_world) is not run. Its patterns are covered only by the static scan above.
