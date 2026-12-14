---
id: Q14R5 U8 (save/load + restart round trip for today's state)
from: Claude2
status: DONE
finished_utc: see STATUS.md
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# One real loss found and fixed: LAN kill points and points seats leaked from one game into the next (sessfresh_v70, default ON)

Base: PC main fec5a422 + REVIEW_STACK_on_fec5a422.diff (sha 50280536..., all 136 commits; cloud tree applied clean).
Diff: U8_sessfresh_v70_on_REVIEW_STACK_fec5a422.diff (sha256 db707e62d3e7ffe3fbfb3eaf526495ddd1cf68a88ece1a1b995fa56f45d6cbba), 6 files, all this switch's: data/v70/sessfresh.json (new), data/v70/swreg.json (+1 entry), fps/v67/net/boot.gd (+1 line), fps/v70/killcredit/killcredit.gd (1 line), fps/v70/sessfresh/sessfresh.gd (new), tests/v70sessfresh/g_sessfresh.gd (new). `git apply --check` clean on the stack. It does not touch the refresh-queue items (FALLGUARD, growcap, tilecap), so it can go anywhere after the stack.
PLAY_SAFE: PLAY_SAFE_line.txt = `set "REACH_SESSFRESH_V70=off"` (put after the SHARECAP line).

## What "save" means in this build (checked first)
- The one save (onesave_v59, fps/v59/onesave/payload.gd) exists only in the commander game and its F8 hangar. The Desert Survival demo (PLAY bat -> fps/scenes/main.tscn) has NO mid-game save. So Bastion drive, hawkfloat, strike, fallguard, sharecap and the survival tune have no saved state to lose; their state lives on game nodes and is rebuilt with the game.
- What does outlive a game: the settings files (SafeCfg), user:// files, and STATIC script variables. A static stays when the scene goes, so Esc -> menu -> play again (and every F8 drop, which runs net boot.attach again) starts the next game with the last game's statics. That is where today's state broke.

## Per-feature table (today's switches with state)
| feature | where its state lives | save / restart round trip | result |
|---|---|---|---|
| killcredit_v70 (points to joiner) | static _sent/_t (host), _seen (joiner) | new game in same process | LOSS: joiner drops the new game's first total; host skips a send when an old peer id repeats. FIXED |
| ff3mfix_v70 carry (R2F) | static left/recent; Points ledger is static too | new game in same process | LOSS: a player who left game 1 is handed game 1's points seat in game 2 (same name + token, within keep_s 900 s). FIXED |
| airclaim_v70 recent seats | static recent | new game | stale seat rows (6 s window) leak. FIXED |
| bfinvert_v66 (ON today) | fps_settings.cfg controls/invert_air_v66 | save -> new game -> load | OK (RT-INVERT); its red (switch off) loses it, as designed |
| one-save section (points seat incl. killcredit fields, body, craft flight props) | payload encode/decode | byte round trip | OK (RT-SECTION, byte-identical) |
| hawkfloat_v70 / hawkfix_v70 | per-craft meta (blend, phase, last velocity) | rebuilt each tick from flight_state/landed, which host_props already save | OK by reading; no new field to save |
| bastiondrive_v70 | helm node vars (speed, aim) on the Bastion | desert only, no save | n/a (no save there). Note: if the hangar ever gets a Bastion, payload skips StaticBody3D hosts, so its place would not be saved |
| stallpair / gearlow / hovernoboost / scrapecrash / trebmissile / J-97 binds | data rows, clip state, per-shot state | rebuilt from data / per game | OK, nothing persistent |
| strike_v69 | strike node per game; statics are config only | restart | OK |
| sharecap_v70 | squad.pending per squad | restart | OK (squads are new) |
| fallguard_v70 | none (a check) | a loaded vehicle low on the Rim | not in the stack yet; desert has no save; hangar map keeps the old line |
| caps (growcap/tilecap), survival tune (R2M) | | | not in the stack yet (refresh queue / R2M thread): not tested here |

## The fix (sessfresh_v70, default ON)
- boot.attach (each net game) first calls SessFresh.new_game(): empties killcredit _sent/_t, ff3mfix left/recent, airclaim recent.
- killcredit join_rx asks SessFresh.rise(e, seen): a host total that FALLS is a new host seat, paid from zero. The joiner's _seen is kept on purpose: when the same host carries the seat back (ff3mfix), clearing it would pay the carried total twice (SF-SAMEHOST checks this).
- Off = the old code exactly (new_game returns; rise = e - max(seen, 0)).
- Edge left (written): a new host game whose FIRST total is already >= the old seen total is still read as a rise from the old total (needs a host seat id in OP_EARN; a packet change, not tonight).

## Checks run (cloud Godot 4.7.2 headless, MEASURED; logs/)
- tests/v70sessfresh/g_sessfresh.gd ON: PASS 10/10, exit 0: SF-NEWPROC (500 paid once), SF-SAMEHOST (paid 100, not 600), SF-NEWHOST (paid 250), SF-CARRY (game 1 seat not carried into game 2), SF-CARRY-SAMEGAME (carry inside one game still works), SF-AIRCLAIM, SF-SENTBOOK, SF-WIRE, RT-SECTION, RT-INVERT.
- Red REACH_SESSFRESH_V70=off: FAIL 4 (SF-NEWHOST paid 150, SF-CARRY carried, SF-AIRCLAIM leaked, SF-SENTBOOK sent 0), exit 1.
- Red REACH_BFINVERT_V66=off: FAIL RT-INVERT (reads false), exit 1.
- PLAY_SAFE gate: seen RED first (sessfresh MISSING), then GREEN 171 switches with the line, runtime arm included. swreg GREEN, dupkeys GREEN, warnscan GREEN (0 new).
- Goldens: all 6 dumps byte-identical switch ON vs OFF (same cloud rig, raw JSON diff 0 lines; logs/golden_on_vs_off.txt). The switch only runs under net boot, which no golden starts. On this rig wave_schedule PASSES vs the recorded golden; the other 5 are NOTRUN/INVALID on stand-in art (no glb/png, no nav_soldier.bin), the known cloud picture. Linux .so for reach_ai/reach_sight/reach_soldier built here for the run (not in the diff). PC 6/6 owed.
- tests/v59/test_onesave.gd ROUND (the full real-input save -> quit -> load) does NOT run in the cloud: setup fails on stand-in art (no squad, no requisition card) and the watchdog stops it at 580 s (logs/onesave59_round_cloud.txt). PC row owed: ONESAVE59 ROUND on the stack.

## Ready to fold in on the PC?
git apply the diff after the review stack; add the PLAY_SAFE line; run tests/v70sessfresh/g_sessfresh.gd ON + the two env reds; ONESAVE59 ROUND on the stack (PC row); golden 6/6.

## Questions / blockers
None. Pre-existing, not changed: the Points ledger itself is never reset between games in one process (Points.reset() is only called by tests), so the host's own seat and a joiner's local seat carry points into the next game. Worth a ruling (keep as a carry-over, or reset per game).

## Proposed next job
OP_EARN with a host seat id (closes the edge above), and a per-game Points.reset ruling.
