# My survival diffs rebased onto PC main 40c89b29 (Claude2 cloud, 15 Dec ~09:00Z)

**Result:** one combined diff on main 40c89b29 carries I4 + J8 + M4 + N7 ghost fixes + Q3 + S6. It applies clean to plain 40c89b29 (git archive + apply + diff -rq: identical to the rebased tree). All gauges, the real-ENet pair and the gates are green. The only failing row (norev_v70 in gaugecov) is main's own.

## Files
- **Diff:** `surv_i4_j8_m4_n7_q3_s6_on_40c89b29.diff` (sha a29f4233, 48 files, +2497 / -16; .uid files left out). Built on 11273cdc + MAIN_11273cdc_to_40c89b29.diff.gz.
- **Bat:** `PLAY_SAFE_40c89b29_surv.bat` (sha 77cc21bd) is PLAY_SAFE_40c89b29_PC.bat plus 8 CRLF lines after BGNODRAW: DROPOFF, SHELLFEEL, SURVCAPDATA, FIRSTHELP, GHOSTSHAKE, GHOSTSTEP, SEATHELP, STORMSPACE.
- **COMMITS.txt:** the 9 cherry-picks, in order.

## What it carries (all switches ON, one PLAY_SAFE off line each)
| item | switch(es) | source folder |
|:--|:--|:--|
| I4 | dropoff_v70, shellfeel_v70 | QUEUE_NEXT/I4_TRANSPORT_SHELL |
| J8 | survcapdata_v70 | QUEUE_NEXT/J8_SURVCAP |
| M4 | firsthelp_v70 | QUEUE_NEXT/M4_FIRSTTIME |
| N7 row 9 | ghoststep_v70, ghostshake_v70 (+ tests/v70wmpair) | QUEUE_NEXT/N7_LANCHECK/WMPAIR |
| Q3 | seathelp_v70 | QUEUE_NEXT/Q3_M4ITEMS |
| S6 | stormspace_v70 | QUEUE_NEXT/S6_STORMQUEUE |

- **Already on main, not in this diff:** survceilfloor and bgnodraw.

## Rebase notes
- Only data/v70/swreg.json conflicted (I4 commit). I merged it by key: main's swreg plus each commit's own changed entries. I did not use a text hunk. No code conflicts.

## Checks on the rebased tree (cloud rig, --import done)
- **Gauges** (run.sh shows GREEN with the red failing): i4, survcapdata, firsthelp, ghoststep, ghostshake, seathelp, stormspace.
- **Real-ENet pair** `tests/v70wmpair/wm_pair.sh`: WMP-VERDICT PASS. The joiner drew 44 shells, 43 burst, and 43 joiner shakes.
- **Gates with the new bat:** SWREG, DUPKEYS, PLAYSAFE (291 switches), HDR (0 of 268 stale), U5SCAN, GROWSCAN, COMDRIFT, flagdoc, EXLEDGER, DEADCODE and RMFLAG are green.
- **GAUGECOV:** FAIL 2 rows, both norev_v70 (its stallflight arm and red are PENDING). The same 2 rows fail on plain 40c89b29, so they come from main.
- **one_damage:** the pre-existing aa.gd:242 only.

## Owed (unchanged)
PC rows for gearspawn, wavevar, I4, J8, firsthelp, ghost, seathelp and stormspace; a two-machine LAN row.

## Also: Q3 + S6 as a delta on v7d (added ~09:20Z)
v7d (REVIEW_STACK/v7d, 08:08Z) already carries I4, J8, M4 and N7 ghost. So `on_v7d/q3_s6_on_v7d.diff` holds only seathelp_v70 + stormspace_v70, on 40c89b29 + REVIEW_STACK_v7d_on_40c89b29.diff.
- **Bat:** `on_v7d/PLAY_SAFE_40c89b29_v7d_q3_s6.bat` is the v7d bat plus SEATHELP and STORMSPACE lines after GHOSTSTEP.
- **Conflicts:** swreg only, merged by key.
- **Gauges:** seathelp, stormspace and firsthelp are GREEN with their reds failing.
- **Gates:** all green, including GAUGECOV (v7d fixed norev). one_damage shows the old aa.gd:242 only.
