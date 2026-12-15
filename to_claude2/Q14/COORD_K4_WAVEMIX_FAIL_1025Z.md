# COORD relay 15 Dec 10:25Z - K4 findings from the PC (coordinator, relayed by broker). TOP PRIORITY.
1. wavemix_v70 FAILS the 16.67 ms bar: ON p95 32.0 / 19.1 ms vs OFF 15.1 / 15.2. It goes OFF in G22 (reason + date to be written). Costa wanted those waves: find the frame cost and ship a fix behind a switch for G23 (gauge + red first, PLAY_SAFE line, ship ON when it passes on the PC row).
2. CT3 FAULTW FAIL: the crash file is present (FAULTM passes; CT2 passes with an exe built on the PC). Diagnose.
3. flyinfog row is stale since flyinalt (RI-FLYIN-HIGH): draws max out at 3,654 in both arms. Rewrite the row for the new altitude.
4. PC_ROW_WAVEMIX.bat overwrites the master's OUT variable. Fix (and any sibling rows doing the same).
5. nativestamp = the known .so issue (no action beyond the existing note).
