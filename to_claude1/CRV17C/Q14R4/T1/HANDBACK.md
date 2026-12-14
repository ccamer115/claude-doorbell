---
id: T1 (QUEUE_NEXT refill 4, self-review riskiest hunks)
from: Claude2
status: DONE
finished_utc: 2026-12-14T17:42Z
machine: cloud
weekly_usage: unknown (threads cannot read Settings > Usage)
laptop_health: na (cloud only)
---
# 25 riskiest REVIEW_STACK hunks reviewed: 2 real bugs fixed, 1 removed-flag gate added, 1 inert Costa-approved bind found
## What was done (measured)
- Rebuilt fec5a422 + REVIEW_STACK in cloud; stack applies clean, 0 script errors on --import.
- Table: REVIEW_25.md (verdict per hunk).
- 01 ff3mfix carry: refused impostor token no longer erases the real player's carried points (row R3b; red seen).
- 02 removed-flag gate: data/v70/removed_flags.json (67 names) + tools/v70/rmflag/rmflag_gate.py; guards the V58 "missing flag = ON" trap.
- 03 airclaim salvo seat: seatrole gauge FAILED on the stack as delivered (A1); fixed, row L5, control env + swreg entry.
- Finding for owner/Claude1: J-97 warthog_rocket salvo_6_heavy bind never runs in game (rover body has no J-97 hook).
## Where it is
/mnt/project-files/CRV17C/Q14R4/T1/: 01_..., 02_..., 03_... diffs (apply in order on REVIEW_STACK; checked on a fresh stack), REVIEW_25.md, logs/, SHA256.txt.
Diff scope: 01 = ff3mfix.gd, g_ff3m.gd; 02 = removed_flags.json, rmflag_gate.py (new files); 03 = swreg.json, airclaim.gd, g_seatrole.gd.
## Checks run (reds included)
- ff3m: pre-fix fix arm FAIL (R3b got 0 want 400); after: fix PASS 37 rows; on/off arms FAIL as designed.
- rmflag: stack PASS; --control=reader FAIL; --control=data FAIL; fec5a422 base FAIL.
- seatrole: stack as delivered FAIL A1; after 03 PASS 16 rows; REACH_AIRCLAIM_CONTROL=salvoseat FAIL; red arm FAIL.
- Gates after diffs: swreg GREEN, dupkeys GREEN, exledger GREEN (505), playsafe_gate GREEN (170), warnscan GREEN (0 new).
- Stack gauges PASS: vsnapchunk, sharecap, tokenbucket, nearmiss, moralebreak, friendreact, hurtswing, aitells, widefront. fogdark = CLOUD-ONLY.
## Ready to fold in on the PC?
Yes: git apply 01, 02, 03 after REVIEW_STACK. No new switches: 01 and 03 change behaviour inside existing ON switches (ff3mfix_v70, airclaim_v70), so their PLAY_SAFE off lines already cover them. Add rmflag_gate.py to the gate list.
## Costa said
none in this thread.
## Questions / blockers
1. warthog_rocket salvo bind: drop it, or port the J-97 hook to the hog (rover) path? Needs a PC look check either way.
## Proposed next job
T4-style sweep of per-tick load() calls (REVIEW_25 row 17).
