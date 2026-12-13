# CRV17C R2: MONDAY stack rehearsal (Claude2 cloud, 13 Dec ~19:45Z). Fiction: a video game. Nothing pushed. NOT for the 5 pm cut.

## Result: the whole Monday stack applies (one 3-way, merges clean), final_pass.sh PASS, every Monday gauge passes and every red fails
Base = clean 8d973774 + main 895bbfae + I5 v3 + N1 (+ I3 gate tool), i.e. the Q2 cut tree (ALLGATES PASS). Then, in the coordinator's order:

| # | Diff (sha) | Apply | Note |
|---|---|---|---|
| 0 | J8 netloss test hook (2a0527f1) | clean, offset 2 | M4's base (its test hook extends J8's) |
| 1 | M4 respawnhold (be3acdf5) | clean, offsets 1-2 | |
| 2 | N2 rockfade (b859ad9c) | clean | |
| 3 | M7 rockvary (75fb8041) | **plain apply fails on fps/v66/desert/desert_game_node.gd:8 after N2; `git apply --3way` merges clean, no markers** | N2's README says the same (it was built for N2-after-M7). The PC needs `--3way` with this order, or M7 before N2 (both clean) |
| 3b | M7 ADD1 fit gauge (80350ac4) | clean | |
| 4 | M2 salvoclaim (9b7c6758) | clean | |
| 4b | M1_airclaim_on_M2_resolved (N4, 3e5a1832) | clean | |
| 5a | J10 fullkill gauge (434cc18a) | clean | M3's base |
| 5 | M3 lifecount (0d972c79) | clean, offset 2 | |
| 6 | M5 f6guard (b2d22abb) | clean | |
| 7 | K6 savedrill tests (85ba948b) | clean | |
| 7b | **K6 fix savefallback_v70 (this thread, K6_savefallback_v70_MONDAY.diff)** | written here | see below |
| 8 | M6 stormq (c86ece7b) | clean | |

**MONDAY_STACK.diff** (refreshed 19:35Z with the E2 gauge fix, E2_gauge_fix/) = all of the above as one diff on top of the cut tree (8d973774 + main + v3 + N1 + I3): 40 files, +2,261/-17. Stack list: stack_monday.txt (main, v3, N1, I3, MONDAY_STACK.diff).

## K6 fix (as described in K6): savefallback_v70, ON in data/v70/savefallback.json, env REACH_SAVEFALLBACK_V70=off = red
When save.json is missing and save.1.json exists, LOAD offers save.1.json, says "The last save was cut off; loading the one before (save.1.json)", and the LOAD row reads "LOAD (last save cut off: the one before)". Only the missing-file case changes. A present save.json (good or refused) runs the X16 code as before. Files: fps/v70/savefallback/savefallback.gd, client/save/save_ui.gd (+8: load_save, load_row_text), data json, and the K6 drill's check mirrors the game's new path.
- Staged kill after_roll: ON `K6CHECK game=ok(fallback save.1.json)`; **red off: `game=no_save`** (the K6 gap).
- Random-kill drill, ON, 20 kills: 20/20 game=ok, 0 FOREIGN (no torn save accepted).
- **It changes the locked X16 save path** (Claude1 agreed per the Monday plan). Power loss is still not covered (no fsync).

## Gates: P1 final_pass.sh (bats = PLAY_SAFE_N1 + 8 Monday lines, --base 8d973774 --stack stack_monday.txt)
FINALPASS PASS: GATES PASS (APPLY PASS: the stack gives exactly this tree; PARSE 0 bad of 260; OPCLASH PASS (wire ids 34, surv ops 12, unchanged); ENVGATE PASS 0 fails; PLAYSAFE GREEN 65 switches; OFFDRILL MISSING, allowed), PSGEN PASS (66 switches, 0 problems), NAMES PASS (21 names).
With N1's bat alone, PSGEN is RED with exactly these 8 MISSING: airclaim, lifecount, respawnhold, rockfade, rockvary, salvoclaim, savefallback, stormq.

## PLAY_SAFE lines (add after N1's; PLAY_SAFE_MONDAY_lines.txt, full bat PLAY_SAFE_N1_plus_MONDAY.bat, CRLF)
```
set "REACH_AIRCLAIM_V70=off"
set "REACH_LIFECOUNT_V70=off"
set "REACH_RESPAWNHOLD_V70=off"
set "REACH_ROCKFADE_V70=off"
set "REACH_ROCKVARY_V70=off"
set "REACH_SALVOCLAIM_V70=off"
set "REACH_SAVEFALLBACK_V70=off"
set "REACH_STORMQ_V70=off"
```

## Gauges on the combined Monday tree (cloud; logs/gauges)
| Item | ON | Red |
|---|---|---|
| M4 respawnhold (pair, T_RESPAWN held 300 ms, no stand-in heights) | PASS, 0 m snap-back | REACH_RESPAWNHOLD_V70=off: FAIL LOCAL |
| M3 lifecount (J10 pair) | FULLKILL PASS | off: FAIL FULLONE, SPLITONE |
| M2 salvoclaim | PASS 0 bad | off: FAIL 4 bad |
| M1 airclaim | PASS (**run without --fixed-fps**: with --fixed-fps 60 its legal_rate row pays 5/6, because the gauge's rate check uses wall time) | off: FAIL 4 forged + burst |
| M5 f6guard | PASS | (own red in M5) |
| N2 rockfade | PASS | - |
| M7 rockvary | PASS 0 fails | off: FAIL 2 |
| M6 stormq | PASS | off: FAIL 3 rows |
| K6 savefallback | staged after_roll loads save.1.json; 20/20 random kills OK | off: "No save yet" |
| **E2's own gauge** | **FAIL heavy_rate** (wants <= 8 heavy claims/s; M2 allows 12 per craft). PASS with REACH_SALVOCLAIM_V70=off | **FIXED 19:35Z** (E2_gauge_fix/, folded into MONDAY_STACK.diff): with the fix, E2 PASS; its red still FAILs. |

Not run here: the M7/N2 look (Costa D1, laptop), PC/laptop rows each README lists.
