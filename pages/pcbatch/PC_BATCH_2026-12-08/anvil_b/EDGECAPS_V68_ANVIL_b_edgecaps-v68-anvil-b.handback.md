---
id: EDGECAPS_V68_ANVIL_b
from: Claude2
status: DONE
finished_utc: 2026-12-08T07:18Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# ANVIL_b: every firing step can now be walked onto from the ground (250 of 250, was 0), the rail gaps are open again (ANVIL's rail posts had closed them to 0.645 m), and still no edge lock a walk reaches. 37 loader caps behind the same switch edgecaps_v68; REPLACES the ANVIL caps file.

## What was done (numbers measured vs guessed)
- **Firing steps (Claude1 ruling 1; measured in the cloud):**
  - 5 walk-only walk-ups per firing step (layer 512; shots pass): one in each 0.76 m rail gap and one on each railless end.
  - Each slopes 26 deg on the front and both sides, so walking past one on the ground rides over it; an upright side would be a 0.1-0.38 m invisible face.
  - Up onto the deck: 0 -> **250 of 250**; down 250 of 250; box and merged arms; the game's unstick set nobody down (0).
  - Walking past on the ground: the same as caps off (box 406 of 406; merged 402 of 406 both).
- **Rail posts out (found while checking):** ANVIL's 32 walkway and firing-step rail end posts closed every 0.76 m rail gap to **0.645 m, under the 0.70 m body**.
  - Gap check: 546 flags with ANVIL's caps -> **0** with ANVIL_b.
  - No lock comes back. The walk-in test reaches **0 locks** (box: 0 of 59 caps-off poses and 0 of 33 caps-on sweep poses; merged: 0 of 35). The rail ends were never among the 8 walk-in locks.
  - The 4 gate-guide posts and 21 rounded corners stay. **Do not switch ANVIL's caps ON.**
- **Walkway decks (0.76 m): FLAGGED.** None of the 66 is reached by stairs or a ladder; a jump is the only way up.
  - Proposal, not built: a walk-only ramp at each of the 48 corners where a firing-step landing (0.38) meets a walkway landing (0.76). Every walkway chain touches a firing step, so all 66 would get a walking route.
  - Guessed: whether the ramp fits the small landing; about an hour.
- **Air pad crew treads (ruling 2): the crew-only / decorative case; left as they are.**
  - Measured: the three treads end at the pad's outer edge, 18.7 m above the ground, with nothing under them. A foot landing would be a floor in mid-air.
  - Guessed (drawn mesh not checked in the cloud): "doesn't read as usable" needs an art change (a rail, chain or closed hatch across the entry). A collision barrier there would be an invisible wall.
- **Unchanged:** stairs 14 of 16 up, 15 of 16 down (the crew treads). The loader and the 5-line hook are byte-identical to ANVIL.

## Where it is (exact paths; deliverables\<id>\)
- Cloud: /mnt/project-files/EDGECAPS_V68_ANVIL_b/ and the flat zip /mnt/project-files/EDGECAPS_V68_ANVIL_b.zip (+ .sha256).
- For the PC: PC_BATCH_2026-12-08\anvil_b\ (unzip the flat zip there). OneDrive: Claude2\deliverables\EDGECAPS_V68\anvil_b\.
- Read first: APPLY_EDGECAPS_ANVIL_b.md, ROWS_ANVIL_b.md, NOTES_EDGECAPS_ANVIL_b.md, CHECKS.txt, FILES_ANVIL_b.md.

## Checks run (incl. a red control that failed on purpose)
- Reds that failed:
  - caps off: up 0 of 250; stub probe FAIL.
  - rail posts kept: up 100 of 250, every gap walk-up blocked.
  - upright walk-up sides: walking past 112 of 406; stub probe ALONG 3 of 6.
  - ANVIL's caps: 546 gap flags.
  - caps-off walk-in locks: 8 box / 7 merged.
- Green: everything above; the PC probe on the stub game PASSes on the box arm and the merged arm. Full list in CHECKS.txt.

## Ready to fold in on the PC? (steps)
- Yes. If ANVIL is folded, copy 2 files: tree/data/v68/edgecaps/anvil_v68.json and tree/tests/v68/edgecaps/probe_anvil68.gd.
- If ANVIL is not folded, fold ANVIL_b instead: 4 tree files + `patch_anvil_edgecaps68.py --apply`, 95d first.
- Then run rows 25-27 (replacing rows 22-24). Switch ON when 25 and 27 PASS and 26 FAILs.

## Costa said (his words + time)
- 20:41Z 7 Dec (thread start): "We're getting close to our Fable max, so just put it on Opus 5.5 extra. A new thread. But I think that gray box stuff looks good." Nothing new from Costa for this job.

## Questions / blockers (max 3)
1. Walkway decks: build the 48 corner ramps (firing-step landing up to the walkway landing), or keep the jump?
2. Crew treads: is an art rail or chain across the air pad entry wanted (art lane), or leave them as they are?

## Proposed next job
- Desert wall line (walline.gd: caps that ride the wall lift; 11 of 11 walk-ins lock at Vertex3's post corner today), then Trebuchet E2 interior, Elephant, and the full EDGECAPS_V68 package.
- Logged V68 item, not built: a vehicle set down on top of a player pins the player. Fix = a spawn/set-down clearance check, not a stronger unstick.
