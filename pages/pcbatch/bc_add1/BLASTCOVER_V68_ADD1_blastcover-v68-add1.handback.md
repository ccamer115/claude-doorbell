---
id: BLASTCOVER_V68_ADD1
from: Claude2
status: DONE
finished_utc: 2026-12-09T05:10Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# Walk-only pieces are no longer blast cover; the E2's hull counts only in shellopen_v68's drawn form; the two 34e bombs are still blocked, now by the drawn hull

## What was done (numbers measured vs guessed)
- blastcover.gd: rays on layer 4 only (the walk floor, walls and caps never block); the E2's shell counts only while shellopen_v68 has it in the drawn
  form; clear rays are cast back from the blast (the player in the cockpit stands inside the nose's convex part); the burst's top point stops under
  the first hull skin above it. Lab controls: walkfloor (the old rule) and shellhull.
- Measured, cloud bare lab (real E2 collision file + SHELLOPEN_V68 + ADD1 data): on PASS, CLOSED HULL 8/8, OPENINGS + NEAR MISS 8/8, WALK-ONLY
  HULL 0; yaw 45 PASS; the shipped CRLF files PASS the same.
- The two 34e_bc bombs, replayed through the PC's parked place (34d: (120.0, 45.71, -55.0) yaw 270): both still BLOCKED, now by drawn shell
  pieces (part 7 piece 0, the bay's left wall; part 7 piece 27 at the cockpit stair). The walkfloor red reproduces the PC lines exactly (both
  "all 10 rays meet the hull (WalkFloorV66)"). With shellopen off, both hurt.
- Cost: 145 us a question (V68: 68-100 us). GUESS: invisible to the perf gate (one question per blast per player in reach).
- GUESS: the desert rows bc67/bc68 and 34fc give the same answers (not runnable in the cloud).

## Where it is (exact paths; deliverables\<id>\)
/mnt/project-files/BLASTCOVER_V68_ADD1/ + BLASTCOVER_V68_ADD1.zip (.zip.sha256). For the PC: OneDrive Claude2\deliverables\BLASTCOVER_V68\ADD1\.
APPLY_BC_ADD1.md, ROWS_BC_ADD1.md, NOTES_BC_ADD1.md, CHECKS_BC_ADD1.txt, tree\ (2 files replace BLASTCOVER_V68's), bat\, cloud\ (logs, builder).

## Checks run (incl. a red control that failed on purpose)
bc61 on PASS, bc66 yaw 45 PASS. Reds: bc62 walkfloor FAIL (CLOSED 0/8, WALK-ONLY HULL 320, through WalkFloorV66), bc63 off FAIL (0/8),
bc64 shellhull FAIL (openings 5/8). bc65 shellopen off FAIL (CLOSED 0/8) = the dependency.

## Ready to fold in on the PC? (steps)
APPLY_BC_ADD1.md: needs BLASTCOVER_V68 (hooks 4/4) and SHELLOPEN_V68 + ADD1 (hook present). Copy 2 files, bc60 (2 SAME), bc69 (bc61-bc68, then 34fc
unless SKIP_34FC=1). **Depends on shellopen_v68 ON:** blastcover_v68 goes ON in data only with shellopen_v68 ON in the same cut or earlier. It stays
OFF in data until these rows pass. No hook or data change.

## Costa said (his words + time)
Nothing new in this thread.

## Questions / blockers (max 3)
1. The walk-in Pelican (and any walk-in craft other than the E2) now gives no blast cover: its walk floor no longer counts and its shell has no drawn
   cut. Leave it so (the same as blastcover off), or cut its shell like the E2's later?
2. Finding for SHELLOPEN ADD2: part 7 piece 27 fills the cockpit stair's air (at the 34e spot the player's feet are inside it, its top 0.88 m over
   the feet). It goes on ADD2's trim list; bomb 2 should stay blocked after the trim (floor and belly between), re-checked there.

## Proposed next job
MOTH (the laptop's master copy arrived 05:01Z), then SHELLOPEN ADD2.
