# COSTA 01:52Z - STALLTABLE verdicts (page db, read by broker; his notes verbatim). Message: "Just left my verdicts."
Rule of reading: "N max (M shift)" = top speed N without Shift, Shift boost to M. Stall values he did not touch stay as they are in the table (own/set stalls: Lance 75, Moth 44, Drawbridge 50, Crossbow 40, Ballista 40, Trebuchet 40).
## Speed verdicts (DENY the proposed number; his number replaces it)
- Lance: 260 (300 with shift)            [table proposed 300 / shift 375]
- Bombard: 220 (250 with shift)          [was 300 / 360]
- Moth: 280 (320 with shift)             [proposed 300 / 345]  -> Moth (space) follows: approved "follows the Moth row" = 280 / 320
- Dragonfly: 260 (300 with shift)        [was 300, no Shift]  (it now gets a Shift value 300)
- Hawkmoth: 220 (250 with shift)         [was 300, no Shift]  (it now gets a Shift value 250)
- Drawbridge: 160 max (200 shift)        [was 203 flown / Shift 283]
- Crossbow: 120 max (160 shift)          [was 162 / 212]
- Ballista: 140 max (180 shift)          [was 180 / 235]
- Trebuchet: 120 max speed               [was 150; Shift stays "push only"]
## APPROVED unchanged: Lich (keep 122), Cicada/Amalgam dropship (no change), Moth (space) follows Moth.
## APPROVED physics fixes: F1 healthy wing for Lich, Dragonfly, Hawkmoth; F2 Moth on stall flight (skip 0, induced 0.8; needs the HOVER->FLIGHT row); F3 Lance high-altitude push 0.9 -> 0.6.
## DO
1. Fold all of this into ONE scoped data diff (v7, ON): per-craft switch lines as in the table's `fold` fields; each change its own switch (or one data switch with a per-craft gauge) + gauge that flies the row and checks the number + red (switch off = old number) + PLAY_SAFE line.
2. DERIVED STALLS: Bombard, Dragonfly, Hawkmoth stall was 28 % of top (84.9 at top 300). With top 220/260/220, decide per craft: keep 84.9 or re-derive 28 % (61.6 / 72.8 / 61.6). Costa did not say. Pick the one that keeps flight sensible with the new push (check the climb/level-flight rows) and WRITE THE CHOICE in the diff README so he can flip it. Same for the Shift multipliers (Shift now an absolute value he gave).
3. Re-run the 75-degree climb / full-throttle-level / 30-degree dive model rows for every changed craft and refresh the table page rows (pages/review/STALLTABLE/) with the new numbers; the broker republishes the same artifact.
4. Check the AI waves: wavemix/wavebudget numbers and Dragonfly/Hawkmoth AI behaviour at the lower speed (no regression in pursuit/bomb runs), and the Drawbridge/Trebuchet drop-in (fly-in entry boost 80 % of stall) still reaches flight.
5. This needs a PC frame/feel row (flight feel); list it.
