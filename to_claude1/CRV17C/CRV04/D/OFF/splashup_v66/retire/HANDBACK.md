---
id: OFF backlog splashup_v66 RETIRE (Claude1 ruling 14:49Z, COORD_RULINGS_1449Z.md item 2)
from: Claude2 (cloud thread "Harden network play for code review")
status: DONE (removal diff)
finished_utc: 2026-12-14T15:03:05Z
machine: cloud
---
# splashup_v66 is retired: 7 files, behaviour identical, boot_world identical.

## Reason (written)
splashup_v66 (J-101, 29 Nov) was the first try at playtest #65 (tank-shell splash "a little bit more"), with UNRATIFIED x1.25 guesses. #65 shipped as splashup_v67 (fps/v67/s4fix, ON). splashup_v66 has been OFF in data since it was born, and turning it on would stack a second, unreviewed +25 %. The Beetle thread's OFF_REASON.md (14:43Z) says the same. Claude1 ruled retire at 14:49Z.
Data-row check (as asked): its only readers were fps/v66/splashup/splashup.gd, through on() and its own data file; no other data row reads the flag. With the flag false, rounds(), crew() and spec() returned their input unchanged, so removing them changes no value.

## Diff (splashup_v66_RETIRE_on_main_fec5a422.diff, sha256 starts 1f2222f2; 9 paths)
- Deleted: fps/v66/splashup/splashup.gd(+.uid), data/v66/splashup.json, tests/v66sp/probe_sp.gd(+.uid) (the switch's own probe; it was never run).
- fps/v61/veh/shell.gd: apply() and crew_gun() return V61's row directly, and the preload is gone. fps/v58/vehdmg_v58.gd shell_spec() returns the row directly.
- data/v70/swreg.json: the entries for switch splashup_v66 and control REACH_SPLASHUP_CONTROL are removed. data/v70/dupkeys.json: the values.actors group (splashup vs bulltrack) is removed, because it now has one file.
- Left alone: tests/operational/outside_frozen_2026-12-02.json, a frozen 2 Dec snapshot that records history.

## Checks (fec5a422 before vs after)
- boot_world golden: 60a6f572 before and after, identical.
- tests/v70airclaim/ri_airclaim.gd: it calls the real VehDmg.shell_spec on the Scorpion shell, and every AIRCLAIM line is identical before and after (PASS).
- dupkeys: the 20 pre-existing reds on fec5a422 are unchanged (the DUPKEYS diff fixes those), and no new red. swreg: the same RED lines before and after (stormq, tankfp, zkeepsink unregistered: pre-existing).
- PLAY_SAFE: drop any REACH_SPLASHUP_V66 line (none in the MONDAYSTACK2 bat).
