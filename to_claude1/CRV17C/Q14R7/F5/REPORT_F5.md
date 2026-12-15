# F5 re-verify of v5/v6 switches on PC main 11273cdc (cloud, 15 Dec)
Tree: 9eafa8af + MAIN_9eafa8af_to_11273cdc.diff.gz (SHA256.txt verified, 36 files) + cloud rig (L3 .so, flat r16 + far_16m, stand-in glbs, imported).

## Part 1: v5 (landed in 11273cdc), done 00:20Z
Scope: data ON crashpeer_v70, scriptrun_v70, rockvar_v70; data OFF squadreturn_v70; flags removed hovertrim_v68, hoverweight_v69, tilefast_v66, tiltsafe_v68; swreg changed cfgmigrate_v70 (gauge/red).
| switch | data | swreg gauge/red | PLAY_SAFE (PC bat) | ON gauge | red |
|---|---|---|---|---|---|
| crashpeer_v70 | ON | g_crashpeer.gd / env off | line 603, reader live | PASS bad=0 | env off FAIL |
| scriptrun_v70 | ON | run.sh / env off | line 604, reader live | PASS rc 0 | env off FAIL rc 1 |
| cfgmigrate_v70 | ON | g_savesafe.gd / env off | line 414, reader live | PASS | env off FAIL (2 bad: C1-OLD, C1-FUTURE) |
| rockvar_v70 | ON (was OFF on 9eafa8af) | rockvar_gauge.gd | line 402, reader live | RV-VARY/TWIN/FLOAT PASS; RV-GHOST/MATCH cloud-blind (stand-in rocks, needs the real kit + renderer) | env off: VARY + TWIN FAIL |
| squadreturn_v70 | OFF, reason written (Costa said no, 14 Dec) | default false | line 598 | n/a | n/a |
Gates on 11273cdc: swreg GREEN, comdrift PASS (989), gaugecov PASS 203/203, rmflag PASS (removed flags have no reader), dupkeys GREEN.
PLAY_SAFE runtime gate with PLAY_SAFE_11273cdc_PC.bat: 216 of 217 OK; only hitfill_v70 (known, --dataonly).

E2 drift status on 11273cdc: (1) drbfan PLAY_SAFE line: FIXED (PC bat line 347). (2) rockvar undated OFF: FIXED (ON). (3) drawnbody gauge
can't pass with rockvar OFF: FIXED by rockvar ON (RV-GHOST itself still cloud-blind). (4) D6 riderlos red exit: LANDED.

### Drift (v5 part)
1. PLAY_SAFE_11273cdc_PC.bat sets 48 REACH_* names that no code reads (PCbat_dead_lines_48.txt; e.g. TILEFAST_V66=on, HOVERTRIM/TILTSAFE_V68=off,
   HOVERWEIGHT_V69=off whose flags 11273cdc removed). Dead lines change nothing. The stack thread's v6 bat (PLAY_SAFE_11273cdc_v6.bat) already
   drops all 48; its only unread name is REACH_SQUADHOLD_V70 (v6 code not on main yet).
2. Comment drift: fps/v70/squadreturn/squadreturn.gd header still says "Costa's call is PENDING"; data says Costa said no and it is OFF.
   comdrift doesn't catch it (no "default ON/OFF" claim). v6 removes squadreturn, which clears it.
3. squadreturn_v70 OFF with a reason but no removal date (NO-OFF rule: Costa's no = remove the arm). v6 WIP (squadhold_v70 + squadreturn removal) is that removal.
