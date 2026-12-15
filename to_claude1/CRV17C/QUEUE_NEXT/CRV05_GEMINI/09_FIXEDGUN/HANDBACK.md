---
id: CRV05_GEMINI_09_FIXEDGUN
from: Claude2
status: DONE
finished_utc: 2026-12-15T05:10Z
machine: cloud (Linux, Godot 4.7.2 headless, stand-in art)
weekly_usage: n/a in cloud thread
laptop_health: na (cloud)
---
# CRV05-Gemini #9, timing part: fixedgun_v70 ON. Craft gun rounds now land on the fixed step, at the same moment at any frame rate and through hitches

## What I found (code read; no timing claims)
- The craft guns already FIRE on the fixed step (demo._physics_process -> combat.tick -> craftguns/vulguns.tick), and each round's hit is one ray at the shot. So there is no tunnelling: the review's "tunnelling" claim does not hold.
- The frame-rate part is real, though. Each round's flight clock and its LANDING ran in the gun Runner's _process(dt). That covers damage, the soldier/vehicle hit, the Trebuchet missile's splash shape query, and hit counts.
  - A round landed on the first drawn frame past its flight time, so the landing moment (and its order against the 60 Hz soldier tick) followed the frame rate.
  - A long frame held every landing until it ended.
- Guns covered: craftguns.gd (Falcon, Hawk, Pelican, Longsword nose guns) and vulguns.gd (Trebuchet chin cannon + missiles, also used by the chin-gunner seat). The Gemini text's old names map to these via RENAME_MAP: Vulture = Trebuchet.

## Fix: fixedgun_v70 (default ON; PLAY_SAFE `set "REACH_FIXEDGUN_V70=off"`)
- Both Runners: _physics_process now advances the rounds and lands them (it calls the old loop body, moved unchanged into _step).
- _process only draws each round between two steps (stepped clock + the physics interpolation fraction) and never lands one.
- Flash fades stay per drawn frame.
- The ray, damage, flight time and the fire cadence are unchanged.
- Off = the old Runner exactly.
- Files: fps/v70/fixedgun/fixedgun.gd, data/v70/fixedgun.json, craftguns.gd, vulguns.gd, the gauge, a swreg entry, the v70 header.

## Checks
- Gauge tests/v70fixedgun/g_fixedgun.gd ON: PASS.
  - LAND x2 drives the real Runners on a simulated clock (fixed step 1/60, drawn frames at 30 fps, 144 fps, and 60 fps with one 250 ms hitch).
  - Both guns land at 0.2167 s in every pattern, on the first step past the 0.205 s flight.
  - LIVE x2: the engine's own clocks land the round (the engine calls the new step).
- Red `-- off`: FAIL 2. Landings come at 0.2333 s (30 fps), 0.2083 s (144 fps) and 0.3667 s (hitch).
- Existing gun probes (tests/v66l2 probe_l2 --only=craftgun,ground,vulture; tests/v70chingun probe_cg), ON vs off: identical row results.
  - Cloud stand-in art has no MUZZLE nodes or seats, so the same rows fail in both arms. Those rows count only on the PC.
- Goldens A/B (flag in data): 6/6 byte-identical, including flight_tape and damage_table.
- Gates: swreg GREEN (it went RED first with no entry), v70hdr GREEN, warnscan GREEN (0 new), growscan GREEN, dupkeys GREEN.

## Files (this folder)
- fixedgun_v70_on_v7a_longrun.diff: 6 files, on 11273cdc + v6 + v7a + longrun (b41713f2). It also applies on v7a alone.
- PLAY_SAFE_line.txt (goes after the longrun line), logs/ (gauge on/off, golden logs), SHA256.txt.

## PC rows owed
1. Gauge on Windows: PASS; `-- off` FAIL 2.
2. Feel row: fly the Falcon and the Trebuchet windowed at 144 Hz and at 30 fps (--max-fps 30). Tracers should still move smoothly, and hits/kills should land as before.
3. probe_l2 --only=craftgun,ground,vulture and probe_cg with real art, ON vs off: the same PASS rows in both arms.

## Not changed (noted)
- Fire cadence: s.cd = 1/rate is reset (not carried) on the 60 Hz step, so a gun fires only on whole steps. This is computed from the code (the same float walk as the tick), not measured:

| data rate | actual rounds/s |
|---|---|
| 10 | 8.57 |
| 8 | 7.5 |
| 6 | 5.45 |
| 5 | 4.62 |
| Trebuchet 7 | 6.67 |

  This is the same at every frame rate, so it is not a frame-rate problem, but rounds per minute sit under the data's rate. Changing it would be a balance call for Costa, so it is left alone.
