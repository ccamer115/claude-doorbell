# W1 (Costa n02 "Reached base in about 5-7 s, not about 40 s"): where both numbers come from, plus flyineta_v70 ON (Claude2 cloud, 15 Dec ~09:20Z)

**Answer:** neither number was on screen. The game only showed the distance to the pad.
- **The "40 s"** was our own estimate (CRV17C N01, R3 NOTE_COVERAGE "~35-40 s"). It was measured in the cloud from the old v1.2 start, 8.15 km out at 7,000 m: 33.9-38.5 s.
- **The "5-7 s"** is the stretch from the base dropping in to being there. The base drop fires at 1,600 m from the pad. Measured again today, it fires **6.9 s before arrival** (N01 v2 found 5.7 s on the old start).

So nothing was mis-timed; the base appears and you're there. The real flight is much longer.

**Today's stack** (v7d; g19fix far start 15.6 km out, FLYINALT 4,105 m AGL; cloud, flat ground), flown aimed (W + boost, nose on the line to the pad):

| | time from the fly-in start |
|:--|--:|
| base drop (1,600 m) | 78.6 s |
| at the base (< 400 m, < 500 m AGL) | **85.5 s** |
| hands-off (no input) | never comes down to the pad; crashes at 59.9 s, 4.5 km out |

## Fix: show the real time (flyineta_v70, ON; PLAY_SAFE `set "REACH_FLYINETA_V70=off"`)
- **The marker:** the fly-in pad marker now reads `ANVIL PAD  12.3 km  ·  1:05`. The time is the flat distance over the craft's closing speed toward the pad, so it is the player's own number and it updates live.
- **No time is shown** when closing at under 20 m/s (turning away, hovering) or inside 300 m.
- **Off:** the distance only, as before.
- **How close the time is** on the real fly-in row: at 5 s it showed 1:24, which predicts 89 s against the real 85.5 s. Every sample from 30 s on was within 25% of the time left.
- **Files:**
  - fps/v70/flyineta/flyineta.gd and data/v70/flyineta.json (new);
  - fps/v69/flyin/flyin.gd (a preload const plus the marker text line);
  - swreg entry;
  - tests/v70flyineta/ (g_flyineta.gd unit, fe_run.gd real fly-in, run.sh).
- **The switch read:** once (envonce clean).

## Checks
- **Gauge:** `GODOT=... sh tests/v70flyineta/run.sh` (about 4 min) gives "FLYINETA run.sh: GREEN (red failed as it must)". Output: run_sh.txt.
  - Unit FE1-FE5 PASS; off: FE1 and FE5 FAIL.
  - Real fly-in, ON: FE-SHOW (9 of 9 samples show a time) and FE-TRUE PASS.
  - Real fly-in, off: FE-SHOW FAIL (0 of 9).
- **Gates** (gates.log): all green. one_damage shows the old aa.gd:242 only.
- **Pre-existing noise:** `Cannot call method 'get_width' on a null value` in the cloud boot appears with the fix off too. It is a cloud art gap.

## Where
- **Diff:** `flyineta_on_envread.diff`. It sits on the U6_ENVREAD diff: chain 40c89b29 + v7d + Q3/S6 + byeonce + envread. It touches only the files above.
- **Bat:** `PLAY_SAFE_40c89b29_v7d_q3_s6_byeonce_flyineta.bat` = the previous bat plus the FLYINETA line after BYEONCE.

## For Costa (taste)
If he'd rather the flight itself be shorter (85 s is long), the start options with measured times are in CRV17C/N01/v2 (for example 4 km out at 2.5 km up gives 17.6 s). They were measured on the old start height, so they would need a re-time on today's numbers.
