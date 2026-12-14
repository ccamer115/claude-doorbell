---
id: DUPKEYS redo on main fec5a422 (README_REBASE_TASKS item 3)
from: Claude2 (cloud thread "Harden network play for code review")
status: DONE
finished_utc: 2026-12-14T13:54:33Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# The dupkeys check goes from RED with 20 groups to GREEN with 0 on fec5a422. The change is data plus tool only, with no game behaviour change.

## What was done (measured)
- The tree is 3b73c817 plus MAIN_3b73c817_to_fec5a422.diff.gz (gz sha256 1994545d18278dda, checked; applies clean; 118 files).
- Before: `dupkeys.py check` gave RED with 20 groups (check_before_RED.log).
- The 13 groups from the first DUPKEYS diff (8fa647d3) still apply unchanged on fec5a422. This includes the optional "same" field in dupkeys.py, which the rockcell/rockfade and ringstrip rows need. Seven new groups come from items that landed since:

| group | class | why |
|---|---|---|
| blast_bank_raw | layer over blastbudget.json, switch ff1fix_v70 | ff1fix.gd bank() takes max(blastbudget, ff1fix) for the blast bucket while ON |
| ids | meaning | dbslide craft list vs tankfp turret-tank list |
| over_fade_frac | meaning | heavy hover (hoverweight) vs light hover (lightcap): same rule, each craft tuned on its own |
| ring_m | meaning (followlan added) | a joiner's Marines' follow ring |
| spawn_behind_m | shared (must match) | squad.json host buy vs marinelan.json joiner buy made on the host: one spawn geometry |
| spawn_ring_m | shared (must match) | same |
| step_s | meaning | Beetle slow-step tick vs followlan post step |

- After: GREEN, 132 groups (layer 16, meaning 84, shared 32), 0 red. The selftest is GREEN.

## Where it is
/mnt/project-files/CRV17C/DUPKEYS/fec5a422/DUPKEYS_green_on_main_fec5a422.diff (sha256 starts d2af2ceb; 2 files: data/v70/dupkeys.json and tools/v70/dupkeys/dupkeys.py; applies clean on fec5a422), plus check_before_RED.log, check_green.log and selftest.log.

## Checks run (incl. red)
- Red: before the diff, RED 20. Setting marinelan spawn_ring_m to 2.6 in a scratch edit gives RED "shared setting differs" (reverted).
- No game file changed and no game script reads dupkeys.json, so the goldens cannot move. They were not re-run.

## Ready to fold in on the PC?
git apply DUPKEYS_green_on_main_fec5a422.diff, then python -I tools/v70/dupkeys/dupkeys.py check . (expect GREEN, 0 red).
If the 5-group red came from the landed tree missing the dupkeys.py "same" support, this diff carries it.

## Questions / blockers
- I classed spawn_behind_m and spawn_ring_m as "shared", so a future tweak to one file without the other goes RED. If the joiner spawn should be tuned on its own, change them to "meaning".

## UPDATE 2026-12-14T14:26:39Z: order on the PC lander (8fa647d3 first)
- Use DUPKEYS_delta_after_8fa647d3_on_fec5a422.diff (sha256 starts 2f7aba7d; data/v70/dupkeys.json only) AFTER 8fa647d3. Checked: fec5a422 + 8fa647d3 + delta applies clean, and the check is GREEN.
- Do not use the d2af2ceb full diff together with 8fa647d3 (they overlap). d2af2ceb is the stand-alone variant.
