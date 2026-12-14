# POINTSFRESH (pointsfresh_v70) - RELEASED: Costa ruled reset each game (19:25Z, V5). Land the cdd5b0f4 version in ../rebase_cdd5b0f4/, not this fec5a422 one.
Mon Dec 14 19:17:33 UTC 2026
Ready if Costa picks RESET. If he picks CARRY, drop this folder (nothing else depends on it).

Diff POINTSFRESH_v70_after_U8_sessfresh.diff (sha256 89e47cca307a819f6f3f6490057daf10fbb286c7036e55338ff76db880449471), 5 files, applies on review stack + U8 sessfresh (checked).
Switch default ON. PLAY_SAFE: set "REACH_POINTSFRESH_V70=off" (after the SESSFRESH line).

What it does: demo._ready (after merged is known, before the game is built) gives a STANDALONE game (survival / desert / LAN, host or joiner) an empty Points ledger and clears the joiner's killcredit last-seen total, so a host that carries a seat back pays it into the fresh book once. The commander's F8 hangar (merged) keeps its book: one per battle, restored by the one save. Zones and the shooter seat are kept.
Behaviour today without it: a second game in the same process starts with the last game's points, earned totals and every net:<peer> seat.

Checks (cloud, MEASURED, logs/):
- tests/v70pointsfresh/g_pointsfresh.gd ON: PASS 6/6 (PF-RESET, PF-NETSEAT, PF-ZONES, PF-MERGED, PF-CARRY-PAY, PF-WIRE).
- Red REACH_POINTSFRESH_V70=off: FAIL 3 (PF-RESET carries 500, PF-NETSEAT seat kept, PF-CARRY-PAY pays 60 into a carried book), exit 1.
- U8 sessfresh gauge still PASS 10/10 with this on top.
- PLAY_SAFE gate seen RED without the line, GREEN 172 with it (runtime arm). swreg, dupkeys, warnscan (0 new) GREEN.
- Goldens: all 6 dumps byte-identical ON vs OFF (same cloud rig).
