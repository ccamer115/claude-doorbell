---
id: COSTA_CALLS_1215 part 2 (STALLTABLE)
from: Claude2
status: PARTIAL (table delivered; fold waits on Costa's answers)
finished_utc: 2026-12-15 ~01:45Z
machine: cloud
weekly_usage: not readable from a thread (coordinator fills in)
laptop_health: na (cloud only)
---
# Stall/gravity review table for every craft is ready for Costa; no numbers changed

## What was done (measured vs guessed)
- Tree: 8d973774 zip + chain to 11273cdc + REVIEW_STACK v6 (all diffs applied clean, cloud).
- READ from data/code: top speeds (bfflight air rows, stallpair, g19fix top_x), stall speeds (stallflight craft rows, stallpair, dbstall50, jetstall rows, derived 0.4*top/sqrt(2) = 28 %), thrust_static_g, induced, mass (only Drawbridge has one: flightdmg), size class (crash.json).
- MODELLED (not a game run): level-flight floor at full throttle, 75 deg climb from top speed, 30 deg dive. Python 2D port of stallflight.gd travel + freefall.gd accel/step_velocity (model/sfmodel.py). Port check: Drawbridge old numbers (0.6 push, induced 3.2) give "can't hold level under 113.9 m/s", matching the 114 m/s in the job notes.
- Verified in code: hover craft stall only in FLIGHT mode (stallflight applies() needs flight_state "flight"; hoverweight has no stall).
- Nothing measured in a game run for this page.

## Findings
- Most craft already follow the rules and Costa's later calls (Trebuchet 150/40, Ballista 180/40, Crossbow 162/40, Drawbridge stall 50 + top x0.9 = 203).
- Proposed speed changes: Lance 325 -> 300 (Shift 375), Moth 365 -> 300 (Shift 345; space Moth follows).
- F1: Lich, Dragonfly, Hawkmoth still on the falling-wreck wing (induced 3.2): at full throttle they cannot hold level under 62 / 152 / 152 m/s. Proposal induced 0.8 (the 13 Dec oomph fix).
- F2: Moth skips stall flight (skip 1 from 10 Dec); proposal skip 0 + induced 0.8, stall 44 kept; needs a flight row.
- F3: Lance lancerow alt_static_g 0.9 lets a 75 deg climb last ~106 s / +12 km; proposal 0.6 (Costa's 10 Dec fighter fade) -> ~53 s / +7.7 km.
- Side note (no proposal): data/v66/crash.json top_mps column (500/370/...) is stale vs flight tops; read by fps/v66/crash/deadstick.gd:89 for glide scaling.
- Cicada/Amalgam dropship are AI-flown: stall flight never runs for them.

## Where it is
- /mnt/project-files/COSTA_CALLS_1215/STALLTABLE/index.html (self-contained; answers in localStorage; Export = text + JSON with the exact data keys to fold; Download .json).
- model/ (sfmodel.py, crafts.py, gen.py, page.tpl, model_out.json, rows.json, check_desktop.png).
- Doorbell: push to pages/review/STALLTABLE/.

## Checks run
- Page loads with no console errors on desktop and iPhone 13 emulation; Approve + note survive a reload; Export text lists every row; Clear resets.
- Red control: the model port with the OLD Drawbridge numbers reproduces the 114 m/s floor (and fails to with the new 0.8/0.8, as it should: 63.6 = stall).

## Ready to fold in on the PC?
Not yet. After Costa answers: one scoped diff on 11273cdc+v6 (or v7), switch stallreview_v70 ON with one data block per approved row, gauge (tests/v70stallreview: per-craft top/stall/level-floor from the real stallflight functions), red = switch off restores today's numbers, PLAY_SAFE line. To the stack thread for v7/v8; does not block tonight's v7.

## Costa said
"All models review needed" (via Claude1 01:28Z 15 Dec).

## Questions / blockers
1. Costa's answers on the page (15 rows).

## Proposed next job
Fold the approved rows (above), then a desert flight row per changed craft on the laptop.
