# E6: hostile review of the PC landing e7219965..9eafa8af (356 files), cloud, 14 Dec ~23:40Z
Tree: e7219965 + MAIN_e7219965_to_9eafa8af.diff (applies clean; import 0 parse errors). Compared with our e7219965 + v3v4 tree: 36 files differ. These are drbfan (new, ON), rockvar back OFF, a seatrace comment, a growscan baseline row and 5 regenerated headers.

## Rules
- **Sound gate:** PASS (66 approved / 3 ruling-B / 0 unapproved). drbfan adds no sound.
- **NO-OFF:** the only data flip is rockvar_v70 true -> false, with a written reason (RV-MATCH on the real FTK kit; Costa's coordinator ruling) and a PC row (OFF_BACKLOG row 102). All 5 OFF v70 switches (poolwarm, n18, packsign, rockfar, rockvar) have a reason and a date or PC row in OFF_BACKLOG. Date drift: the packsign row says "Mon 15 Dec", but 15 Dec is a Tuesday.
- **Nothing immune:** drbfan's hulldmg skip (`drbfan_visual`) leaves the fan meshes out of the hull-part list, the same pattern as livemerge. They are visuals over the engine pivots, and the pivots still take damage. The crash path sheds or keeps the fans with the piece or wreck. No rule break.
- Gates GREEN: swreg, flagdoc (215), covmap (221/0), gaugecov (201), exledger, comdrift, growscan, dupkeys, rmflag, testskip (2308 files).

## Findings
| # | finding | fix |
|---|---|---|
| 1 | drbfan_v70 ships ON with no frame number. It spins four shader fans every frame on the C12, so Costa's 02:08Z frame rule needs a before/after | swreg note: "frame row owed"; PC row: the fly-in with REACH_DRBFAN_V70=on vs off |
| 2 | drbfan swreg entry lists only the data file. Its hooks are in binding.gd, dropship/controller.gd, crash/hulldmg.gd, crash/mgr.gd and drbc12.gd | files list completed (E6_fixes_on_9eafa8af.diff, swreg only; swreg GREEN) |
| 3 | No PLAY_SAFE bat for 9eafa8af is in the mailbox. The v4 bat has no DRBFAN line, so the v4 bat + 9eafa8af gives hdr RED (5 stale) | PLAY_SAFE_9eafa8af_full.bat = v4 bat + `set "REACH_DRBFAN_V70=off"`. With it, playsafe is OK for drbfan; the only failure is hitfill_v70, the known data-only exemption |
| 4 | The PC's regenerated headers imply its bat differs from the v4 bat in more than DRBFAN: N18 dropped; PACKSIGN and ROCKFAR present (both OFF in data) | ask: please put the PC's 9eafa8af PLAY_SAFE bat in the mailbox; I did not regenerate the headers against a guessed bat |

## Update 23:50Z: with the PC's bat (PLAY_SAFE_11273cdc_PC.bat, sha 325c9bf8) on 11273cdc
- Findings 3 and 4 CLOSED: the PC's bat has DRBFAN, PACKSIGN and ROCKFAR and drops N18, so the PC's headers were right (hdr GREEN 0/188). My PLAY_SAFE_9eafa8af_full.bat is not needed.
- playsafe on 11273cdc with the PC's bat: 217 switches. The only RED is hitfill_v70, the known data-only exemption.
- NEW: squadreturn_v70 is OFF in 11273cdc. The reason is written: Costa said no; if you die and your squad survives, they hold position. Under the NO-OFF rule (item 3: "turned ON or REMOVED"), a switch Costa rejected should be removed (reader, hook, gauge, swreg entry, plus a removed_flags row), not kept OFF with no date. The removal is a delete, so it waits for Costa's OK. Until then, the OFF_BACKLOG row needs "REMOVE (Costa said no 14 Dec)" as its date column.
