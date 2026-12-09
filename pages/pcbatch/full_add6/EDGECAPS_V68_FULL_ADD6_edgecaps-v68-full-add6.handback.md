---
id: EDGECAPS_V68_FULL_ADD6
from: Claude2
status: DONE
finished_utc: 2026-12-09T01:29Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# The live-survival walk hold is very likely the 7 s death camera; ADD6 logs it on the PC (34e), tests it (34u, red 41r) and runs the proof row 34p

## What was done (numbers measured vs guessed)
- Measured (PC logs, EDGECAPS_ADD5_PC_logs.zip sha 0a223411): 34c and 34d ran the same survival game line for line; Firebase Command fell at 16:12
  (Titan Beetle 1) in both; the locks came after it, in the late walks (34c one 8-of-8 walk, 34d one 8-of-8 SWEEP walk + JAMB34C 6 and 8 of 8);
  34s (survival off) clean. The game prints no line for a player death.
- Read in the master code (cloud/pc_read/code_read.txt): a death starts deathcam_v66 (on in 34d's env, 7 s); while it runs demo.gd gives the body
  cmd = {}. 7 s = 420 ticks > one 8-direction probe (248 ticks). The two Beetles fired at the player from 116-153 m; Dragonfly bombs hurt the
  player by distance alone (surv.gd _burst, no hull test). GUESS: the player was killed in the cockpit, and the death camera held the body.
- Measured (cloud lab, stand-ins written from that code): one death at survival clock 16:30 gives exactly one 8-of-8 walk, histogram
  {"0":175,"1":72,"8":1} (the PC's: {"0":178,"1":69,"8":1}); a death at 18:03 locks the JAMB34C replay 8 of 8, as 34d. No death: PASS.
- Built: the E2HOLD monitor in tests/v68/edgecaps/probe_e2_68.gd (f16ddd29; one test file, no game code): per-walk time + survival clock +
  health + deaths, game-hold stretches, hits, deaths (last damage), blasts, craft shoves, a tag on every LOCKED line, an E2HOLD LOCKS split.

## Where it is (exact paths; deliverables\<id>\)
/mnt/project-files/EDGECAPS_V68_FULL_ADD6/ + EDGECAPS_V68_FULL_ADD6.zip (.zip.sha256). For the PC: OneDrive Claude2\deliverables\EDGECAPS_V68\FULL_ADD6(bat\ -> full_add6\bat). NOTES_ADD6.md, APPLY_ADD6.md, ROWS_ADD6.md, CHECKS_ADD6.txt, tree\, bat\, cloud\.

## Checks run (incl. a red control that failed on purpose)
Cloud (CHECKS_ADD6.txt): green bare PASS (1120 walks, 0 game-hold stretches); desert stub PASS. Red (geometry, switch off): 38 LOCKED walks, all tagged
"game hold: none". Red (hold, --redhold): before 0, during the death camera 8, after 0 of 8 dead; "the monitor names the hold: yes". ADD5 corner red with
the monitor: CORNER 25, no hold. 34p lab (file aside): 7 none + 1 deathcam. 0 script errors in 11 runs.
PC rows (to run): 31e, red 32e, red 41r, 34e, 34u (death camera off: the cause A/B), 34p (Claude1's proof row).

## Ready to fold in on the PC? (steps)
Test file only (APPLY_ADD6.md): copy the probe, run 00o (2 SAME), then 99o. Claude1 runs it after the AITARGET fix. Nothing to fold into the game.

## Costa said (his words + time)
Nothing new in this thread since 20:41Z 7 Dec.

## Questions / blockers (max 3)
1. If 34e/34u confirm the death camera: should the E2 desert rows run with survival off (as 34s), or should the caps verdict count only the
   "with none" locks of E2HOLD LOCKS? (Claude1's call.)
2. The fix worth building is the damage path, not the hold: blast/Beetle splash that ignores the craft hull (proposal in NOTES_ADD6.md, not built).
   34e's DEATH lines (last damage) will say which path.

## Proposed next job
After 34e/34u: "blastcover_v68" (bomb and Beetle splash respect a closed craft hull), switch OFF, gauge + red, if the deaths come through the hull.
