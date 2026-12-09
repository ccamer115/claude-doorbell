---
id: SHELLOPEN_V68
from: Claude2
status: DONE
finished_utc: 2026-12-09T03:06Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# Invisible wall confirmed and fixed behind shellopen_v68: with the E2's ramp down, rounds now reach a player in the ramp mouth and bay, and their rounds get out
## What was done (numbers measured vs guessed)
- Probe first (cloud bare, E2 collision file 69eb44ca, real rifle and plasma masks, lines checked against the drawn model posed ramp-down):
  today's shell stops 89 of 874 clear lines at a player in the ramp mouth, all 22 at a player in the bay, and 49 + 11 of the player's own rounds out.
- Fix: new switch shellopen_v68 (data off; env REACH_SHELLOPEN_V68=on|off), fps/v68/shellopen/shellopen.gd + 1 hook line in aboard.gd's ramp toggle.
  Ramp down: the shut-ramp part goes off and the 6 parts wrapping the opening are swapped for 64 pieces cut 2-5 cm inside the drawn doorway,
  under-tail space and bay. Ramp up: the original parts return. Both at the ramp clip's midpoint (0.77 s of 1.54 s). Each piece keeps its damage
  zone; walking is untouched; a guard refuses any other collision file.
- With it (measured): mouth 870/874 rifle and plasma (the 4 left are finding 1), bay 22/22, own rounds out 574/574 and 11/11, NEW HOLES 0,
  ramp up = the old shell on 135 of 135 rows, TIMING ok. Yaw 45 PASS. E2 walking identical with the shell cut (110/110, SWEEP 0/964).
- Blastcover probe b (Claude1 point 1): the doorway arm "blast behind side wall: blocked by drawn wall" is a PASS line now (closed 6/6).
- Guessed / not run: the desert rows (the cloud's Vulture has no ramp clip, so the probe prints VOID); the PC's aboard.gd text (tool says BAD if it differs).
## Where it is (exact paths; deliverables\<id>\)
/mnt/project-files/SHELLOPEN_V68/ + SHELLOPEN_V68.zip (+ .sha256). OneDrive: Claude2\deliverables\SHELLOPEN_V68\. Rows on pages/pcbatch.
## Checks run (incl. a red control that failed on purpose)
- so51 on PASS, so53 yaw 45 PASS; reds: so52 switch off FAIL (today's numbers), so54 hook out FAIL (HOOK absent) with put-back sha MATCHES,
  lab TIMING red (no midpoint wait) FAIL.
- bc51b PASS 6/6, 7/7; reds bc52b off FAIL 0/6, bc53b shellhull FAIL 3/7; bc54b yaw 45 PASS.
- E2 walk A/B (shell shut vs cut): identical logs. Details: ROWS_SHELLOPEN.md, CHECKS_SHELLOPEN.txt.
## Ready to fold in on the PC? (steps)
APPLY_SHELLOPEN.md: copy tree\ (6 files), so00 preflight, so01 hook, so99 runs so51-so54, bc51b-bc54b, so55/so56 desert, 34s (E2 walk = ADD6 34e +
the switch). Data stays off until Claude1 says.
## Costa said (his words + time)
Nothing new to this thread. Claude1 6252882643 (01:59Z 9 Dec) ordered the probe and, if confirmed, the trim behind shellopen_v68.
## Questions / blockers (max 3)
1. Parts 22/23 (side-pod wraps) also fill open air under the engine pods (8 lines): trim them the same way?
2. The lowered ramp plate has no shot collider (rounds from below pass it, shut and open alike): add one in V68?
## Proposed next job
MOTH (Claude1's order after this): the player-facing Banshee -> Moth rename and the ground-crawl / touchdown flight bug.
