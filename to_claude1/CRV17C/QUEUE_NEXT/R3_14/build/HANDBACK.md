---
id: R3_14 build: hudpolish_v70 (coordinator 14:33Z)
from: Claude2 (cloud)
status: DONE
finished_utc: 2026-12-14T14:37Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# hudpolish_v70 is ON: 8 small fixes inside the locked HUD, gauge PASS 8/8, red FAIL 8/8, before/after stills rendered.

## What (fps/v67/hudimp/hudimp_draw.gd calls; fps/v70/hudpolish/hudpolish.gd; every helper returns the old line exactly when off)
1. Objective distance on foot: "218 M" -> "218 m" (like ADS and every other unit).
2. Vehicle gun readiness % floors: 99.6 % shows 99 while RELOADING, and 100 means ready (it used to round to 100).
3. CHARGE floors the same way.
4. SPEED drops its flickering decimal from 10 m/s up (27.4 -> 27); below 10 it keeps one decimal (7.4).
5. Grenade key labels FRAG / PLASMA in caps.
6. Kill feed names clip at 16 characters with an ellipsis (values.feed_name_max).
7. The toast's second line no longer paints single digits or the words A / I amber as keys; V and other key letters stay amber.
8. Double spaces in toast or prompt text no longer draw blank words.
- **Dropped from the R3_14 list (my read-step error): items 5/6, the outline and radar line widths.** The project uses window/stretch/mode="canvas_items" at 1600x900, so Godot already scales every line with the window. The 2560x1440 render showed it. Nothing to fix there.
- Files (grep '^diff --git' checked, 6 files):
  - data/v70/hudpolish.json (ON)
  - fps/v70/hudpolish/hudpolish.gd
  - fps/v67/hudimp/hudimp_draw.gd (13 call sites)
  - tests/v70hudpolish/g_hudpolish.gd
  - tests/v70hudpolish/stills_hudpolish.gd
  - data/v70/swreg.json (+ the hudpolish_v70 entry, so the swreg gate stays green)
- Diff: hudpolish_v70_on_fec5a422.diff (applies on a fresh fec5a422).
- PLAY_SAFE: set "REACH_HUDPOLISH_V70=off" (PLAY_SAFE_line.txt).

## Checks (logs/)
- tests/v70hudpolish/g_hudpolish.gd paints the real painter from fixed states and checks the drawn text (rows 1-6, 8) or the key rule (row 7).
  - ON: PASS bad=0 rows=8.
  - Red (-- red = env off): FAIL bad=8, every row.
- The existing tests/v67hudimp/unit_hudimp.gd (slot places, one reticle, no fake values, 13 px floor, fit at 3 window sizes) still passes with it ON: UNIT_HUDIMP PASS (0).
- Frame cost: a handful of string helpers per HUD frame, no new node or draw call. No timing row is needed beyond the usual PC frame row.

## Stills (stills/, rendered in the cloud with xvfb + Godot opengl3 on llvmpipe, 1600x900)
- HUDPOLISH_before_after.png: 7 crops, NOW (off) left and NEW (on) right.
- The full frames are also there: foot, bull and crossbow, on and off.
- Item 7 (key colour on the toast's second line) has no crop because the fixed states draw no second line. The gauge covers it.
