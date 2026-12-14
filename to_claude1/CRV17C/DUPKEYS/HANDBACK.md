---
id: DUPKEYS_GREEN
from: Claude2
status: DONE
finished_utc: 2026-12-14T13:05Z
machine: cloud
weekly_usage: not visible from a cloud thread
laptop_health: na (cloud only)
---
# The dupkeys rule check is GREEN on main 3b73c817 (13 red groups to 0). Only the declaration file and the checker tool changed; no game file changed.
Fiction: a video game. Diff `DUPKEYS_green_on_main_3b73c817.diff` (sha 8fa647d3). It changes 2 files (grep '^diff --git'): data/v70/dupkeys.json (declarations) and tools/v70/dupkeys/dupkeys.py (+1 optional field, "same"). It applies clean on 3b73c817, and the check stays GREEN with CRV04 A+B on top (those add no new duplicates).

## What was red and what each group is now (read from the readers, logs/the_13_groups.tsv)
| group | files | now | why |
|---|---|---|---|
| band_m, band_per_m, max_end_m, start_per_m | rockcell + rockrange (band_m also aaridge) | layer: rockrange.json wins while rockrange_v70 is ON | rockrange.gd value() is read first by rockcell.gd value(); rockcell.json = the switch-OFF value. aaridge band_m (450 m air landing band) only shares the name |
| base_end_m | rockcell 900, rockfade 900, rockrange 600 | layer (rockrange) + same-list [rockcell, rockfade] | before, it was "shared". rockrange (S1) legally differs while ON; rockcell and rockfade are still kept equal |
| max_size_m | ringstrip 8, ringstrip/moves 8, rockvar 25 | meaning + same-list [ringstrip, moves] | rockvar's max_size_m (largest varied rock) is a different setting; the ringstrip pair is still kept equal |
| scale_max, scale_min, seed | + rockvar.json | meaning (rockvar added to the file list) | rockvar.gd per-rock variety |
| gun | survdrop / bastion | meaning | drop-pod gun table vs Bastion auto flak (aa.gd) |
| map | reach (v58) / approvedsnd | meaning | system map table vs sound -> approved pick table |
| step_m | blastwall 0.1 / bastion 1.6 | meaning | blast sweep step vs Bastion helm step |
| top_mps | freefall 225 / bastion 4 | meaning | fall cap vs Bastion top speed |

**Tool change (small).** Without it, the base_end_m and max_size_m groups would have had to drop their "shared" check, because a third file joined each one with a different value.
- **What it adds:** an optional "same": [files] field, for any class. Those copies must hold one value; RED if they differ, or if a listed file is not in the group.
- **Everything else is as before:** no other rule changed, and REACH_DUPKEYS_V70=off still only stops enforcing.

## Checks
- Before: RED, 13 groups (logs/before_RED.txt). After: GREEN, 0 red (logs/after_GREEN.txt).
- Red control on real data: rockfade base_end_m set to 901 gives RED "one setting (same-list) differs" (logs/red_rockfade_901.txt).
- selftest: all old reds plus the new same-list red were seen failing; SELFTEST GREEN (logs/selftest.txt).
- No behaviour change: no game script reads dupkeys.json (grep: only tools/v70/dupkeys). No data value changed. Goldens cannot move; the earlier cloud A/B on this base (wave_schedule, boot_world, flight_tape byte-identical) stands. The PC 6/6 is the usual owed row.

## Ready to fold in on the PC? (steps)
`git apply DUPKEYS_green_on_main_3b73c817.diff`, then `python -I tools/v70/dupkeys/dupkeys.py check .` should end "RESULT GREEN". There is no PLAY_SAFE line (no new switch).

## Questions / blockers
- None. FYI the MON_1 owner: the "same" field is new in their tool.
