# I1 CUT_NOTES: every CRV17 / CRV17B / CRV17C switch in one table, generated. Fiction: a video game. Cloud, 13 Dec ~17:50Z.
**Land from `CUT_NOTES.md` section "ONE ROW PER SWITCH" (47 switches).** `CUT_NOTES.csv` = the per-patch rows (87). Regenerate after new patches:
`python3 -I cut_notes.py /mnt/project-files <PLAY_SAFE.bat> CUT_NOTES.md CUT_NOTES.csv` (reads every *.diff / *.patch + README.md under CRV17, CRV17B, CRV17C).

## How each column is made (not by hand)
- switch / default: the bool flags of every data/**/*.json the patch adds or changes (whole-file JSON, else the `"x_v70": true` lines in the hunk).
- env red: REACH_<FLAG upper> (all checked readers use that rule; crv11_safecfg / crv16_desertroute read "REACH_" + name.to_upper(), so no _V70).
- PLAY_SAFE.bat: looked up in sync to_claude2/sunday_lan/bats/PLAY_SAFE.bat. **All 47 are MISSING there** (that bat predates the CRV switches):
  the block of 47 `set "REACH_..._V70=off"` lines to paste is in CUT_NOTES.md. If the 5 pm cut has a newer PLAY_SAFE.bat, rerun with it (I2 checks each line works).
- gauges: tests/* files the patch adds. owed: README lines with owed / not run / not measured / PC / laptop (first two, cut at 160 chars).
- perf risk: "yes" when the README talks about ms / frames / rays / shaders / per-tick work. A keyword heuristic, not a measurement.

## Judgement calls in the generator (listed in the notes section of CUT_NOTES.md)
- Skipped as copies: CRV17B/16 ALL diff, CRV17/1 + CRV17/2 single diffs and CRV17/12 noguns-alone (the 1+2+12 combined is the one), CRV17B/8 (= B7 file),
  E1 "on ALL" variant, E6 NOT_FOR_CUT diff. **G1 dropped** (A6 brainsafe_v70 wins, see G1/OVERLAP_A6.md).
- Not switches: boost_v70 (a craft-row field read by boostfx_v70), edgecaps_v68 (existing, json rewritten, value unchanged).
- shellair_v70: its data json comes from STACK_CHECK/shellair_v70 (ON); B6/E2 only read it.
- Shared json files: c2 switch files (CRV17B/00_c2_switches, F9, F10) touch boostfx/coyoteboard/poolwarm/sootshare/stormwarm; netlast_v70 is in A6 and E6;
  drivetop in B7 and B9; survnet_noguns in CRV17/12 and B9. Land each shared json once (the later patch carries the earlier flags).
