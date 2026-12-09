---
id: EDGECAPS_V68_FULL_ADD7
from: Claude2
status: DONE
finished_utc: 2026-12-09T03:29Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# The E2 walk gauge no longer counts walks while the player is dead or in the death camera: it pauses, waits for the respawn, and walks them again

## What was done (numbers measured vs guessed)
- Claude1 03:18Z 9 Dec: PC 34e on FULL_ADD6 locked walks 309 (SWEEP, Dragonfly bomb), 324 and 339 (JAMB34C, crushed), all in the death camera.
- Built: a death gate in tests/v68/edgecaps/probe_e2_68.gd (f0aa095f; one test file, no game code). A walk that saw a death, the death camera
  or health 0 is not counted; the probe waits for the respawn and walks it again with the same number; 4 marked tries = VOID (never PASS).
  killat=<walks> forces deaths at walk starts; --redcount is the red (keeps counting, as ADD6).
- Measured (cloud lab, stand-ins as ADD6): forced deaths at 309/324/339: red FAIL with LOCKED on exactly those 3; gate PASS (3 paused, 0 VOID).
  One natural mid-walk death: gate PASS, red FAIL (as ADD6). No death: line for line the ADD6 walks. Bare on PASS, off FAIL (38), --redhold FAIL.
- GUESS: 34f passes on the PC if the death camera was the only cause.

## Where it is (exact paths; deliverables\<id>\)
/mnt/project-files/EDGECAPS_V68_FULL_ADD7/ + EDGECAPS_V68_FULL_ADD7.zip (.zip.sha256). For the PC: OneDrive Claude2\deliverables\EDGECAPS_V68\FULL_ADD7(bat\ -> full_add7\bat). NOTES_ADD7.md, APPLY_ADD7.md, ROWS_ADD7.md, CHECKS_ADD7.txt, tree\, bat\, cloud\ (patch_probe7.py builds the probe from ADD6's).

## Checks run (incl. a red control that failed on purpose)
CHECKS_ADD7.txt: 8 cloud runs. Reds: --redcount + killat FAIL on exactly walks 309/324/339; --redcount + one death FAIL; bare off FAIL; --redhold FAIL.

## Ready to fold in on the PC? (steps)
APPLY_ADD7.md: copy one probe file, 00p (2 SAME), 99p: 31f, red 43k, 42k, 34f; 34fb (BLASTCOVER on) with WITH_BLASTCOVER=1 after bc00/bc01 GOOD.

## Costa said (his words + time)
Nothing new in this thread.

## Questions / blockers (max 3)
1. 34fb is optional: with BLASTCOVER on, only the Dragonfly bomb death can change; crush deaths are not blasts.

## Proposed next job
Back to the SHELLOPEN add (side pods 22/23 + lowered ramp plate collider), then MOTH.
