---
id: F3 (refill 16): every Tue PC row has a one-command runner
from: Claude2
status: DONE
finished_utc: 2026-12-15T00:45Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# Every scripted Tue PC row is now one command. What stays by hand is people, looks, LAN pairs and long survival play.

Base: PC HEAD 11273cdc (cloud tree = 9eafa8af + MAIN_9eafa8af_to_11273cdc). Fiction: a video game.

## The commands (run from the game tree root)
| runner | covers | where |
|---|---|---|
| `python -I tools\v70\c1rows\c1rows.py all --who=PC` (D1, in the tree) | A1-A3, B1-B3, B5-B9, B14, B18, C1, C2, C5, C6, C16, E6, N1-N3, L3 | D1_RUNNABLES/README.md |
| `... c1rows.py all --who=LAP` on the laptop | L1 n18, L2 poolwarm | same |
| `RUN_PC_ROWS.bat -Block ALL` (Y9, now 94 rows: 37 judge, 9 record, 48 pointer/manual) | the same rows plus B15/B15b/B16a-e/B20/B21/C13; NEW B23 squadhold, B24 netquit | Q14R7/Y9 (ps1 sha f52e5d5b) |
| `PCTIME\SQUADBRAIN_AB.bat` (C17), `PCTIME\SPLITS_AB.bat` (C18), `PCTIME\SEATCAP_AB.bat` (C19) | squad brain cost, brain/wave/motion splits, 7-player host fps | Q14R7/B8, Q14R7/PCTIME |
| `PCTIME\NETQUIT_AB.bat` (NEW) | N1 x-netquit ON 3 quits and its red, in one command: applies red_noclear.patch in place, the quits must crash, reverts, checks git clean | Q14R7/PCTIME (sha 31ac23e3) |

## The three named rows
- **squadhold**: Y9 row B23 = `tests/v70squadhold/run.sh` (want `SQH SUM pass=5 fail=0`). It has two reds: REACH_SQUADHOLD_V70=off and SQH_RED_SINK=1 (H5 ground detector). It runs once the v6 stack is on the PC; -Preflight says SKIP until then. Still by hand: one look at the banner and the SQUAD marker on screen, because headless has no camera.
- **E4** (QUEUE_NEXT/E4, squadreturn + squadwatch on a far respawn): **no longer a row.** squadreturn is OFF on 11273cdc and removed in v6, and squadwatch was removed with Costa's OK (23:52Z). The E4 gauge reads both, so it can't run. Its question (do Marines fall without squadwatch?) moved to squadhold H5. If the X7 list's E4 (ELEPHANTDROP wall line) is meant instead, that row is a Costa look (below).
- **N1 netquit**: one command with its red (NETQUIT_AB.bat). Cloud check on 11273cdc: the red bites (`NETQUIT pcred FAIL clean 0/1 exit codes: 134`) and quit_clear.gd is clean in git afterwards. The ON arm is plain nq.sh; D1 ran it 3/3 in the cloud and my ON run printed a clean quit. Harness note: nq.sh always exits 0, so both runners judge on its `NETQUIT <label> PASS` line, not the exit code.

## Still by hand, and why
- **People at the controls (no gauge exists):** B4 fly-in crash-land, B10 gear low pass, B12 Rim basin drive, N4 Crossbow feel, plus the by-hand tails D1 lists (B5 hand landing, B8 Shift/heavy push, flight_tape re-record).
- **LAN with people (PC host + laptop joiner):** D1-D8, B13 strike ring. B21 netpair run_all.sh is the scripted part.
- **Costa looks or listens:** E1-E13 (incl. E4 ELEPHANTDROP), drbc12 host-check, the removal list, hitlod A/B/C.
- **Long survival play or a readout someone judges:**
  - B14 stand-down at 20:00 and C2 host to 15:30 (both gauges are one command);
  - C3 Q13 frame rows, C7 SPIKES61, C8 brainfixlag wait, C9 R2L call counts on a scratch copy, C12 30-min LAN memory, C14 tilecap, C15 G200 + cold load, the rest of C16 (Q27).
- **Needs another step first:** A5 R2K red batch (a per-test table to walk), A7 Hangar twice (one command, after the R2N tiers), B9 gear_pair host + joiner, B17 NOSPIRIT red (needs the R22 line text), B19 crash-roll timings (windowed readout), B22 three art tests, L3 after the first signed cut, N3 glb copy first, B6 apply93 needs the pkg path.

## Checks run
- PC_ROWS_TUE.ps1: parses; -List shows 94 rows; -Preflight B23 SKIP (needs v6) and B24 ready on 11273cdc.
- NETQUIT_AB red arm, run for real in the cloud on 11273cdc: the red bites, the restore is verified, exit 0. A first draft judged nq.sh's exit code and read RED-NO-BITE; it was fixed to read the NETQUIT line. That draft's miss was the self-check failing once.
- ON arm: not repeated 3x in the cloud (a host boot is ~400 s here). D1 already has it 3/3.

## Ready on the PC
Order: `RUN_PC_ROWS.bat -Preflight -Block ALL`, then c1rows `--who=PC`, then the PCTIME bats in a quiet window (SEATCAP ~45 min last).

## Proposed next job
CRV-05 risk 6 (taken in this thread).
