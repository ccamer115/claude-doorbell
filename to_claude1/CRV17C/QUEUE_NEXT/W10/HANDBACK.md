---
id: W10 (QUEUE_NEXT refill 7: next 3 open red items)
from: Claude2
status: DONE
finished_utc: 2026-12-14T20:20Z
machine: cloud
weekly_usage: unknown (threads cannot read Settings > Usage)
laptop_health: na (cloud only)
---
# 3 open reds closed on cdd5b0f4: Warthog A1 already fixed (proof), nocapaim red made to bite (tests-only diff), ff3mfix gauge run green with red

Source of "open red": RED tracker section B is fully owned by R1-R10, so the open reds are the 3 non-owed fails in Q14R5/U6/GAUGE_RUN.md
(REAL FAIL seatrole/seatgun/ff1fix A1, RED INERT nocapaim, NOT RUN ff3mfix). poolwarm_v70 (OFF IN DATA) skipped: it already has a written reason + dated laptop row (CRV04/D/OFF/poolwarm_v70).

Tree: cloud cdd5b0f4 (8d973774 zip + 895bbfae + be98dcaf + cb14c736 + 3b73c817 + fec5a422 + cdd5b0f4 diffs, all clean) + T1 hogsalvo 04 + 05 + U2 02 (the v2 stack's Warthog commits), Godot 4.7.2 headless, art rig (src_3369a934 + placeholders).

## 1. seatrole/seatgun/ff1fix A1 "lone Warthog DRIVER claims the pod: paid heavy" = CLOSED, already fixed in cdd5b0f4 (no new code)
- Diagnosis: the heavy came from the J-97 salvo branch: the old rule gave any bound salvo to the "pilot" (driver) seat, and warthog_rocket got a salvo bind at 16:38Z. T1 03 (airclaim _salvo_seat, in cdd5b0f4) and U2 02 (_salvo_gun, v2 stack) give the salvo only to the seat that fires it. GAUGE_RUN ran on REVIEW_STACK v1 before T1 03.
- Proof (logs/i1): cdd5b0f4 alone PASS 16/16; cdd5b0f4 + hogsalvo 04/05 + U2 02 PASS 18/18 rc 0; the old rule (REACH_AIRCLAIM_CONTROL=salvoseat) FAILs A1 "got heavy want small" (+ L5/L6/A6), rc 1; red (-- red, seatrole off) FAIL bad 11.
- All 3 switches (seatrole_v70, seatgun_v70, ff1fix_v70) share this gauge, so all 3 rows go green on the v2 stack.

## 2. nocapaim_v70 red inert = FIXED (gauge only)
- Diagnosis: desert_nospirit_v70 (ON) removes the Spirit from the desert, so there is no cap_ target and REACH_NOCAPAIM_V70=off still PASSed. nocapaim still guards the world where the Spirit is there (nospirit's PLAY_SAFE line), so the switch stays.
- Fix: tests/v70g19fix/test_capaim.gd pins REACH_DESERT_NOSPIRIT_V70=off by default; `-- --nospirit` keeps the stack's data world. Verdict line prints both switches.
- Diff: W10_nocapaim_gauge_spirit_on_cdd5b0f4.diff, sha256 5982e19e106c3f4e..., 1 file (tests only), applies clean on cdd5b0f4 (checked) and the v2 stack.
- Gauge (logs/i2, full desert game, measured):
  - ON: PASS 0 capital targets (Spirit there, 0.4 km from the Lance) rc 0
  - red REACH_NOCAPAIM_V70=off: FAIL "cap_spirit at (475, 55, 0)" rc 1  <- the red now bites
  - stack world (-- --nospirit) ON PASS, and its red PASS too (inert by design: no Spirit), both rc 0
- No game code, no new switch: PLAY_SAFE unchanged (nocapaim's existing REACH_NOCAPAIM_V70=off line).

## 3. ff3mfix_v70 gauge NOT RUN = CLOSED (verified)
- tests/v70ff3m/g_ff3m.gd on cdd5b0f4+Warthog commits (logs/i3): `-- fix` PASS legit_bad=0 attacks_through=0 rows=37 rc 0; red `-- on` (ff3mfix forced off) FAIL legit_bad=6 attacks_through=2 rc 1 (S1 seat-swap rounds, R1-R4 rejoin points/Marines); `-- off` FAIL 2/5.
- The runner missed it only because covmap had no form for it before U6 fix 2 (in v2, RS 160/171). No change needed.

## Bonus (running at hand-back)
- hawkfloat_v70 red TIMEOUT row: red REACH_HAWKFLOAT_V70=off finished in ~5 min here (rc 1, logs/i4). The 5 must-fail rows FAIL (NOFEET, PAD, SETTLE, PULSE, LIGHTS), so the red bites. TAKEOFF, LAND and PRESS, which should pass with the switch off, also failed on this cloud rig: the Hawkmoth is placeholder art here (diag shows airdmg 'down' 8% hp, hull gap -0.30). Owed: one laptop red run with the real gigas art before that row counts as clean. The U6 runner's 2-min cap was the TIMEOUT, not a hang.

## For the stack thread
Land W10_nocapaim_gauge_spirit_on_cdd5b0f4.diff after any commit (touches only tests/v70g19fix/test_capaim.gd). Items 1 and 3: mark the U6 rows green, nothing to land. Not pushed to sync.
