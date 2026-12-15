# P5B / R28 R7: PLAY_SAFE LAN pair SAFE_HOST.bat + SAFE_JOIN.bat (Claude2 cloud, FF3 thread, 07:35Z 15 Dec)

## The trap (why not a copy of the single-player PLAY_SAFE)
PLAY_SAFE_40c89b29_PC.bat line 484-485 sets REACH_VEHNET_V67=off and REACH_SURVNET_V68=off ("vehnet 14 Dec" block). In a LAN game that turns off
vehicles over the net and the survival run over the net: the joiner loads and walks, but sees no waves, no vehicles, no Firebase state.
Measured on a real ENet pair (cloud, 40c89b29 + FF3): a plain copy -> joiner prints no "VEHNET on: join" and no "SURVNET join: vehicle table" (LS-CORE FAIL, ls_pair_red_naivecopy.txt).

## What it is
tools/v70/lansafe/lansafe.py write <PLAY_SAFE.bat> <dir>: SAFE_HOST.bat / SAFE_JOIN.bat = the LAN launcher from the one build list (batenv play_env.json:
same game env both sides, role lines, the joiner's find-the-host script) + every REACH_* line of the PLAY_SAFE bat in order, except the role keys
(REACH_NET_V67/NAME) and the LAN core kept ON (vehnet_v67, survnet_v68). Logs: safe_host.log / safe_join.log.
lansafe.py check <host> <join> [<PLAY_SAFE>]: RED if the two differ outside role keys, LAN core off, role wrong, or any PLAY_SAFE off line missing. selftest 5/5 (reds seen failing).

## Files
- SAFE_HOST.bat (849935e0) + SAFE_JOIN.bat (bddd0c22): for 40c89b29 + FF3 lines (from PLAY_SAFE_40c89b29_FF3.bat = PC bat + the 8 FF3 lines), 590 PLAY_SAFE lines each.
- v7d/SAFE_HOST.bat + v7d/SAFE_JOIN.bat: from R27_Q2_V7DBAT/PLAY_SAFE_11273cdc_v7d_FF3.bat (550 lines). Written with the 40c89b29 play_env.json: the stack should re-run `lansafe.py write` on the v7d tree (one command) if v7d changes play_env.json.
- lansafe_on_40c89b29.diff (tool + tests/v70lansafe/ls_pair.sh), pair logs.

## Checks
- lansafe check GREEN (both sets), batenv pair GREEN, P4 batlint GREEN (0 ERROR 0 WARN) both sets.
- Real pair tests/v70lansafe/ls_pair.sh (J60 lobby pair, env from the bat on both sides): SAFE -> LS-CORE PASS (VEHNET join + survnet table of 50 vehicles), J60-LOAD PASS 19 s, J60-SPAWN PASS. Red: the plain copy -> LS-CORE FAIL, rc 1.
- J60-HOST/HITCH frame rows were noisy (two pairs shared 4 cloud cores): reported, not judged. PC row: one SAFE pair on the real LAN before the demo.

## Runbook line (P5 DEMO_RUNBOOK_26DEC.md item "PLAY_SAFE ... Owed"): host runs SAFE_HOST.bat, every friend SAFE_JOIN.bat (same folder build); never mix SAFE and normal bats in one game.
