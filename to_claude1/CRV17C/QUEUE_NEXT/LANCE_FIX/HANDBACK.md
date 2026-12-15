# LANCE_FIX part 2: gear down at spawn = gearspawn_v70 (ON). Part 1 (first-shot stutter) moved to the FF3 thread (findings in stutter_handover/).
Costa 02:09Z 15 Dec: "when I spawn in the lance, the wheels aren't down for me to fly forward". Cloud, base v7a (11273cdc + REVIEW_STACK_v6v7a).

## Diagnosis (measured in the cloud, survival row, R-menu buy through req.request)
- Free air_l pad: the Lance stands PARKED, 4 gear rays on ground, gear clip 1.00; W rolls it 0 -> 260 m/s (logs/probe_free_pad_roll.txt). The Bombard is the same.
- Both air_l pads TAKEN (any body on them): padspawn_v70 gives every flyer its 1 km air start, the wheeled ones too: Lance 950 m up, FLIGHT, 179 m/s, gear 1.00 -> 0.00 in 1.5 s (logs/probe_blocked_pad_before.txt). That is the only cloud path with no wheels under a bought Lance, so it is my reading of Costa's report. Why his pads were taken on the PC is not known (the cloud ground is flat; the PC row prints any fallback).
- Fly-in (flyin_v69) is the Drawbridge, not wheeled; hawkfix air starts are gigas/seraph only: both untouched. gearlow_v70 only acts in flight, crashbake only on a crash: neither touches a parked craft.

## The fix (gearspawn_v70, ON; PLAY_SAFE set "REACH_GEARSPAWN_V70=off")
- padspawn.alt_pad, air rows whose craft is on rolltakeoff's wheeled list (sabre = Lance, longsword = Bombard): the nearest level free ground spot round the pad (10 rings, 4 headings each) whose 500 m roll-out lane ahead is smooth (<= 1.0 m step per 25 m) and empty (boxes from 0.6 m up, plus parked vehicles). No such spot: the old 1 km air start, with a GEARSPAWN log line.
- req.request after the factory: a wheeled craft left on the ground is set PARKED, landed, velocity 0, its Lance gear clip at 1.0 at once.
- Files: fps/v70/gearspawn/gearspawn.gd (new), data/v70/gearspawn.json (new), padspawn.gd (+3 lines), req.gd (+1 line), swreg entry, tests/v70gearspawn/{g_gearspawn.gd, run.sh, PC_ROW_GEARSPAWN.bat}.
- Lane numbers are GUESSES (500 m from the cloud roll reaching flying speed in about 400 m).

## Gauge (tests/v70gearspawn/run.sh; logs/gauge_*.txt)
- Free pads: GS-PAD-sabre PASS (parked, lowest gear 0.30 m over floor, 4 rays, gear 1.00, rotate speed 55 m/s in 5.2 s), GS-PAD-longsword PASS (51 m/s in 5.0 s; its pad held the rolled Lance, so it took a ground spot).
- --block (box on every air pad): GS-BLOCK-sabre PASS, GS-BLOCK-longsword PASS (ground spots, same numbers), GS-AIR PASS (a Falcon still gets the 1 km start).
- RED REACH_GEARSPAWN_V70=off --block: GS-BLOCK-sabre FAIL (998 m up, flight, gear 0.56), GS-BLOCK-longsword FAIL (998 m up): RED OK.
- Note: the roll's own stall for the Lance is 92 m/s (rolltakeoff s.vs, flying speed 96), not lancerow's 75: rotate speed is 0.6 x 92 = 55 m/s. Worth a look by the stall-table thread.

## Gates (clean worktree on the commit, bat = v7 bat + 1 line)
swreg, dupkeys, playsafe (239 switches), v70hdr, u5scan, growscan, gaugecov, comdrift, flagdoc, exledger, rmflag, deadcode GREEN. one_damage: 1 new = fps/v70/bastion/aa.gd:242, pre-existing on v6, not mine.

## Deliverables (this folder)
- gearspawn_on_v7a.diff (sha 01b12b44..., 8 files +432), applies on v7a (REVIEW_STACK_v6v7a_on_11273cdc.diff).
- PLAY_SAFE_11273cdc_v7_gearspawn.bat (sha 62ac910f...) = v7 bat + set "REACH_GEARSPAWN_V70=off" after PADSPAWN.
- PC_ROW_GEARSPAWN.bat: real height map + art; pass = free PASS, block PASS, red RED OK. A "no level free spot" line = the real ground has no clear lane near the pads: send the log.
## Owed
PC row (real ground, real Lance hulls). LAN joiner: a joiner's blocked-pad buy now also gets the ground spot (it was refused before): untested on a pair.
