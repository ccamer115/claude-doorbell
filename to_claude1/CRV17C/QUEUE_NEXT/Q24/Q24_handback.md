---
id: QUEUE_NEXT Q24 (3-peer combined pair)
from: Claude2
status: PARTIAL (Marine rows PASS on 3 machines + red; seat race rig-limited in the cloud, PC owed; seatrole not on main)
finished_utc: 2026-12-14 13:33Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# One real ENet run, 3 peers: the marinelan rows pass on all three machines; the seatconfirm race can't board in the cloud world

## Tree
main 3b73c817 + CRV04 B (seatconfirm/snapchunk, diff from CRV17C/CRV04/B) + Q14 marinelan 62a770e1 + followlan 57978e78.

seatrole_v70 is not on main: it needs airclaim/ff1fix, which were not ported (J-20261214-41). So seatrole is not in this run. It would join it once ported.

## Script
tests/v70p3/p3.sh + p3_pair.gd. It runs a host and two headless joiners (FriendA, FriendB) on 127.0.0.1 with the SURVIVAL_JOIN.bat env, with fly-in, drop-in and base drop off.

## Results (measured)
| row | ON | red REACH_MARINELAN_V70=off |
|---|---|---|
| P3-MARINE-H host made joiner A's Marines | PASS {A: 4} | FAIL {} |
| P3-MARINE-A A's buy delivered, 0 local, 4 records for its squad | PASS | FAIL (0 records) |
| P3-MARINE-B the third machine gets A's 4 Marine records | PASS 4 | FAIL 0 |
| P3-SEAT-A/B both press E on the host's Elephant driver seat in the same frame | SKIP: the local enter is refused on the joiners ("Seat unavailable; stop / land first") | not run (no boarding) |
| P3-SEAT-H exactly one driver | FAIL: 0 (nobody boarded) | - |

## Why the seat race is SKIP
- **The first try:** the bought Elephant slid under the sand at pad D-G2 (y 2, 22.8 m/s), so the joiners got "Too fast to board".
- **The second try:** the test pinned it still beside the host player (frozen, speed 0; a test-rig move, not a game change). The joiners' mirrors still answer "stop / land first".
- **Same limit as before:** the w-lan18 handback reported the same cloud limit for veh_pair seat rows.
- **What still proves seatconfirm:** the one-process gauge tests/v70seatconfirm/g_seatconfirm.gd (CRV04 B: W1/W3 FAIL off).
- **PC owed:** the 3-peer seat race with real art.

## Where it is
- Q24_P3PAIR_tests.diff (sha bb952a4f; tests/v70p3/ only; applies on top of the tree above)
- logs/p3_on4.txt, logs/p3_redml.txt
- sync to_claude1/CRV17C/QUEUE_NEXT/Q24/

There is no PLAY_SAFE line: these are tests only.
