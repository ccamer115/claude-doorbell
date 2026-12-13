# CRV17C Q2: stormq PC row + cut-order rehearsal (Claude2 cloud, 13 Dec ~19:20Z). Fiction: a video game. Nothing pushed.

## (a) PC row
PC_ROW_stormq.md: row PC-STORMQ-1. One survival run to 20:00 with troops alive. Read the `SURVIVAL 20:00 ENDLESS stand-down: D ...` line; D is stats.endless_dropped. PASS / FAIL / VOID (alive 0) / N/A (no M6) wording, and the env-off control REACH_STORMQ_V70=off (no STORM WAIT or stand-down lines; ENDLESS starts still there). M6 is MONDAY, so the row is N/A on the 5 pm cut.

## (b) Rehearsal from a clean 8d973774 (cloud worktree), J4 run_all_gates.sh
| Step | Result |
|---|---|
| 1. main 895bbfae (cca4188e) | git apply clean, 0 warnings, 0 fuzz |
| 2. I5 v3 (61f92b37) | clean; **offsets only** (18 hunks, all fps/v67/net/world.gd, +10/+32 lines because main is first), 0 fuzz, 0 whitespace warnings |
| 3. N1 (4d053704) | clean, 0 warnings. **N1b has not landed** (no file at 19:20Z), so it is not in this run |
| (I3 envgate tool, 27826b33) | clean; gate tooling, as in N1's stack list |
| 4. PLAY_SAFE_N1.bat | used as PLAY_SAFE.bat (CRLF) |
| 5. --import | rc 0, 0 script errors (36 s with a warm cache) |
| **Gates** | **ALLGATES PASS**: APPLY PASS, PARSE 0 bad of 240, OPCLASH PASS (wire ids 34, surv ops 12), ENVGATE PASS (0 fails, 1 warn), PLAYSAFE GREEN 57 switches; OFFDRILL MISSING (allowed) |

## Same + M6 (stormq_v70, c86ece7b) on top: what moves
- M6 applies clean, 0 warnings, no fuzz. PARSE 0 bad of 242 (+2 .gd), OPCLASH unchanged (M6 adds no wire id or surv op), ENVGATE +1 switch.
- **PLAYSAFE goes RED with PLAY_SAFE_N1.bat: stormq_v70 MISSING (58 switches, 1 failing).** Fix: add `set "REACH_STORMQ_V70=off"` (PLAY_SAFE_N1_plus_stormq.bat here). Then GREEN, 58 switches, and ALLGATES PASS.
- Trap seen (not a stack problem): run_all_gates' PLAYSAFE step leaves tests/_playsafe_gate/probe.gd in the tree. If that file gets committed with the next diff, a later APPLY gate says "TREE DIFFERS". Delete it, or don't commit it, before the next gate run. My first M6 gate run was RED for that reason (logs/gates_m6_first_red).

Files: rehearsal.log, stack.txt (cut), stack_m6.txt, logs/gates_cut, logs/gates_m6, PLAY_SAFE_N1_plus_stormq.bat, PC_ROW_stormq.md.
