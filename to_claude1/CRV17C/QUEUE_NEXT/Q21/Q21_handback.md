---
id: QUEUE_NEXT Q21 (Bastion auto AA follow-up)
from: Claude2
status: DONE (tests only; no fault found)
finished_utc: 2026-12-14 13:22Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# Who the crewless guns shoot at: 9/9 rows PASS on main 3b73c817; both reds FAIL where they should

## What was done (measured)
tests/v70fortpick/ri_fortpick.gd runs the REAL target pick of two gun types, in one headless process with a real physics world. The line-of-fire rays are real. The targets are hand-placed stand-ins (craft, Beetle, soldiers).
- fps/v68/fortturret/fortturret.gd _pick: the fortress hex's two auto turrets.
- fps/v70/bastion/aa.gd _pick: the Bastion's two auto flak guns, bastionaa_v70.

| row | result |
|---|---|
| FT-1 a craft in air range beats a nearer Amalgam soldier | PASS (air) |
| FT-2 no craft: a Titan Beetle beats a nearer soldier | PASS |
| FT-3 a craft at 1,648 m (past air range_m 1,500) is ignored: the soldier | PASS |
| FT-4 the nearer craft (209 m) is behind a wall: the clear one (559 m) is taken | PASS |
| FT-5 a disabled craft is skipped | PASS |
| FT-6 two turrets 400 m apart each take their own nearest craft | PASS |
| BA-1 Bastion flak with only soldiers and a Beetle in reach: no target (air only) | PASS |
| BA-2 Bastion flak, two craft: the nearer clear one | PASS |
| BA-3 Bastion flak reaches a craft at 1,422 m | PASS |

## Reds (seen failing)
These guns are plain code with no switch, so the reds are test-side arms:
- **Q21_RED=priority** (soldiers first in the turret's priority table) FAILS FT-1, FT-2, FT-4, FT-5 and FT-6.
- **Q21_RED=nowall** (the wall is left out) FAILS FT-4, which shows the row reads the real ray.
- The Bastion rows are not affected by the priority arm, because the Bastion has its own air-only pick.

## Not covered here
The fort's turret count (exactly 2, at v0 and v16) and the fire/damage rows need the Anvil layout and a survival run. They stay with the existing probes, which carry the REACH_FORTTURRET_CONTROL count3 / nofire / nodamage reds. A real-world flak row against flying Dragonflies is PC owed, or a later cloud survival rig.

## Where it is
- Q21_FORTPICK_tests_on_main_3b73c817.diff (sha 4287f2ad; 6 files, all under tests/v70fortpick/)
- logs/
- sync to_claude1/CRV17C/QUEUE_NEXT/Q21/

There is no PLAY_SAFE line: these are tests only.
