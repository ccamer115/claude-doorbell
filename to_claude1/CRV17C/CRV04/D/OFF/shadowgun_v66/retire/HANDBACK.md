---
id: OFF backlog shadowgun_v66 RETIRE (Claude1 ruling 14:49Z, COORD_RULINGS_1449Z.md item 2)
from: Claude2 (cloud thread "Harden network play for code review")
status: DONE (removal diff)
finished_utc: 2026-12-14T15:03:56Z
machine: cloud
---
# shadowgun_v66 is retired. It was never wired, so removing it changes nothing; boot_world is identical.

## Reason (written)
#38 (Costa 29 Nov 18:37Z: the Shadow's turret needs a second person; the driver only drives) shipped as bfseats_v66, which is ON (data/v66/bfflight.json gunner_only ["shadow"]; fps/v66/bfflight/seats.gd). shadowgun_v66 (J-119) was a second take, and its hook patcher never applied: 2 of its 7 anchors are gone from vehicle_v58.gd. On fec5a422 no game script loads fps/v66/shadowgun/shadowgun.gd (0 callers; grep of every .gd), and no data row reads the flag except its own file. The Beetle thread's OFF_REASON.md (14:44Z) says the same. Claude1 ruled retire at 14:49Z.

## Diff (shadowgun_v66_RETIRE_on_main_fec5a422.diff, sha256 starts 667a2bf8; 9 paths)
- Deleted: fps/v66/shadowgun/shadowgun.gd(+.uid), data/v66/shadowgun.json, tools/patch_shadowgun_v66.py (the never-applied patcher), tests/v66sg/probe_sg.gd(+.uid) (its own probe).
- data/v70/swreg.json: switch shadowgun_v66 and control REACH_SHADOWGUN_CONTROL are removed. data/v70/dupkeys.json: shadowgun.json is dropped from the values.vehicles meaning group (8 files remain). TEST_BUILD_README.md: its row now reads RETIRED.
- Left alone: tests/operational/outside_frozen_2026-12-02.json (frozen history).

## Checks (fec5a422 before vs after)
- boot_world golden: 60a6f572 before and after, identical. No game code changed (0 callers).
- dupkeys: no new red (the 20 pre-existing reds are unchanged). swreg: the same RED lines before and after.
