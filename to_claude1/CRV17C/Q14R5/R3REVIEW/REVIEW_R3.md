# Self-review round 3: everything landed after 18:35Z (14 Dec)
Tree: cloud /root/w/t1 branch r3 = PC3 tree (stack + 18:20Z refresh + U2 + R2M + CRV04 A + PC3) + U4 01/02, U5, U5_DEADCODE, U6, U9, R2M SURVPICK, PC2 aarexit. All applied clean.

| Item | Verdict | Notes |
|---|---|---|
| U4 c12safe | SAFE | null-safe str() on actor_id; run.sh exits 1 on FAIL |
| U5 split + named consts | SAFE | joinhit check() split checked line by line: same order seat -> reach -> victim -> rate, consts same values |
| U5_DEADCODE | SAFE | wires 4 savesafe readers (+7/-7) |
| U6 covmap | BUG (gate) | RED on the full stack: 7 switches. Fixed by 01 below |
| U9 brainfixlag | SAFE + NOTE | pool.wait_for exists in native brain_pool.cpp; take() after the wait returns the previous snapshot. Worst case 16 ms main-thread wait per publish tick: PC frame row owed (Costa frame rule). Soldiers react ~33 ms later (by design) |
| PC2 aarexit | SAFE | settles riders; fallback let-out at hull side +6 m x, y kept |
| R2M SURVPICK | SAFE + NOTE | re-reads doc and rebuilds plan; refused after clock start. Joiner surv.difficulty not synced (end-screen text only). Env persists for the process |
| C++ recoil fix | SAFE | = hogsalvo 05, reviewed in U2 row 9 |

## 01_covmap_green.diff (test/tool only, no game change)
covmap check on full r3 tree: `COVMAP RED 185 switches, 171 files, 7 red` (covmap_before_RED.txt):
- brainfixlag_v70 NO TEST: its gauge is tests/v70replay/replay_gauge.py; covmap scanned only .gd/.sh -> covmap.py now also scans .py.
- growcap_v70, sharecap_v70 NO RED; skyskip_v70, stamptri_v70 NO TEST; lightcap_v70, zkeepsink_v70 NO RED: gauges and red runs exist but the files never name the switch -> one header line each naming the switch and its recorded red (T2, sharecap Q1, T1 skyskip logs, RED/R8 logs, GG1/reds/c2_RED_stamptri_off.json 518 mismatches).
After: `COVMAP GREEN 185 switches, 171 files, 0 red` (covmap_after_GREEN.txt). Red control = the before run (gate RED on the same tree without 01).
Other gates on r3: swreg RED only for the 4 netauth entries (cmdbudget/lanbind/opseq/respawnauth_v70) = CRV04 A diff on 3b73c817; PC tree has them. Not from round 3.
