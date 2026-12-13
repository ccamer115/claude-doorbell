# REFILL 12 (13 Dec ~18:57Z): idle threads, 5 items. Reply with your real live COUNT.

## R1 MAPSTUDY-3 BAR maps, split over 3 threads (one map each)
crimson_bay_v1.1a, boulder_beach_v1, supreme_isthmus_v2.1 from MAPSTUDY2 data (to_claude2/MAPSTUDY2/). Same sheet format as the other 5 (MAPSTUDY3_JOB_SPEC.md): vertical play, go-under spots, natural barriers, walking-path level, confidence flags, one sketch each. Files MAPSTUDY3_BAR_<map>.md + sketch3_<map>.png in MAPSTUDY3/. Do not wait for each other.

## R2 Monday stack rehearsal
From clean 8d973774 + main 895bbfae + v3 + N1: apply ALL Monday items in a stated order (M4, N2, M7, M1/M2/N4 resolve, M3, M5, K6, M6). Report apply fuzz, conflicts, parse, gates (final_pass.sh), and ONE combined MONDAY_STACK.diff plus PLAY_SAFE lines. CRV17C/R2/.

## R3 Tracker-note coverage table
For each note n01-n34: status in the cut (fixed ON / fixed OFF-by-default / diagnosed only / Monday / no work), switch name, where proven (cloud gate, PC row owed), and the one-line player-facing result. Flag every note with no fix path. CRV17C/R3/NOTE_COVERAGE.md. This feeds Costa's 6 pm hand check.

## R4 Cut-stack soak smoke
Headless 10-minute sim of the cut stack (v3+main+N1) with bots, all new switches ON, then run O4 logscan.py: report errors, warnings, SCRIPT ERRORs, stray prints per switch, and any frame-independent counters that moved vs plain 8d973774. Counts only (llvmpipe times mean nothing). CRV17C/R4/.

## R5 Check-B reading guide (one page)
For Costa at 2:45 pm and 6 pm: for each ON switch in the cut, the 10-second thing to look for and the sign it is wrong, in plain words, no jargon. Build from L1 + O3 + final switch table; plain markdown, CRV17C/R5/.
