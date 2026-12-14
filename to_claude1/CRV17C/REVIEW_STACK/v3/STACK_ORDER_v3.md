# REVIEW_STACK v3 on PC main e7219965. Fiction: a video game.
Base: e7219965 = cdd5b0f4 + MAIN_cdd5b0f4_to_e7219965.diff.gz (sha 2d9865d3). It already holds stack v2, fold batch 4 (U10), rockpal/ftkkit/rockrange ON, PC5 Bastion, sightgate 1.2, the space removals, aarexit, U3 v2 and strikerange.
Diff: REVIEW_STACK_v3_on_e7219965.diff (sha in SHA256.txt). `git apply --check` is clean on a plain e7219965 tree.
PLAY_SAFE: PLAY_SAFE_e7219965_full.bat. It is the v2 bat plus 14 lines: drbc12 pit/onepane/gear/aft/turret, ftkkit, rockpal, rockrange, rockvar, seatcap, and W4 joinrate/heldcap/pktcap/pktrate/buycap.
Fold batch 3 needs no commit: all 21 of its switches are already folded in cdd5b0f4 (no flag or reader left). Fold batch 4 is in e7219965 as U10.

## Part 1: v3 items built on cdd5b0f4 + v2, carried as one delta commit (a8936940)
| tree commit | item | source diff (sha8) |
|---|---|---|
| 9019a632 | W8 TESTSKIP-OK on netauth2 run.sh + lint_skip file args (Q14R7/W8) | |
| ed6f1c9d | U10 fold batch 4 (7 LOW switches folded ON; coord ruling 19:08Z) [port to cdd5b0f4] | |
| acbedc21 | W5 approvedsnd no-rip fallbacks + sound gate --tree (Q14R7/W5 ed3ddae5) | |
| b5239c95 | T6 01 v70hdr tool (7a6b3a7d) | |
| fe9acdfc | T6 02 fps/v70 file headers, comments only (1056df00) | |
| 672d8ea7 | T7 swdoc status doc (156086e1) | |
| 175f4760 | U7 v70 architecture doc (b03fa9f0) | |
| e5efcb80 | rockpal_v70 ON (coord 20:15Z: quiet PC timing passed; swreg default true; PLAY_SAFE REACH_ROCKPAL_V70=off) | |
| 6f151b2c | W10 nocapaim gauge pins nospirit off (5982e19e) | |
| 096c68ac | spawnslide 8 m snap limit, SOAK2 falling Marines (U1/snapfix eea60377) | |
| f1332b26 | W7 parse fixes (12edd435; rim_drives hunk already in via T9) | |
| 6d92c347 | W4 netred2 (5 net limits ON) + W3 netpair run_all.sh (U3/strikerange/CRV04 A already in) | |
| a138c324 | W8 TESTSKIP-OK on netred2 run.sh | |
| f6317d26 | X5 swreg test_lever notes (97425889) | |

Delta conflicts on e7219965:
- rockpal.json: e7219965's copy kept (already ON).
- netauth2 run.sh: e7219965's TESTSKIP-OK line kept.
- lint_skip.py: W8 file-argument handling plus e7219965's backslash path normalising.

## Part 2: commits on e7219965
| commit | item |
|---|---|
| a8936940 | REVIEW_STACK v3 delta on e7219965 (v2 HEAD 7389e773..f6317d26 from /root/rc; rockpal/batch4 already in e72) |
| fa094371 | X6 test-honesty exit codes (e7609b29) |
| 6dffe0d8 | v3 gate fixes: spawnslide param snap_pos (shadowed builtin), netred2 lambda fr + covmap header (5 switches) |
| 2e8ebee7 | X2 split chingun.ai_tick + snapchunk.host_send (fee1890c) |
| 74a74826 | T6/T7 regenerated on e7219965+v3 with v70hdr/swdoc write (8 headers stale after rock flips; comments/docs only) |
| 88c53965 | X2_rockvar_on_e7219965 (83b3ae3a) |
| 262db1cd | X8_nativestamp_v70_on_e7219965 (8fce34ab) |
| 8aa8d5e2 | X8 seatcap_v70 ON (cb5cb33a; swreg entry seeded, same as the diff's) |
| b883d8a0 | T6/T7 refresh after rockvar/seatcap/nativestamp (comments/docs only) |
| ed4ebb22 U8 ONESAVE59 hangar pin chain 11 (5809c0de, tools only) |
| b4a5792e | rockvar gauge: explicit int stride (warnscan integer_division) |
| 298c7193 | Y8 comdrift gate + comment fixes (420a99c7, swreg hunk redone on v3: 39 defaults set to data) + swdoc/hdr refresh |

The netauth2 covmap switch-map header was re-added on e7219965, because the PC copy of g_netauth2.gd lacks it. It rode in with commit 88c53965.

## Not in v3 (reason)
- Arrived after the 21:00Z freeze; they go in v4: X3 deepscan probe, test only (Q14R8/X3, 8941ad85), Y6 squadwatch_v70 (965a0ba1), Z3 survadmit ON + beetlelines gate (8d1300c0). The MON_1 splits come later.
- X4 tokenname_v70 (QUEUE_NEXT/X4, f936424b): it conflicts with W4 netred2 in fps/v67/net/session.gd and swreg. Its owner must rebase it on v3; it lands as v3 + 1.
- millishield_v70 (V9 A): DROPPED. Costa ruled at 20:53Z for rider damage by line of sight from the impact point (Z1); the replacement comes in v4.
- W6: 8 ON diffs, HELD for Tue 15 Dec PC/laptop rows.
- X1 fans: dropped (Claude1 20:37Z; the PC ports them).
- PC holds kept: badger_r9, ffx02_movers, tacmapreal. rockpal is now ON (coordinator 20:15Z).
