---
id: QUEUE_NEXT Q15 (refill 13:10Z)
from: Claude2
status: DONE
finished_utc: 2026-12-14 13:45Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# Unit gauges for the 5 least-tested v70 switches: all 5 PASS ON, and each FAILS with its own switch off

## How the 5 were picked (measured on main 3b73c817)
I took every v70 flag that is ON in data/v70/*.json (91 switches) and counted the files under tests/ that name the switch or its REACH_ env. Five had no test at all:
- tokenkick_v70
- ctlrole_v70
- flyhitch_v70
- sootshare_v70 and perid_v70: the one "test" hit for each was its data file, not a test.

No game code changed. This is tests only: one new folder, tests/v70gauge5/.

| switch | gauge | ON | red (REACH_<NAME>_V70=off) |
|---|---|---|---|
| ctlrole_v70 (host-only orders taken only from the host) | ri_ctlrole.gd: REAL session.gd _dispatch with hand-built WELCOME/ROSTER packets | PASS 4/4 | FAIL CR-1/2/3: a non-host WELCOME sets my_id 42, a rogue ROSTER replaces the roster, the host accepts a WELCOME |
| tokenkick_v70 (a machine back on a new link drops its silent old link) | ri_tokenkick.gd: REAL T_HELLO on a host with heldtoken | PASS 3/3 (old silent link dropped, the name "Friend" kept, a live twin not kicked) | FAIL TK-1/2: the old link is kept and the new one is named "Friend 2" |
| flyhitch_v70 (fly-in first-tick hitch) | ri_flyhitch.gd: REAL flyin.gd _warp / _resync_parked, measured by the physics server's collision-pair count with 400 boxes on a 4 km line | PASS 3/3: a plain teleport makes 400 pairs (rig check), _warp makes 0 pairs, a parked body is resynced | FAIL FH-1/2: _warp makes 401 pairs and 0 bodies are resynced |
| sootshare_v70 (one soot material per source and k) | ri_sootshare.gd: REAL crash mgr.gd _soot on 2 wrecks | PASS 4/4: 1 copy for 2 wrecks, shared, darkened; another k gets its own copy; the source is untouched | FAIL SS-1/2: 2 copies, not shared |
| perid_v70 (a craft's own stall row) | ri_perid.gd: REAL stallflight own_stall_mps with _cid left on another craft | PASS 3/3: hawk 50 while the falcon was stepped; falcon 40 | FAIL PI-1/2: the hawk reads 40 and the falcon 50 (the last craft stepped) |

Honest limit: in FH-2 the off arm also shows 0 pairs on the first live step, so its red is "0 bodies found". The sweep itself is shown by FH-0 and FH-1.

## Where it is
- Q15_GAUGE5_tests_on_main_3b73c817.diff (sha 3c84e5dc; 6 files, all under tests/v70gauge5/; git diff --git lines checked)
- logs/ri_<switch>_on.log and _off.log
- sync copy: to_claude1/CRV17C/QUEUE_NEXT/Q15/

## Ready to fold in on the PC?
git apply. Add the 5 lines `godot --headless --path . -s res://tests/v70gauge5/ri_<name>.gd` (exit 0 = PASS) to the rule checks. There is no PLAY_SAFE line: these are tests and no switch changed.
