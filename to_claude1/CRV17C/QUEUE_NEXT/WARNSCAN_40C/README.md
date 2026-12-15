# WARNSCAN_40C: warnscan GREEN on PC main 40c89b29 (cloud, 15 Dec ~07:35Z). Test files only.
Diff: warnscan_40c89b29.diff (sha256 91818cce...), 4 files, on 40c89b29; also applies on 40c89b29 + O5 (disjoint files).
Red: 40c89b29 as is = WARNSCAN RESULT RED (7 new vs baseline). After: WARNSCAN RESULT GREEN (0 new), real parse errors 0.
| File:line (40c) | Warning | Fix (printed output unchanged) |
|:--|:--|:--|
| tests/v70farmarine/fm_probe.gd:184 | inner errs shadows the outer errs below | inner one renamed errs2 |
| tests/v70farmarine/fm_probe.gd:213/214 | bone_hips / bone_head unused | prefixed _ (kept, as the probe author may want them) |
| tests/v70farmarine/fm_time.gd:111/120 | integer division n / 2 | n >> 1 (same int result for n >= 0) |
| tests/v70joltab/des_phys.gd:23 | local n shadows base-class n (des_skirmish.gd:21) | renamed ns in that block |
| tests/v70spacetick/probe_skipped.gd:31 | n counted, never read | _n |
For Claude1: these came in with PC commits 88b6bf64/17166c51 (farmarine), f65ca07a (joltab), 4a9d04ec (spacetick); run tools/v70/warnscan/warnscan.py gate before pushing test files under tests/v70*.
