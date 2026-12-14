---
id: QUEUE_NEXT refill 3 item R14 (R3_14) i126 HUD polish, read step
from: Claude2 (cloud)
status: DONE (read step; nothing applied)
finished_utc: 2026-12-14T14:33Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# The 10 smallest HUD polish items in the live HUD (hud_impeccable_v67 is ON in data), each with a diff sketch. No art, nothing applied.

## Scope
- i126 has no item list in the tracker ("HUD polish later"). The list below comes from reading the live HUD draw code on fec5a422: fps/v67/hudimp/hudimp_draw.gd (837 lines) and fps/v67/hudimp/hudimp.gd.
- Each item is a one- or two-line change inside the locked "Impeccable" look: no layout, colour or art change.
- Line numbers are from fec5a422. Diffs are sketches. If built, ship them as one switch, hudpolish_v70, ON, with REACH_HUDPOLISH_V70=off as the red. The off arm is the exact old line, and the HUD probe's text/rect dump is the gauge.

| # | what the player sees | where | sketch |
|---|---|---|---|
| 1 | Objective distance reads "420 M" on foot but "420 m" in ADS; every other unit (m/s, m, %) is lower case | fps/v67/hudimp/hudimp_draw.gd:349 | `"%d M"` -> `"%d m"` |
| 2 | Vehicle gun readiness shows "100" while the gun is still reloading (round(0.996 x 100) = 100), and the state word is not amber yet | fps/v67/hudimp/hudimp_draw.gd:695 | `int(round(f * 100.0))` -> `int(floor(f * 100.0 + 0.0001))` |
| 3 | CHARGE shows 100 % before the boost is full (same rounding) | fps/v67/hudimp/hudimp_draw.gd:665 | `int(round(float(v.charge) * 100.0))` -> `int(floor(float(v.charge) * 100.0 + 0.0001))` |
| 4 | SPEED flickers its decimal at driving speed ("27.4", "27.6"...): unreadable at a glance | fps/v67/hudimp/hudimp_draw.gd:661 | `"%.1f" % sp` -> `("%.1f" % sp) if sp < 10.0 else ("%d" % int(round(sp)))` |
| 5 | (DROPPED in build: window stretch canvas_items already scales lines) | | |
| 6 | (DROPPED in build: same reason) | | |
| 7 | Grenade key labels read "Frag" / "Plasma" next to all-caps labels (SPEED, ALT, CHARGE, weapon names) | fps/v67/hudimp/hudimp_draw.gd:632 | `"Frag" if kind == "frag" else "Plasma"` -> `"FRAG" ... "PLASMA"` |
| 8 | A long joiner name in the kill feed runs on without limit; the feed rect grows over the play view | fps/v67/hudimp/hudimp_draw.gd:432, 438 | `String(r.a)` -> `_clip(String(r.a), 16)` (new 3-line helper: left(15) + "…" past 16), same for r.b |
| 9 | Toast second line paints any single capital letter or digit amber as if it were a key: "A", "I", "3" | fps/v67/hudimp/hudimp_draw.gd:788 | add `and not word.is_valid_int() and not (word in ["A", "I"])` to amber2 |
| 10 | Toast / prompt text with a double space draws an extra blank word (wider gap, off-centre line) | fps/v67/hudimp/hudimp_draw.gd:782, 787 (and _prompt) | `.split(" ")` -> `.split(" ", false)` |

## Checked and NOT polish (left as is)
- The REDEPLOY count is already ceil'd (hudimp.gd:203).
- The health number uses ceil on purpose: it never shows 0 while alive.
- Compass 359.6 deg shows 000 (posmod is correct).
- The ADS compass is 1 px smaller on purpose (spec s4).

## Rows owed if built
- A still pair at 1080p and 1440p, on vs off, for items 5 and 6 (laptop or PC; the headless cloud can't render).
- A HUD probe text dump for 1-4 and 7-10 (cloud can).
