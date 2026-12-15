# CRV-05 NEXT10 build: 8 fixes ON + 2 Costa-approved deletes, on 11273cdc + v6 (fce9b2ab)
Stamp: 2026-12-15T01:18Z. Claude2 cloud. Combined diff `CRV05_NEXT10_on_v6_fce9b2ab.diff` (sha256 82b11aa9..., 53 files), per-commit patches in `patches/` (apply in order), PLAY_SAFE lines in `PLAY_SAFE_lines.bat` (CRLF). Tree: /root/w/v7 branch v7n (tag base_v6 = v6).
Note on the split (coordinator 00:55Z: FF3 takes 8, 9, 7, 10): those four were already built and gated here before the split arrived. FF3 can review them instead of rebuilding.

## Items (each: own switch ON in data, env REACH_<NAME>_V70=off = old code, gauge PASS exit 0, red FAIL exit 1; logs/)
| # | switch | what | gauge (red row) | patch |
|---|---|---|---|---|
| 4 | vmapforget_v70 | vehnet forgets a player who LEFT: VMAP row + his "peer\|index" rows in sent_last / corr_due (all grew per join for the whole game) | tests/v70vmapforget (VF-LEFT, VF-ROWS, VF-GROW) | 0001, 0008 |
| 3 | logkeep_v70 | flight recorder moves the last run's heartbeat.log to heartbeat.prev.log before opening (was wiped at every start, incl. after a crash) | tests/v70logkeep (LK-PREV, LK-ONE) | 0002 |
| 5 | (text, no switch) | README V70 banner + title no longer "RTS Sim"; export_path V58 -> V70 (make_friend_build passes its own path, so only the editor default changes); gate tools/v70/upkeep/upkeep.py + checklist row | upkeep.py check (red: selftest on the old text) | 0003 |
| 6 | cmdtick_v70 | cmdbudget input credit per HOST PHYSICS TICK (Engine.get_physics_frames) not wall ms; same bank 12, cap 4 | tests/v70cmdtick (CT-SAME: 0 vs 88 of 120 ticks differ under wall jitter); old tests/v70cmdbudget CB1-CB4 still PASS with it on | 0004 |
| 8 | preloadfail_v70 | preload failures get one main-thread retry; a path still failing is named (PRELOAD failed: ... line) | tests/v70preloadfail (PF-NAME, PF-RETRY; real worker FAILED status) | 0005 |
| 9 | survctl_v70 | REACH_SURVIVAL_NOSHIPS / REACH_SURVIVAL_CONTROL print one SURVCTL line; ignored in an EXPORTED build unless REACH_DEV_CONTROLS=on (editor-binary gauges and goldens keep them) | tests/v70survctl (SC-LOG, SC-EXPORT) | 0006, 0011 |
| 7 | vrowsonce_v70 | vehicle snapshot: shared row part built once per snapshot tick for all joiners; _send_snap body split into _snap_rows (same loop) | tests/v70vrowsonce (VR-ONCE; VR-SAME rows identical on/off) | 0007 |
| 10 | riderhitphys_v70 | a rider's hit rig copies the (static) seated pose on the sim tick in soldier.tick; the per-drawn-frame copy stands down | tests/v70riderhitphys (RH-TICK) | 0009 |
| 1 | DELETE (Costa OK 01:02Z) | flight_plane.gd:34-35 removed: `if c.crash_state=="crawl" and not crawling` right after `crawling = c.crash_state=="crawl"` can never hold. The crawl exit is controller.gd:402-410 (crash_free_t). | none needed (dead branch); parse + gates | 0012 |
| 2 | DELETE (Costa OK 01:02Z) | session.gd early_on() and stall_on() (both `return true`, folded 12 Dec) removed and inlined: 4 early_on() conditions drop the term; the else-message "no answer ... (same network? host up? firewall?)" was unreachable and goes; the stall_on() block is dedented (always ran). brains.gd on() (`return true`, no callers) removed. Gauges: early_pair prints "folded", net_core prints "folded", six_hold _early_on returns true. | parse, deadcode PASS, swdoc/swreg GREEN; LAN pair rows not rerun (behaviour-identical) | 0013 |
(0010 swdoc refresh, 0011 warnscan rename in survctl, 0014 .uid files.)

## Frame numbers (Costa 02:08Z rule)
- vrowsonce: host snapshot work, 7 joiners x 40 vehicles, 200 ticks: 1.39 ms vs 4.50 ms per snapshot tick ON vs OFF (cloud, logs/g_vrowsonce.log). PC row owed: host frame ms in a 7-seat LAN game.
- cmdtick, riderhitphys, survctl, logkeep, vmapforget: no per-frame work added (one int read / a 4-15 node copy moved from frame to tick / one string check cached / file rename at start / dict erase on leave). preloadfail: a retry only on a failure (main-thread load = possible hitch, only when an asset is already broken). PC row owed only for vrowsonce.

## Gates on HEAD (tree = v6 + all of the above; PLAY_SAFE = v6 bat + these 7 lines)
swreg GREEN, dupkeys GREEN, flagdoc GREEN, rmflag PASS, exledger GREEN, covmap GREEN, growscan GREEN, u5scan GREEN (0), deadcode PASS, lint_skip PASS, sound PASS, upkeep PASS, v70hdr GREEN, swdoc GREEN, warnscan GREEN (0 new; first run caught a shadowed "exp", fixed in 0011), playsafe_gate: all 7 new OK (hitfill_v70 = the known data-only exemption), import 0 parse errors.
Goldens (cloud, GOLDEN_DIRECT, runner flags the missing .so as CRASH in both trees, so compared dump vs dump): boot_world, flight_tape, soldier_trace, wave_schedule SAME as v6 base; hit_table / damage_table dumps empty in cloud = PC row. riderhitphys can move hit_table/soldier_trace on the PC only if riders are hit before their first drawn frame: PC golden row owed.

## Not mine
R6_LOADFINISH (loadfinish_v70) review arrived in this thread at 00:57Z; I did not build it. Forwarded to the coordinator.

## G6 review (01:26Z)
- MED vrowsonce 0/1 joiner cost: take the reviewer fix cead81cf (2+ joiners guard + VR-WIRE row).
- LOW preloadfail :189 + LOW logkeep .prev order: fixed in fix_G6_lows_on_82b11aa9.diff (sha 38c1cc51, patch 0015); both gauges PASS.
- INFO survctl: a PC bisect bat that uses REACH_SURVIVAL_CONTROL/NOSHIPS in an exported build needs REACH_DEV_CONTROLS=on (no v6 bat line uses them).
