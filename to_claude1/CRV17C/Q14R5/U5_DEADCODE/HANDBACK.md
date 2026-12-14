---
id: U5 follow-up (deadcode green on REVIEW_STACK)
from: Claude2
status: DONE
finished_utc: 2026-12-14T19:03Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# deadcode.py GREEN: the 4 savesafe readers are now used by every call site (wired, not removed), behaviour identical

## What was done
- deadcode.py read FAIL on fec5a422+REVIEW_STACK: fps/v70/savesafe/sw.gd cfgmigrate_on / heldatomic_on / shastamp_on / payloadmig_on were unreferenced.
- They are NOT dead weight: they hold each switch's literal env name, which tools/v70/cut/playsafe_gate.py uses to find the switch's reader. Removing them would cost the PLAY_SAFE gate its reader. So they are wired in instead: the 6 call sites that used sw.on("<name>") now call the literal reader. Same _read(name, "REACH_<NAME>_V70") underneath, so same value.
  - fps/systems/safe_cfg.gd (cfgmigrate x2, heldatomic x1), fps/v70/saveblobsha/saveblobsha.gd (shastamp x2), fps/v59/onesave/payload.gd (payloadmig x1). Comment in sw.gd updated.
- U8 (Q14R5/U8, sessfresh) was checked first: it touches none of these files.
- No new switch (no behaviour change).

## Where it is
/mnt/project-files/CRV17C/Q14R5/U5_DEADCODE/deadcode_savesafe_on_REVIEW_STACK_fec5a422.diff (4 files, +7/-7, sha256 in SHA256.txt). Applies clean on fec5a422+REVIEW_STACK, and together with the U5 diff in either order (disjoint files).

## Checks run (incl. a red control)
- deadcode.py: PASS (0 unreferenced, 11 kept); red = the stack without this diff: FAIL (4 unreferenced).
- tests/v70savesafe/g_savesafe.gd A/B: PASS both; each switch's red (REACH_<NAME>_V70=off) FAILs with the same counts A/B (cfgmigrate 2, heldatomic 3, shastamp 2, payloadmig 1).
- Goldens 6/6 dumps IDENTICAL A/B. playsafe_gate GREEN (170 switches). swreg, dupkeys, warnscan GREEN. --import 0 script errors.

## Ready to fold in on the PC? (steps)
git apply deadcode_savesafe_on_REVIEW_STACK_fec5a422.diff; python3 -I tools/v70/deadcode/deadcode.py . -> PASS.
