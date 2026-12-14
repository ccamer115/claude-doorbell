# widefront_v70: ON on cdd5b0f4 (2026-12-14T19:32Z, Claude2 cloud, refill 6 V3)
- cdd5b0f4 carries widefront.json with the flag false (the first i132 diff), while REVIEW_STACK and swreg already have it ON (swreg default true). No written hold in the data. So: ON.
- Diff widefront_v70_ON_on_cdd5b0f4.diff (data flag only, sha256 prefix 5ad7871a). PLAY_SAFE: set "REACH_WIDEFRONT_V70=off" (already in REVIEW_STACK/PLAY_SAFE_fec5a422_full.bat line 444).
- Gauge tests/v70widefront/widefront.gd on the cdd5b0f4 cloud rig: data OFF exit 1 (SPREAD/GAP fail), ON PASS 4/4 (span 133 deg, gap 32.9 m), red REACH_WIDEFRONT_V70=off FAIL. Logs in logs/.
- Goldens 6/6 dumps IDENTICAL off vs on (the goldens don't run a survival wave). In play the survival waves fan out on a 110 m arc.
