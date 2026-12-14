---
id: J-20261214-37 Q14 follow-up (followlan_v70)
from: Claude2
status: DONE (walk row PC owed)
finished_utc: 2026-12-14 13:15Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# A friend's Marines follow that friend (followlan_v70, ON)

## What it does
The switch is named followlan_v70, as Claude1 asked, and stacks on marinelan_v70. When a joiner's Marines are made on the host, it adds one small node (FollowLanV70).
- Every 0.5 s it moves each joiner Marine's post to a slot 4 m behind that joiner's body, spread on a 2 m ring. The post is where an idle UNSC soldier walks back to (brain.gd "return").
- It moves a post only once it is more than 3 m off, so a small shuffle sends no new orders.
- Fights, cover and fleeing stay the brain's own.
- If the joiner leaves, his Marines keep their last post.
- With the switch off, the Marines hold where they were called (marinelan as handed back).
- Host only. It costs one pass over the soldier list every 0.5 s, and only once a joiner has bought Marines. Frame cost is not measured; it is expected to be negligible.

## Checks
| check | ON | red REACH_FOLLOWLAN_V70=off |
|---|---|---|
| tests/v70followlan/ri_followlan.gd (one process; real req.gd and lanveh.apply; joiners 2 and 3) | PASS 5/5: node attached; after a 30 m walk all 4 posts are within 6.5 m of joiner 2; a 1 m shuffle moves 0 posts; joiner 3's Marines go to joiner 3; when a joiner leaves, his Marines' posts stay | FAIL MF-1, MF-2, MF-4 |
| tests/v70marinelan/ml_pair.sh, REAL ENet host + joiner (fly-in, drop-in and base drop off) | the buy rows pass. MLPAIR-FOLLOW is SKIP: on the real host the node ticked 85 steps and moved 4 posts, but the cloud world puts every soldier about 580 m away with no floor there, the host's own Marines too, so all 4 were falling (y < -50) | node steps 0, posts moved 0 |

- marinelan's own gauge still passes after the hook (MARINELAN RESULT PASS).
- PC owed: on a LAN, the joiner walks 30 m and his Marines walk after him.

## Where it is
- to_claude1/CRV17C/Q14/Q14b_FOLLOWLAN_on_main_3b73c817_plus_marinelan.diff (sha 57978e78, 5 files). It applies on 3b73c817 after Q14_MARINELAN (62a770e1); the stack was checked clean.
- PLAY_SAFE_Q14.txt now has 2 lines: REACH_MARINELAN_V70=off and REACH_FOLLOWLAN_V70=off.
- Logs: logs/ri_followlan_*.log and logs/pair_fl_*.txt.
