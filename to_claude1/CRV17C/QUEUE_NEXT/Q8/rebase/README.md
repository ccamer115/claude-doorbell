# Q8 rebase: EE1_ALL + ff1fix_v70 + seatrole_v70 onto PC main 3b73c817 (Claude2 cloud, 14 Dec ~13:55Z). Nothing pushed. Fiction: a video game.

## Result: DONE. 5 scoped diffs apply in order on a fresh 3b73c817 tree (git apply --check, each OK; end tree = the gauge tree). All switches ON in data, each with a PLAY_SAFE =off line (PLAY_SAFE_Q8_lines.txt, 16 lines).

| # | diff | what | base |
|---|---|---|---|
| 01 | 01_FF3M_ALL_on_3b73c817.diff | FF3 thread's port, unchanged copy (ff3mfix + killfeednet + driveseq). driveseq is already here, so FF1's followup driveseq diff is NOT needed | 3b73c817 |
| 02 | 02_M1M2_airclaim_salvoclaim_on_3b73c817_FF3M.diff | the only Monday-stack pieces EE1/ff1fix/seatrole need: M1 airclaim (+M1FIX note_leave in vehnet._release) and M2 salvoclaim (survnet._airhit_rate_why); e2_airhit gauge env lines. Parkside NOT ported (not needed) | 01 |
| 03 | 03_EE1_ALL_on_3b73c817_FF3M_M1M2.diff | EE1's 9 switches, hand-merged into main's world._host_hit (after joinhit/6f caps, killcredit wrap) and survnet air hit (after 6f collision class / E2 caps) | 02 |
| 04 | 04_ff1fix_v70_on_03.diff | FF1 fix, applied clean | 03 |
| 05 | 05_seatrole_v70_on_04.diff | seatrole, applied clean | 04 |

## Three regressions found on the rebase and fixed (each seen failing first)
1. **hitbudget_v70 was cutting legit joinhit damage** (main has joinhit_v70, EE1's base did not). A Scorpion shell into 8 soldiers paid 595 of 1957; a Longsword pilot 736 of 765; joinhit gauge FAIL legit_bad=3. Fix (in 03): world._host_hit pays the hitbudget bucket only on the rifle path; joinhit claims keep joinhit's own per-joiner per-kind buckets and caps. After: JOINHIT PASS 0/0, FF3M fix 0/0 (= FF3's own logs).
2. **g_salvoclaim FAIL 2** (S6_THREE refused 2, S12_MIX refused 7) with salvobank ON: salvobank keeps buckets in a static dict, so the gauge's arms shared craft 4's bucket at the same fake clock. Game-side harmless (real clock refills). Fix (gauge only, in 03): clear the buckets per arm. After: PASS 0 bad with salvobank on and off; red (salvoclaim off) FAIL 4.
3. **ff1 gauge fix arm legit_cut=1** (Rocket Warthog gunner rocket cut to 0): seatrole ON turns ff1fix's lone-driver rule off, and the gauge's stand-in rover has no live role. Fix (gauge only, in 05): the ff1 gauge forces REACH_SEATROLE_V70=off so it measures ff1fix alone (seatrole has its own gauge). After: on 7 / fix 0 / off 0 = FF1's delivered numbers.

## Gauges on the final tree (logs/final_*.txt and logs/*.txt)
| gauge | ON | red |
|---|---|---|
| EE1 ee1_gauge | PASS legit_refused 0, attacks_through 0, 52 rows | legit_refused 1, attacks_through 14 |
| FF1 ff1_gauge | fix legit_cut 0 (on 7, off 0) | arm on = 7 cut |
| seatrole | PASS 15/15 | FAIL bad 10 |
| airclaim ri_airclaim | PASS | FAIL (5 forged rows) |
| salvoclaim | PASS 0 bad | FAIL 4 bad |
| e2_airhit | PASS | |
| FF3M g_ff3m | fix 0/0; on 3/2, off 1/5 (= FF3 logs) | |
| joinhit | PASS 0/0 | red FAIL legit_bad 5 |
| killcredit | PASS 0 bad | |
| driveseq | PASS 0/0 | red FAIL legit_refused 4 |
Cloud only. PC rows owed: LAN pair with the full PLAY_SAFE bat (P5 run A/B), the FF1 followup end-to-end seat swap row (Rocket Warthog gunner rocket = heavy on the host), and a mixed build (host PLAY_SAFE, normal joiner: never forced out of a seat).

## Note for Claude1
salvobank's take() drains a partial token on refusal (lvl 0.5 -> 0). Only bites a flood; legit rows pass. Left as is.
