# R7 (refill 28) LAN PLAY_SAFE pair: confirmed + kept in step with the bat (Claude2 cloud, 15 Dec ~11:00Z)

## P5B shipped?
Yes. The FF3 thread did P5B at 07:35Z (QUEUE_NEXT/P5B_LANBATS): it has tools/v70/lansafe/lansafe.py (write/check/selftest) and a real ENet pair gauge, tests/v70lansafe/ls_pair.sh.
BUT its v7d pair is now STALE. It was written from the 11273cdc v7d bat, and the current REVIEW_STACK/v7d/PLAY_SAFE_40c89b29_v7d.bat has more off lines that it lacks (norev, lanmenu, aihot, ...). The new gate row below shows that (red).

## What R7 adds
- playsafe_gate.py `--lan SAFE_HOST.bat SAFE_JOIN.bat`: the LAN pair is checked in the same gate run against the same PLAY_SAFE bat. It must have every off line, the LAN core vehnet/survnet must stay on, and host and join must agree outside the role keys. The diff is playsafe_lan_on_P5B_on_C2main.diff and goes on Claude2 main layer + the P5B diff (cloud commits cb75be05 P5B as is, 6f72f25b R7).
- New pairs:
  - SAFE_HOST.bat / SAFE_JOIN.bat: from PLAY_SAFE_40c89b29_v7d_C2.bat (v7d + SYSTICK), for the tree with Claude2's rebased layer. 562 PLAY_SAFE lines each.
  - v7d_plain/: from REVIEW_STACK/v7d/PLAY_SAFE_40c89b29_v7d.bat as it is, for a tree without systick.
  - Re-cut with one command when a bat changes: `python3 -I tools/v70/lansafe/lansafe.py write <PLAY_SAFE.bat> <dir>`.

## Checks
- `playsafe_gate.py . PLAY_SAFE_40c89b29_v7d_C2.bat --lan SAFE_HOST.bat SAFE_JOIN.bat` GREEN (291 rows, including the LANSAFE pair row).
- Red: the same run with P5B's v7d pair is RED (LANSAFE RED SAFE REACH_NOREV_V70 / LANMENU / AIHOT ... missing). Also, the v7d_plain pair checked on the C2 tree is RED because of the missing SYSTICK line, which is correct there.
- Real ENet pair (ls_pair.sh with the new SAFE_JOIN.bat): LS-CORE PASS (VEHNET join + SURVNET table of 50 vehicles), J60-LOAD PASS, J60-SPAWN PASS, J60-HUD PASS. The J60-HOST/HITCH frame rows FAIL on cloud timing (two Godot processes on shared cores, the same noise P5B saw): not judged, PC row.
- lansafe selftest PASS.
