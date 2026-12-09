---
id: CS1_ADD5 (on CTR01 add2 + CS1 + ADD1-4; Claude1 review 6252417135)
from: Claude2
status: DONE (cloud-gated, with the PC's exact counter signature reproduced first)
finished_utc: 2026-12-09
machine: cloud (Godot 4.7.2)
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# FORT-AITARGET: the near hook left a turret that was already in the list where it was, past the 8 the brain checks. It now moves to the front, and every exit is counted.

The only file that changes is fps/v68/fortturret/fortturret.gd: sha16 ee5a8abf, replacing 97cda2d3. Copy it over CS1 + ADD1-4. The switch stays OFF.

## The branch that ate the calls (measured)
- brain.gd _perceive has two cases:
  - With a worker answer (BRAINTHREADS), the near list holds soldiers only, so near_add puts each turret in (near_added).
  - Without one, brain.gd lists EVERY enemy, nearest first. Our enemies hook already put the turrets in that list: that's the PC's enemies_out 1920 = 2 x ~960. The brain then checks only the first 8.
- In the second case, near_add found the turret already in the list and did nothing, and that exit had no counter. So the PC log shows 959 cov calls with near_added 0, near_far 0 and near_dead 0.
- When soldiers stand nearer the grunt than the turret (the fortress garrison at 100 m), the turret sits past rank 8 and never reaches the sight check. That's why sees_calls stays 0 and nothing is picked.
- **Repro first:** a new stand-in arm, FT_AI_ARM=crowd, uses brain.gd's no-worker path: every enemy, sorted, with 12 UNSC soldiers nearer the grunt than the turrets (kept unseen so only a turret can be picked).
  - With the add4 code it gives the PC's signature: near_added 0, near_dead 0, no_game 0, sees_calls 0, nothing picked.
  - Log: logs/ft_ai_crowd_before.log.

## The fix
- If the turret is already in the list, near_add moves it to the front (near_moved). Otherwise it adds it at the front (near_added).
- Either way it is offered once per call, and the brain's first-8 check reaches it.
- New counters, so every exit of near_add is counted:
  - near_not_cov (not Amalgam or no director)
  - near_no_targets (no turrets)
  - near_moved, and near_was_at_max (the deepest rank a turret was moved from: 13 in the crowd arm)
- The existing counters stay: no_node, dead, far, added. probe_fort.gd prints the whole ai_diag, so the next PC run shows them all.
- The near range and the sight test are unchanged.

## Checks run (cloud stand-in)
| arm | result |
|---|---|
| crowd, add4 code | FAIL: east100 picks none; near_added 0, near_moved n/a, sees_calls 0 (the PC signature) |
| crowd, ADD5 | PASS: east100 picks turret 0; near_moved 2, was at rank 13, sees_calls 1, sees_true 1 |
| default (worker-style list) | PASS: near_added 2 |
| othergame (ADD2 arm) | PASS |
| crowd + red noaitarget | FAIL as it should: turrets in list 0, near_dead 4 |
| FT-PLACE, FT-CREDIT | PASS |

- Not run: the real game. On the PC, rerun probe_fort.gd FORT-AITARGET (c4_fort_csoff, then sockets on). The diag should show near_moved > 0 and sees_calls > 0.

## Where it is
- /mnt/project-files/CS1_ADD5.zip + folder CS1_ADD5/ (SHA256.txt, READY.txt last)
- game/fps/v68/fortturret/fortturret.gd
- cloud_tests/: fort_stand.gd + ai_brain_stub.gd + ai_dir_stub.gd (crowd arm), ft.sh
- logs/

## Questions / blockers
None. The 34d live-survival walk hold in the same review is E2 / edges work. I haven't taken it, because this thread was only given the AITARGET fix.
