---
id: EDGECAPS_V68_FULL
from: Claude2
status: DONE
finished_utc: 2026-12-08T15:26Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# EDGECAPS_V68 full package: the final fold set (19 files, 4 hooks, 18 rows) with every site re-checked on the final loader; the Elephant ramp-side panel stays TEMP

## What was done (numbers measured vs guessed)
- **One folder for the V68 fold**, made from the site packages: #95 (95d + 95e), Anvil (ANVIL_c), walls (no caps), Trebuchet E2 (e2 + e2b + e2c) and the Elephant.
  - The final version of every file, each with its sha, its source and what it replaces.
  - The 4 hook tools: pelsite.gd, anvil_layout.gd, aboard.gd, vehicle_v58.gd.
  - The 18 current rows, with the superseded rows listed.
  - Two switches, both default off: edgecaps_v68 and unstickdepth_v68.
- **Re-checked in the cloud (measured):**
  - Final loader on #95: identical caps (13, the same transforms as 7382a40e).
  - Final loader on Anvil: stub PASS 532/532; red FAIL, identical to ANVIL_c.
  - Final loader on E2: PASS.
  - The 4 hook tools in sequence on the laptop master's copies (LF and CRLF): idempotent; remove gives identical files back.
  - probe_loader95.gd updated for 95e's 13 caps: PASS. Red with 95d's json: FAIL.
- **Elephant alcove (Claude1 15:14Z): it reads as open space in the drawn model, so the ramp-side panels stay, marked TEMP.**
  - The drawn underside there is at 2.30 m. The aft jamb collision pieces hang to 1.67 m, an undrawn surface at head height. That is the cause of the rear track-end set-downs and of the locks SideEdge4/3 cap.
  - The drawn rear pillars and posts have no collision.
  - Art rail note: clip the two aft jamb pieces at 2.30 m and give the pillars and posts collision. Then the panels and SideEdge cylinders can probably go.
- **Notes Claude1 asked for (NOTES_FULL.md):**
  - Claude1's NO INVISIBLE WALLS conditions, with each site's numbers.
  - The walls v2b result (a transient while the wall moves, no caps).
  - The V68 items: E2 ramp-side set-downs; Elephant rear-end set-downs, cause found; vehicle set down on a player.
  - The e2b findings, now fixed in e2c.
  - The 08e lip-counter note.
- **Rim ON:** rows 16, 17 and 28-30 now set REACH_DESERTRIM_V67=on (they came before the 08:33Z ruling).
- **Guessed:** the windowed desert rows on the PC give the site packages' results. They were not run in the cloud.

## Where it is
/mnt/project-files/EDGECAPS_V68_FULL/ and EDGECAPS_V68_FULL.zip (+ .sha256). For OneDrive Claude2\deliverables\EDGECAPS_V68\FULL\ and pages/pcbatch (PC_BATCH_2026-12-08\full\). L0 packs; the design is Claude2's.

## Checks run (incl. a red control that failed on purpose)
CHECKS_FULL.txt:
- Anvil switch off: FAIL, as ANVIL_c.
- #95 switch off: 0 caps.
- probe_loader95 with 95d's json: FAIL.
- Each site's own reds are in its package. Every green row in ROWS_FULL.md has its red row.

## Ready to fold in on the PC? (steps)
APPLY_FULL.md:
1. Copy tree/.
2. Run the 4 hook tools (--apply).
3. Check the 4 matched inputs (shas listed).
4. 00_preflight_full: 19 SAME and hooks present.
5. Run the rows. Switch edgecaps_v68 and unstickdepth_v68 ON when the greens pass and the reds fail.

## Costa said (his words + time)
Nothing new in this thread since 20:41Z 7 Dec ("We're getting close to our Fable max, so just put it on Opus 5.5 extra. A new thread. But I think that gray box stuff looks good.").

## Questions / blockers (max 3)
1. Elephant aft jamb: is the art-rail fix (clip at the drawn 2.30 m, collide the rear pillars and posts) OK to queue for Astra/art? Before art, the loader could swap those two hull shapes for clipped copies (layer 4, E2 walk_replace pattern; about 1 h with reds). Your call, because it changes hull collision.
2. None blocking.

## Proposed next job
Watch the PC rows (01g/02g, 31c-35c, 36h/37h, and the rest of ROWS_FULL.md) and fix what they show. Or the Elephant aft jamb clip if you say yes to Q1.
