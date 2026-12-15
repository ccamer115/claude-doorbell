# Y4 (refill 34): SAFE-bat rehearsal. A join that fails on the full LAN bat succeeds on the SAFE pair. Claude2 cloud, 15 Dec. Fiction: a video game.

## Result
On a real two-process ENet pair (127.0.0.1), a friend whose copy of the game has one broken switch **cannot join on the full LAN bat** and **joins, starts, spawns on the ground and gets the HUD on the SAFE pair**. The healthy control joins on the full bat. All three rows are measured in the cloud.

| Row | Host | Friend | Result |
|---|---|---|---|
| Y4-A control | full LAN bat (SURVIVAL_JOIN.bat env) | healthy copy, full bat | **PASS**: J60-LOAD (started 27 s after launch), J60-SPAWN (on foot at 1.4 s), J60-HUD |
| Y4-B the failure | full LAN bat | **broken copy**, full bat | **FAIL (as wanted)**: "Cannot join: your game is build Y4-BROKEN-ON-THIS-FRIEND but this server runs build 70.0.0+dev ..." Host refused the HELLO, friend never in the game |
| Y4-C the fallback | **SAFE_HOST.bat** (V5 v7e pair) | same broken copy, **SAFE_JOIN.bat** | **PASS**: J60-LOAD (started 25 s after launch), J60-SPAWN (on foot at 1.2 s), J60-HUD (8 controls); host saw the friend's body unfrozen at 31 s |

The "broken switch": the friend's copy has fps/v70/hellobuild/hellobuild.gd changed so hellobuild_v70 sends a garbage build id (tests/v70y4/fault_hellobuild.patch; test copy only, never in the build). The SAFE pair turns hellobuild_v70 off on both sides, so the broken code never runs and the join goes through. A switch that only misbehaves while it is ON is exactly what the SAFE pair can rescue.

**What SAFE cannot rescue:** a parse error or missing file in any script on the join path (the code is loaded whether its switch is on or off), a different net protocol, or a different game build. Those need the host's build folder copied to the friend again (runbook row "Refused: build / version").

Frame rows (J60-HITCH, J60-HOST) are printed but are not part of the verdict: two Godot processes on shared cloud cores, the same noise R7 and P5B saw. Those are PC rows. The 1 SCRIPT ERROR in each log is terrain_view.gd:143 (missing terrain png in the cloud's stand-in art), the same on every arm.

## How to run
- `GODOT=<godot> tests/v70y4/y4_pair.sh <label> <port> <HOST_BAT> <JOIN_BAT> <JOIN_TREE>`: one row. The host runs this tree with HOST_BAT's REACH_* lines and the joiner runs JOIN_TREE with JOIN_BAT's lines. The verdict is J60-LOAD + SPAWN + HUD; a refused join is ended 10 s after the refusal with a J60-LOAD FAIL line.
- `GODOT=<godot> tests/v70y4/run.sh <FRIEND tree> <SAFE_HOST.bat> <SAFE_JOIN.bat>`: the gauge. Arm 1 (full + broken) must FAIL and arm 2 (SAFE + broken) must PASS for GREEN. FRIEND = a copy of the tree with fault_hellobuild.patch applied. (The rows above were run one by one with y4_pair.sh. run.sh wraps the same two calls and was not run again; about 7 minutes in the cloud.)
- Cloud rig: tree ~/w/v7d = 40c89b29 + v7d + X4 v3, with the v7c rig's ignored files copied in (nav bins, .so, stand-in glbs, r16), then --import. Friend copy ~/w/y4friend = hardlinks + its own .godot + the patched file.

## On the PC (owed)
The same fallback with the real bats on two machines: host SAFE_HOST.bat, laptop SAFE_JOIN.bat (V5 v7e_pair, plus the 2 X4 lines once X4 lands; re-cut with lansafe). Any friend who is refused on the full bat or desyncs: everyone closes and restarts on the SAFE pair (runbook P5, Fallbacks).

## Files
- y4_safe_fallback_tests_only_on_x4v3.diff: tests/v70y4 (y4_pair.sh, run.sh, fault_hellobuild.patch), tests only, on X4 v3 (40c89b29 + v7d + X4 patches 0001-0004)
- logs/: run_*.txt (each row's script output) and filtered host/join logs (the full logs are 0.3-5.5 MB each and stay in the cloud tree)
