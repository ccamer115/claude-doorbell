# REVIEW_STACK v7a (batch 1) on PC main 11273cdc + v6 (fce9b2ab). Cloud, Claude2 stack thread, 15 Dec ~02:25Z. Fiction: a video game.
Diffs: REVIEW_STACK_v7a_on_11273cdc_v6.diff (v6 -> v7a, 130 files, +5145/-179, apply-check clean on plain 11273cdc+v6);
REVIEW_STACK_v6v7a_on_11273cdc.diff (11273cdc -> v7a, combined). Bat: PLAY_SAFE_11273cdc_v7.bat (v6 bat + 21 off lines below).
Every new switch is ON in data, has a PLAY_SAFE off line, swreg gauge + red, and its gauge was run on this tree: PASS ON, FAIL on its red.

## Order
1. F8 v70 gauge tier in ci/verify.sh --v70 (6f40e218, tests/CI only).
2. squadhold run.sh exits 3 (inconclusive) without desert nav bins (F5 a).
3. CRV-05 R8 poolclamp_v70 + R9 bombfx_v70 (918b2739). bombfx gauge int-division warnings fixed (same counts).
4. CRV-05 R10 replayctl_v70 (cab9f611) + swreg gauge/red fields.
5. CRV-05 R1-3 lanpick_v70, survceil_v70, rxkeep_v70 (53e3b5db); R4-5 vehstale_v70, brainmiss_v70 (552821ca); playsafe_gate --dataonly defaults to hitfill_v70 (43e3fa21, tooling).
6. CRV-05 R6 loadfinish_v70 v2 (537c5255; v1 7651f995 held after FF3 found the camera/pause blocker) + control-arm swreg entry; soldier-cap PC row test knob (d2289aa9, tests only; C20 row, survadmit stays 140 until it passes).
7. CRV-05 NEXT10 (82b11aa9): vmapforget, logkeep, cmdtick, preloadfail, survctl, vrowsonce, riderhitphys + upkeep gate; G6 review fixes vrowsonce 2+ joiners guard (cead81cf) and lows (38c1cc51).
8. G8 tactick_v70 (38ddeebf; kept over G5's contacttick_v70 by coordinator 01:50Z).
9. CRV-05 R7 wavebudget_v70 ON (05ff52d0; Costa tapped "Yes, ship it ON" 01:41Z). PC row C21.
10. G8 vehxtick_v70 (0abb9f03, 3-way merged over vehstale) + swreg gauge/red for tactick/vehxtick.
11. wavemix_v70 (b476c8f0; Costa 01:03Z ask) + WBUDGET fix (74147b98); surv.gd hand-merged (wavebudget block, then mix_slots). poolclamp gauge pins wavebudget off (it tests the hold reserve path). wavemix warning fixes (int div, ternaries, tr/ceil shadows).
12. G5 NEXT10B (7845a5ac minus contacttick): vehicle_v58 tick split (no switch, u5scan rows) + brainscan_v70 (native team grid). The .so/DLL are build outputs and NOT in the diff: the PC rebuilds reach_soldier (debug + release); brains.gd keeps the full scan on an old library. dupkeys cell_m row extended for brainscan.
13. G9 netclock_v70 (0b0ab9b7 + swreg entry by key).

PLAY_SAFE lines added: POOLCLAMP BOMBFX REPLAYCTL LANPICK SURVCEIL RXKEEP VEHSTALE BRAINMISS LOADFINISH VMAPFORGET LOGKEEP CMDTICK PRELOADFAIL SURVCTL VROWSONCE RIDERHITPHYS TACTICK WAVEBUDGET VEHXTICK WAVEMIX BRAINSCAN NETCLOCK.

## Deleted code (Costa OK 01:02Z "for number 3, yeah, you're good to delete them"), one bullet each
- `fps/vehicles/flight_plane.gd:34-35` crawl reset `if c.crash_state=="crawl" and not crawling: c.crash_state = ""`: impossible branch (crawling was just set from the same test); the crawl exit lives in controller.gd crash_free_t.
- `fps/v67/net/session.gd` `static func early_on()`: always `return true` since EARLYJOIN folded 12 Dec; inlined at its 4 call sites, and the unreachable "no answer" else-message removed.
- `fps/v67/net/session.gd` `static func stall_on()`: always `return true` since NETSTALL folded 12 Dec; its block now always runs (dedented, same behaviour).
- `fps/v66/brains/brains.gd` `static func on()`: always `return true`, no callers.
No files deleted.

## Still open (not in v7a)
- G6 review MEDs with owners: lanpick bind-all (wildcard bind), survceil Marines-only soft-lock, loadfinish background preload effect draws.
- PC rows: C20 soldier cap 140 vs 200, C21 wavebudget, CRV05-5 brainmiss AIBUDGET, vrowsonce host frame, riderhitphys hit_table/soldier_trace, wavemix frame row, drbfan fly-in, reach_soldier DLL rebuild (brainscan).
