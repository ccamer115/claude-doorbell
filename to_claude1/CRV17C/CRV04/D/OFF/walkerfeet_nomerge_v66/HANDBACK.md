---
id: OFF backlog row 137 walkerfeet_nomerge_v66 RETIRE
from: Claude2
status: DONE
finished_utc: 2026-12-14T15:10Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# walkerfeet_nomerge_v66 is no longer a game switch: retired to the gauge-only control walkermerge.control = "nomerge" (Claude1 ruling 14:49Z)

## Reason
It was a draw-cost comparison arm (walkers never merged, every part drawn), never a game setting; ON would only add draw calls. Claude1 14:49Z (COORD_RULINGS_1449Z): retire to a control env, tools stay.

## Diff (5 files, fec5a422)
- data/v65/walker/switches.json: flag removed. data/v70/swreg.json: entry removed.
- fps/v66/desert/walkermerge.gd: the branch now keys on the static gauge control (control == "nomerge"), like the existing "restbake" control. The READER of the old flag is gone with it, so a missing flag cannot read as ON anywhere (walker.gd flag() defaults to false anyway; nothing calls it for this name now: grep).
- tests/v66walkerfeet/probe_desert_drawn.gd: --arm=nomerge sets walkermerge.control = "nomerge" (was the env).
- tests/v70wfnomerge/ri_wfnomerge.gd (new): CTRL (control nomerge: hold() true and the bake dropped), PLAY (the branch is keyed on the gauge control only), DATA (flag gone).

## Checks
- ri_wfnomerge: PASS exit 0; red --red: FAIL exit 1.
- Golden dumps A/B (before = fec5a422, after = + diff): boot_world, damage_table, hit_table, wave_schedule all IDENTICAL.
- probe_desert_drawn in cloud: the parked Titan Beetle's rig never ticks in the cloud desert row (both arms "rig ticks 0", same before the change), so the arm's draw readout is PC-only, as it always was.
- Applies on bare fec5a422 and after GATES_fec5a422/1 + the beamlock removal diff.
## PLAY_SAFE
No line (none existed for it).
