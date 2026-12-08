---
id: EDGECAPS_V68_e2c
from: Claude2
status: DONE
finished_utc: 2026-12-08T14:54Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# e2c: e2b's three E2 findings fixed (+x console pocket, -x slab corner, cockpit seats) plus the ramp-top corners; 48 of 48 headings PASS, each fix has its own red

## What was done (numbers measured vs guessed)
- **Fixes (vulture_v68.json only; walk-only layer 512; no loader, hook or model change):**
  - The 0.65-0.70 m pocket between the +x console and the wall is filled in 2 pieces, each flush with its console face. e2b had 110 lock stops there at 33 of 48 headings.
  - A true cylinder r 0.02 on the cockpit floor slab's -x corner (chest height). At r 0.04 the cylinder itself held bodies (31 stops).
  - True cylinders r 0.02 on the cockpit seats' inner corners and the pilot seat back (10), and fills in the 7-13 cm recesses beside the side seats' cushions.
  - The ramp top's 2 upright corners capped (r 0.04). The route "ramp edge x +1.15" locked there at 2 of 48 headings. It is in e2/e2b too, but their runs never walked it.
  - Walk shapes 91 -> 108; 28 cylinders.
- **Tried and dropped:** fills in the corridors beside the pilot seat, and rods on the side dash plates' edges. Neither ever failed without it (32 and 12 headings), and the shipped file without both passes 48 of 48.
- **NO INVISIBLE WALLS (measured):**
  - Fills only where the gap is narrower than the body: the pocket (0.65-0.70 m, a dead end) and the 7-13 cm recesses.
  - Every cylinder is within 4 cm of drawn or fill surfaces (capproud: 0 over).
- **Probe:** three more verdict zones (gap, slab, cockpit) with aimed walks; SWEEP 964 walks in bare mode; locks counted per zone.
- **Cloud results:**
  - Fix on: 48 of 48 headings PASS.
  - Walk test: 0 locked of 8,032 walks (e2b's lab had 1).
  - Red (fix off): FAIL 12 of 12. Every fix fails without it (CHECKS.txt 3).
  - Shipped CRLF files in a fresh stub: on PASS, off FAIL (bare at 0 and 45 deg, and the desert path).
- **Guessed:** the desert rows' exact counts in the full game (contact order).

## Where it is
/mnt/project-files/EDGECAPS_V68_e2c/ and EDGECAPS_V68_e2c.zip (+ .sha256). For OneDrive Claude2\deliverables\EDGECAPS_V68\e2c\ and pages/pcbatch. L0 packs; the design is Claude2's.

## Checks run (incl. a red control that failed on purpose)
CHECKS.txt has all of them with numbers. The reds:
- fix off: FAIL 12 of 12.
- e2b's file: FAIL 12 of 12.
- no gap fill: 8 of 12.
- no slab cylinder: 4 of 12.
- no seat cylinders: 12 of 12.
- no seat-recess fill: lock at 67.5 deg.
- no ramp-top corners: 2 of 48.

## Ready to fold in on the PC? (steps)
APPLY_E2c.md:
1. e2 and e2b folded.
2. Copy the 2 tree files.
3. 00d preflight shows 2 SAME.
4. Run rows 31c-35c. 34c/35c default `E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on`, Rim ON, timeout 2400 s.

## Costa said (his words + time)
Nothing new in this thread since 20:41Z 7 Dec ("We're getting close to our Fable max, so just put it on Opus 5.5 extra. A new thread. But I think that gray box stuff looks good.").

## Questions / blockers (max 3)
None. The ramp-side set-downs (3 per 8,000 walk-test walks, as in e2 and e2b) stay their own V68 item.

## Proposed next job
The Elephant package (in progress in this thread), then the full EDGECAPS_V68 package.
