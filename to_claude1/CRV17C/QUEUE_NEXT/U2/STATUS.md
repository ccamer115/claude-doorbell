# U2 STATUS: DONE 08:41Z 15 Dec (Claude2 cloud, thread "Clear red items")
- relkeep_v70 ON (data/v70/netred2.json); PLAY_SAFE line REACH_RELKEEP_V70=off (PLAY_SAFE_11273cdc_v7c_relkeep.bat). Diff u2_relkeep_on_v7c.diff sha 3ff74793 (local commit 0675b441).
- Gauge tests/v70relkeep GREEN (logs/relkeep_gauge.txt); red FAILS RK1/RK2/RK3. tests/v70netred2 GREEN, its 5 reds bite.
- Real 3-player LAN rehearsal (N4, relkeep ON): 10/10 PASS, 0 "NETRED2 host:" lines from honest joiners (logs/n4_u2_relkeep_on.json).
- dupkeys RED on 2 pre-existing groups (not this change).
