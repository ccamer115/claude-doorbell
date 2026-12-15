# survcapdata_v70: the survival cap reads from data only (REFILL 20 J8, RESCORE_v7b red 6)
Cloud, 15 Dec ~04:50Z. Base 11273cdc + v6 + v7a + v7b + survceilfloor + bgnodraw + I4 (dropoff/shellfeel, commit 092facf6). Default ON; PLAY_SAFE `set "REACH_SURVCAPDATA_V70=off"` (after SURVCEILFLOOR).

## Fix
- surv.gd setup read `val("cap_alive", 60)` and declared `var cap := 60`; data says 80. Now `survcapdata.cap(Surv)`: the data value; a missing or non-positive cap_alive is logged ("SURVIVAL CAP: ... using 80") and falls back to survcapdata.CAP_ALIVE = 80. `var cap` starts from that same const. The laptop profile and REACH_SURVIVAL_CAP still apply after it, unchanged.
- One number: gauge row SCD3 fails if CAP_ALIVE and data/v67/survival_waves.json cap_alive ever differ.
- Shipped game: no change in play (the data has 80).

## Checks
- tests/v70survcapdata (run.sh GREEN): SCD1 data 80; SCD2 missing key 80 + log line; SCD3 code == data; SCD4 bad value 80. Red `-- off`: SCD2 (60) and SCD4 (0) FAIL.
- survadmit gauge PASS; golden wave_schedule PASS (cloud, GOLDEN_DIRECT).
- Gates on the commit: swreg, dupkeys, playsafe 258, hdr, u5scan, growscan, gaugecov, comdrift, flagdoc, exledger, deadcode, rmflag GREEN; one_damage only the pre-existing aa.gd:242.

## Files
survcapdata_on_i4.diff (092facf6..518dc26a; apply after the I4 diff, swreg entries sit next to each other), PLAY_SAFE_11273cdc_v7c_i4_j8.bat (v7c bat + SURVCEILFLOOR, BGNODRAW, DROPOFF, SHELLFEEL, SURVCAPDATA lines), PC_ROW_SURVCAPDATA.bat, logs/gauges.txt, SHA256.txt.
