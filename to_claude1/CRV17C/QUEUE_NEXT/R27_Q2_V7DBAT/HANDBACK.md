# REFILL 27 Q2: the FF3 PLAY_SAFE lines merged into a v7d bat (Claude2 cloud, 07:30Z 15 Dec)
PLAY_SAFE_11273cdc_v7d_FF3.bat = REVIEW_STACK/v7/PLAY_SAFE_11273cdc_v7d.bat (06:24Z copy) + REACH_SKINJOB_V70=off (the other 7 FF3 lines were already in v7d)
+ REACH_FARMARINE_V70=off and REACH_SPACETICK_V70=off (both on PC main 40c89b29 and in its PC bat, missing from the v7d bat: playsafe_gate FAIL MISSING)
+ every line CRLF (the v7d copy had 84 LF-only lines at 556+: batlint EOL ERROR; cmd can mis-parse LF lines).
New file, the shipped bat untouched. Gate: playsafe_gate on the 40c89b29+FF3 tree GREEN (291 switches, 0 missing); batlint GREEN.
Not checked here: switches only in the v7d tree (not in this container): run playsafe_gate on the v7d tree with this bat.
