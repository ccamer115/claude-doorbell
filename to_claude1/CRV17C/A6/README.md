# CRV17C A6: CRV-02 small findings sweep (Astra + Gemini), 2 patched, the rest with a 1-line verdict. Fiction: a video game.
Base main 8d973774, Godot 4.7.2 Linux headless, cloud. Nothing pushed.
Patch `A6_a6fix_v70.diff` (git apply -p1). Checked clean on: bare 8d973774; +CRV17 3+14; +CRV17 1+2+12; and after CRV17C A1 (both touch world.gd, different places).
Switches in `data/v70/a6fix.json`, default ON, reader `fps/v70/a6fix/a6fix.gd`. PLAY_SAFE.bat lines: `set REACH_NETLAST_V70=off`, `set REACH_BRAINSAFE_V70=off`.

## Patched
**1. netlast_v70 (Astra #8, "a remote pose can remain one update behind"): CONFIRMED and reproduced.**
`world.gd _client_snap` hands a soldier's record to its proxy only when it differs from the record in the delta BASE (the acked snapshot). The base is not what is on screen. Host sends A (acked), then B on base A (shown), then A again on base A before the ack of B arrives: A equals the base, so the codec leaves it out, the client compares A with A, skips it, and B stays drawn until the next change. Fix: compare with the record last handed to that proxy (`_c_noted`, rebuilt each snapshot so removed ids drop out). Off = the base compare.
**2. brainsafe_v70 (Astra #10, "the safe launcher cannot isolate a worker fault"): CONFIRMED.**
`brains.gd on()` returns `true` (brainthreads_v66 folded) and `_rec()` starts ReachBrainPool whenever the class exists, so PLAY_SAFE's brain-threads-off line did nothing. Fix: with env `REACH_BRAINTHREADS_V66=off`, `_rec()` makes no pool (brains stay in GDScript, the same path as a missing library, already run by every cloud gauge). Env unset = unchanged.

## Gauge `tests/v70a6fix/a6fix.gd` (measured; real world.gd `_client_snap` + real codec; real brains.gd `_rec`)
`godot --headless --path . --script res://tests/v70a6fix/a6fix.gd` ; red: `... -- --control=off` (sets both env =off)
| Row | ON | red (env =off) |
|---|---|---|
| NETLAST: A -> B -> A on base 1 | proxy on A (z 5.00), PASS | **proxy stuck on B (z 6.50), FAIL** |
| NETQUIET: unchanged snapshot | +0 note_state calls, PASS | PASS |
| BRAINSAFE: env REACH_BRAINTHREADS_V66=off | no pool, safe-off branch taken, PASS | **branch not taken, FAIL** |
| UNSET: env unset | safe-off branch not taken, PASS | PASS |
ON `A6FIX RESULT PASS` exit 0; red `A6FIX RESULT FAIL NETLAST BRAINSAFE` exit 1. Cloud has no .so, so BRAINSAFE reads which branch `_rec` took; one PC PLAY_SAFE run should show the line `BRAINTHREADS: off (REACH_BRAINTHREADS_V66=off)` and no pool. 0 SCRIPT ERRORs. Not run: the 2-process LAN pair for NETLAST.

## Not patched: verdicts (already covered = owned elsewhere)
| Finding (source) | Verdict |
|---|---|
| Astra #1 / Gemini #1 7th seat | covered: F1 (PC runner) |
| Astra #3 remote walker loses ground | covered: CRV17C A1 (remotewatch_v70) |
| Astra #4 frozen arrival | covered: A4 (A1's SPAWN row also shows the far-arrival case unfreezes with A1 on) |
| Astra #5 stale mailbox address, #6 held body by name | covered: A2, A3 |
| Astra #7 / Gemini memory: shots_sent, shots_rx, view-error rows | covered: F2 (PC runner; not in main 8d973774 yet) |
| Gemini: `ids`, log_rows, CrowdV66 growth | covered: CRV17 3 |
| Gemini: world.gd `order_log` grows | real but tiny: one row per squad order a player gives (hundreds a night). Fold into F2's ring cap when it lands (same file, avoids a clash). |
| Gemini: strike `events`, `ride.rides` grow | tiny: one row per player action/ride; no patch. |
| Astra #9 lost driver correction | no patch: bounded. After the correction window (1.5 RTT + 75 ms, max 400 ms, vehnet.gd:657) the next refused state queues a new correction; worst case a ~0.4 s late snap. |
| Astra #2 release check misses the 7-player 200-live fight | process, not code: the acceptance run (C1 / LAN night rehearsal) |
| Astra: `net_thin_join.gd` prints NET-BW FAIL then `quit(0)` | real, 1 line (`quit(0 if kbit < 1000.0 else 1)`); harmless while the row runner reads the NET-BW line. 63 test scripts share the print-then-quit(0) style, so line scraping is the contract. Not gated here (needs a host). |
| Astra: demo.gd:733 ignores safe_cfg's result | no patch: safe_cfg already push_warns and keeps the old file; the caller has nothing better to do. |
| Astra/Gemini: host applies client hit values within limits, `_host_airhit raw<=200`, `_host_claim 45 m`, ENet bind `*` | accept for a friends-only LAN demo (cheat safety); binding one NIC risks multi-adapter PCs. Post-demo. |
| Astra: friend_pack.gd:50 mounts a pack without an identity check | real (files safety), post-demo: add a sha check against the cut's manifest. |
| Astra: onesave rejects a version mismatch without upgrade; Gemini save_file no migration | by design ("no migration, ever"). |
| Astra: boost.gd:42/64 reset writes a cache the constant branch skips | dead code, harmless; fold cleanup post-demo. |
| Astra: desload.gd:74 timeout lifts the load screen early | by design (watchdog so a stall never traps the player); no patch. |
| Astra: golden judge output not kept; soldier log missing npc60_grid meta | process (C1 / golden lane), not code. |
| Astra: far-pose / card alignment, tacmap3d sort each update, brain_core nearest scan | perf/visual, needs PC timing; overlaps batch 2 items 4/6. |
| Gemini: vehnet noclip, Elephant/Cobra/Walker/Engine sync, AA tgt, missile shaders, perf68, heli2, shell speed, corpses, Lance tick, gdext release, cfg writers, SurvBaseGuns, edgecaps, recorder, cutscene sweep, gm_password, reach_sight, ReachPose, CrowdV66 merge cap, HitRig, blast rays, half-rate, pooled shaders, soot mats, storm, boot RAM | covered: CRV17 1-17, batch 2 1-17, F4, F6 |
| Gemini: hot print() in engines/gearnet/vehnet; R22 hull error each boot; 60+ EDGECAPS warnings | log noise. EDGECAPS covered by CRV17 13. R22 is the space-game capital turret (combat.gd:155) erroring on a map without a hull: a one-line guard, needs a PC boot log to confirm it fires on the desert. |
| Gemini: cobra/grizzly.png missing | refuted on 8d973774: both in fps/assets/req/ (72 pictures). |
| Gemini: climb.gd per-tick BoxShape3D, dropship 0.25 deg pose_clear loop, camera_director casts in _process, vulengines rays in _process | perf, plausible, unmeasured: worth a profile row on the PC before any change. |
| Gemini: joiners integrate bombs by local dt (survnet 615-642) | cosmetic drift on the joiner; host owns the hit. No patch. |
| Gemini: firstshot disables threaded load | by design (GLTF SIGSEGV workaround). |
| Gemini: 2D app.tscn main scene, buried hangar, 811 switches | architecture; hangar RAM is batch 2 item 13. |
