# Q8 chain on PC main fec5a422 (cloud, 2026-12-14T13:57Z)
Base: 3b73c817 + MAIN_3b73c817_to_fec5a422.diff.gz (gz sha256 1994545d18278dda.. checked).

## Result
- 01 FF3M_ALL, 02 M1M2, 03 EE1_ALL, 04 ff1fix: ALREADY LANDED in fec5a422. 04 reverse-applies exactly. 01-03 differ only in fps/v67/net/world.gd and fps/v67/vehnet/vehnet.gd, where main has extra landed work (snapchunk B1, seatconfirm); every Q8 hunk is present. Nothing to apply.
- 05 seatrole_v70: REBASED -> 05_seatrole_v70_on_fec5a422.diff (sha256 1d6ce854...). Only conflict: context line of vehnet._join_tick moved (seatconfirm added may_take(seat_acked) to the take-the-vehicle line). Seatrole's join_tick runs while seat_acked >= 0 (waiting or yes); seatconfirm gates owning on == 1; they don't overlap. host_op still sits after survnet.host_seat in _host_seat. Same 7 files as before (grep '^diff --git' checked): data/v70/seatrole.json, fps/v67/vehnet/vehnet.gd, fps/v70/airclaim/airclaim.gd, fps/v70/ff1fix/ff1fix.gd, fps/v70/seatrole/seatrole.gd, tests/v70ff1/ff1_gauge.gd, tests/v70seatrole/g_seatrole.gd.
- Apply: git apply 05_seatrole_v70_on_fec5a422.diff on fec5a422 (checked on a fresh fec tree).
- PLAY_SAFE line unchanged: set "REACH_SEATROLE_V70=off"

## Gauges on fec5a422 + 05 (logs/) = same numbers as on 3b73c817
| gauge | ON | red |
|---|---|---|
| seatrole | PASS bad 0, 15 rows | FAIL bad 10 |
| ff1 | fix legit_cut 0 (on 7, off 0) | arm on = 7 |
| EE1 | PASS legit_refused 0, attacks 0, 52 rows | legit 1, attacks 14 |
| airclaim | PASS | FAIL 5 forged rows |
| salvoclaim | PASS 0 bad | FAIL |
| joinhit | PASS 0/0 | FAIL legit_bad 5 |
| driveseq | PASS 0/0 | FAIL legit_refused 4 |
| FF3M | fix 0/0; on 3/2; off 1/5 | |
| killcredit | PASS 0 bad | |
Cloud only. PC rows owed as before: LAN pair with full PLAY_SAFE bat, FF1 seat-swap end-to-end, mixed build.
