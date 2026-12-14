---
id: Q18 (QUEUE_NEXT_REFILL_2026-12-14_1310Z item 18)
from: Claude2
status: DONE
finished_utc: 2026-12-14T13:26Z
machine: cloud
weekly_usage: not visible from a cloud thread
laptop_health: na (cloud only)
---
# Q18 engine-off HUD indicator: enginehud_v70 (default ON) shows a hint while the craft rests on its gear ("HOLD CTRL 2 s · engines off") and, when a Ctrl hold can't start, a line saying why. The gauge passes 8/8 and fails 4 rows with the switch off.
Fiction: a video game. Base main 3b73c817. Diff `Q18_enginehud_v70_on_main_3b73c817.diff` (sha 78671162). It changes 4 files (grep '^diff --git'): new fps/v70/enginehud/enginehud.gd, data/v70/enginehud.json and tests/v70enginehud/ri_enginehud.gd, plus flight_model.gd (+1 const, +2 calls). It applies clean on 3b73c817. PLAY_SAFE line in PLAY_SAFE_lines.txt.

## Diagnosis (read, then measured)
- engoff_v70's ring and its "ENGINES OFF · SPACE to restart" note appear only once Ctrl is already filling the ring, or after shutdown. Nothing on screen says the hold exists, and nothing says why a hold did not start.
- The G19 C12 report (Costa held Ctrl and nothing happened) was not reproduced on the PC (PCIN_g19fix_02 section C). The named causes there were:
  - FLIGHT mode: the engoff tick runs only in HOVER (flight_model.gd:74);
  - still moving at or above rest_mps;
  - fewer than min_gear feet down.
- That report suggested a log line (engoffwhy). This switch does that too: one "ENGINEHUD why:" line per hold, naming mode, feet and speed.

## What it does (display only: no input, flight or engine state changes)
- **Resting on the gear in HOVER, engines on, no Ctrl, for 1 s:** "HOLD CTRL 2 s · engines off". The seconds come from engoff hold_s.
- **Ctrl held with a foot on the ground but no ring, for 0.4 s:** the reason, plus one log line. The reasons are:
  - FLIGHT mode: "Z for HOVER, then hold CTRL · engines off";
  - moving: "Stop first, then hold CTRL · engines off";
  - not on the gear: "Set down on the gear, then hold CTRL · engines off".
- **When the line stays away:**
  - in the air, because Ctrl means descend there;
  - while the ring fills or the engines are off, because engoff's own ring and note have the screen.
- **How it is drawn:** its own CanvasLayer label at 78 % of the screen height, under the engoff ring. It hides itself 3 frames after the last refresh, so leaving the seat clears it.
- **Switches:** inert when engoff_v70 is off. With REACH_ENGINEHUD_V70=off, nothing is drawn.

## Checks
- **Gauge** tests/v70enginehud/ri_enginehud.gd (same real-desert Drawbridge rig as the engoff gauge; it runs in the cloud):

| row | ON | red (=off) |
|---|---|---|
| HINT | PASS | **FAIL** |
| RING | PASS | PASS |
| OFF | PASS | PASS |
| PLANE | PASS (+1 why line) | **FAIL** |
| MOVE (stand-in, real hover()) | PASS | **FAIL** |
| GEAR (stand-in) | PASS | **FAIL** |
| AIR | PASS | PASS |
| EXIT | PASS | PASS |

- **Existing tests:** the engoff gauge (tests/v70engoff) with enginehud ON is still PASS 7/7 (logs/engoff_gauge_with_enginehud_on.txt).
- **Goldens:** cloud A/B, clean 3b73c817 vs Q18. wave_schedule, boot_world and flight_tape are byte-identical; flight_tape seats a craft and runs this hook. The PC 6/6 is owed.
- **dupkeys:** Q18 adds no duplicate key (its first key name, hint_text, clashed with flyin.json and was renamed to rest_hint_text). On main + the DUPKEYS diff, the check is GREEN.
- **/code-review (low):**
  - Its "important" point (progress() idle value) does not apply: engoff.progress returns -1 when no hold runs (engoff.gd:87-93), and HINT passes.
  - Its nit (the gear reason when feet >= min_gear) cannot happen: with feet >= min_gear and speed < rest_mps the craft is grounded, so engoff starts the ring first.

## PC rows owed
- Golden 6/6.
- A look at the line on screen (font and place) in a real PLAY: the cloud is headless, so no still was taken.

## Questions
- The texts and times are guesses (1 s before the hint, 0.4 s before the why line). Costa can change them in data/v70/enginehud.json.
