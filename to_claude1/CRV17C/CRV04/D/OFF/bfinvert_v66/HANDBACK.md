---
id: OFF backlog row 16 bfinvert_v66
from: Claude2 (cloud thread "Harden network play for code review")
status: DONE (ON)
finished_utc: 2026-12-14T15:10:32Z
machine: cloud
---
# bfinvert_v66 now ships ON. It adds the "Invert pitch (aircraft)" option (playtest #7); with the option unticked, flying is the same as before.

## What it does
With the switch ON, the options panel has one more check box, "Invert pitch (aircraft): pull back to climb" (hud.gd:165), saved per player. In a craft, the mouse's vertical move goes through flight.gd air_dy: unticked, nose up on mouse forward (the same value as the look path for a player with look-invert off); ticked, the sign flips. With the switch OFF, aircraft follow the look-invert setting (V65).
One thing a player might notice: someone who uses look-invert ON and flew inverted through it now flies non-inverted until they tick the new box. That is the separation #7 asked for (Costa 18:24Z: "some people like it switched").

## Diff (bfinvert_v66_ON_on_main_fec5a422.diff, sha256 starts 4a09212b; applies on fec5a422)
- data/v66/bfflight.json: flag set to true, plus one _flags_doc sentence (ON date, PLAY_SAFE line, gauge).
- New gauge tests/v66bfinvert/g_bfinvert.gd, on the real loader and the real air_dy:
  - FLAG: reads ON from the data.
  - PLAIN: equals the look path.
  - INVERT: the sign flips.
  - OFFLINE: env off returns the caller's dy (V65).
- ON: PASS 4/4. Red (data flag false): FLAG FAIL.
- PLAY_SAFE: `set "REACH_BFINVERT_V66=off"`.

## Goldens (fec5a422, REACH_* stripped)
- flight_tape: c00027a7, identical. Golden craft are flown by commands, not mouse events.
- boot_world MOVES on purpose: 60a6f572 becomes c0b0e939. The only differences are classes/CheckButton 4 -> 5 and nodes_total 19268 -> 19269, which is the one new option box. The PC needs to re-record boot_world with this item.
