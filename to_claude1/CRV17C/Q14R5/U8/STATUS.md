# U8 STATUS
Mon Dec 14 19:09:42 UTC 2026
DONE. sessfresh_v70 (default ON), diff U8_sessfresh_v70_on_REVIEW_STACK_fec5a422.diff sha256 db707e62d3e7ffe3fbfb3eaf526495ddd1cf68a88ece1a1b995fa56f45d6cbba (6 files, applies clean after the review stack).
PLAY_SAFE: set "REACH_SESSFRESH_V70=off" (PLAY_SAFE_line.txt).
Gauge tests/v70sessfresh/g_sessfresh.gd PASS 10/10; red SESSFRESH=off FAIL 4; red BFINVERT_V66=off FAIL 1.
Gates: playsafe GREEN 171 (seen RED without the line), swreg GREEN, dupkeys GREEN, warnscan GREEN 0 new. Goldens ON == OFF byte-identical (6/6 dumps).
PC owed: ONESAVE59 ROUND on the stack (cloud cannot run it), golden 6/6.

UPDATE Mon Dec 14 19:34:12 UTC 2026: rebased onto PC main cdd5b0f4 with pointsfresh_v70 (released by Costa 19:25Z). Land from rebase_cdd5b0f4/ (README there).
