# CRV17C R4: cut-stack soak smoke (cloud, 13 Dec ~19:35Z). Counts only. Fiction: a video game.
**Result: CLEAN. O4 logscan finds 0 new kinds of bad line on host and joiner (cut vs plain base); no stray prints from the N1b switches; net counters match.**

- **Cut** = 8d973774 + I5 v3 + main 895bbfae + **N1b** (tokenkick, ctlrole, poolwarm OFF, drivewall2), every switch at its data default (all new ones ON, poolwarm off).
- **Base** = plain 8d973774.
- Harness: CRV17C/I7 soak_pair (host + headless joiner on 127.0.0.1, SURVIVAL_JOIN.bat env, desert play row, 600 s). Both ran on the same 4 vCPU, with the same stand-in art and no .so.
- On base, I7's soak_pair.gd needed one line dropped (an unused preload of survremote.gd, which base doesn't have).
- "Bots": the cloud has no soldier art, so **0 live soldiers in both arms** (same as I7). There are no bot clients; the joiner is the scripted headless player. Soldier, AI and hit load is a laptop/PC row.

| count | cut host | base host | cut joiner | base joiner |
|---|---|---|---|---|
| SCRIPT ERROR lines (no-art noise: rifle.gd etc.) | 111,235 | 110,177 | 123,865 | 124,455 |
| ERROR lines | 2,731 | 2,708 | 1,212 | 1,212 |
| logscan NEW kinds vs base | **0** | - | **0** | - |
| FAIL / DRIVEWALL refused / TOKENKICK / CTLROLE / resync | 0/0/0/0/0 | 0/0/0/0/0 | 0/0/0/0/0 | 0/0/0/0/0 |
| NETSTALL / NETREJOIN lines | 2 / 1 | 2 / 1 | 2 / 0 | 2 / 0 |
| snaps_dropped / stalls / corrections | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 0 / 0 |
| things_sent (host) / snaps_in (joiner) | 2,069 | 2,088 | 12,021 | 11,963 |
| vehnet refused / own corrections | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| objects / nodes at min 10 | 53,258 / 25,638 | 53,261 / 25,653 | 52,861 / 25,558 | 52,843 / 25,555 |
| static mem at min 10 | 652 MB | 691 MB | 625 MB | 623 MB |

- **Stray prints:** the tags of the N1b switches (TOKENKICK, CTLROLE, DRIVEWALL, poolwarm) appear 0 times in all 4 logs.
- New print kinds on the cut host (8) are existing v3 switches announcing themselves:
  - EDGECAPS_V70 caps skipped (CRV17 13);
  - FLYIN parked bodies placed without a sweep (FLYIN hitch fix);
  - TILTSAFE touchdown;
  - FLYIN ending as "crash-wreck" instead of "crash-dead" (the fly-in AI crashes in the cloud in both arms; only the end label differs);
  - 4 LOADLEDGER lines that differ only in column spacing.
  
  The joiner has 1 new kind (the EDGECAPS line).
- Error counts differ by about 1% and follow frame counts (the noise prints every frame). Error kinds are identical (logscan --base).
- The number of SOAK minute lines matched (10 each). Frame times are not judged (shared cloud CPU).

Files: logs/{cut,base}_{host,join}.log.gz, logscan_host.txt and logscan_join.txt (cut vs base, CLEAN), logscan_base_*_abs.txt (base absolute counts), SHA256.txt.
