# U8 on PC main cdd5b0f4: sessfresh_v70 + pointsfresh_v70 (both default ON), for the stack
Mon Dec 14 19:34:08 UTC 2026
Costa ruled 19:25Z (COORD_RULINGS_1925Z_REFILL6.md V5): the points book resets each game, so POINTSFRESH is RELEASED (was POINTSFRESH_HELD).

Base: clean fec5a422 + MAIN_fec5a422_to_cdd5b0f4.diff (sha 801163e7), applied clean.
Order:
1. 01_sessfresh_v70_on_main_cdd5b0f4.diff (6 files): sessfresh_v70, the LAN books cleared per net game + killcredit falling-total rule.
2. 02_pointsfresh_v70_on_main_cdd5b0f4_after_01.diff (5 files): pointsfresh_v70, a standalone game starts with an empty points book (the F8 hangar keeps its book).
sha256: SHA256.txt. Each one went on clean. swreg entries were added by key, because the fec5a422 hunk context moved on cdd5b0f4.
PLAY_SAFE: PLAY_SAFE_lines.txt (REACH_SESSFRESH_V70=off, REACH_POINTSFRESH_V70=off).

Checks on cdd5b0f4 + 01 + 02 (cloud, MEASURED, logs/):
- tests/v70sessfresh/g_sessfresh.gd: PASS 10/10. Red SESSFRESH=off FAIL 4. Red BFINVERT_V66=off FAIL RT-INVERT.
- tests/v70pointsfresh/g_pointsfresh.gd: PASS 6/6. Red POINTSFRESH=off FAIL 3 (PF-RESET, PF-NETSEAT, PF-CARRY-PAY).
- swreg GREEN, dupkeys GREEN.
- playsafe: sessfresh and pointsfresh both OK. The gate is RED overall only because the bat used here (the review stack's + these 2 lines) lacks 8 of cdd5b0f4's own switches (cmdbudget, fallguard, growcap, lanbind, opseq, respawnauth, skyskip, tilecap). The PC's own 181-switch PLAY_SAFE has those.
- warnscan RED with 8 new warnings, all in cdd5b0f4's own files (rockfar.gd, ftkkit / respawnauth / rockpal tests). None of them is in these diffs.
- Goldens: all 6 dumps byte-identical with both switches ON vs both OFF (raw JSON diff 0 lines). On the cloud rig only wave_schedule runs against the recorded golden (stand-in art), so the PC's 6/6 is still owed.
