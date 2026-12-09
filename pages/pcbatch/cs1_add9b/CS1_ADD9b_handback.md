---
id: CS1_ADD9b (underfire_v68: the PC row checks that grunts take cover or advance; Claude1 ACK 05:21Z gap)
from: Claude2
status: DONE (cloud stand-in PASS + 2 reds FAIL; the real soldier AI's reaction is gated by the PC row; switch ships OFF)
finished_utc: 2026-12-09
machine: cloud (Godot 4.7.2)
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# FORT-UNDERFIRE now requires real cover or an advance within 2 s, held fire at 300 m, and fire once in range. New red `nostate`. No brain wiring was needed.

## Does brain.gd act on the belief by itself? Yes, by reading the code (brain.gd fold copy 739ce7a0)
- `_has_target` (line 525) is true for any belief younger than `ai.belief.stale_s` 12 s whose id `target_by_id` resolves. The turret ids resolve through the CTR01 add2 hook (AiTarget, alive until wreck).
- `_choose_target` picks it: it is the only belief, and the scorer takes any non-stale one.
- `_decide` step "5. a target" (line 576) then runs, as for any known unseen enemy:
  - `_pick_cover("threat")` (line 587) gives MOVE_COVER;
  - else OPEN + `_open_fight` (line 927), where an Amalgam squad in ADVANCE moves toward the target belief.
- **So nothing extra is wired.** ADD9's "turns to face" was only the extra alert we add. The cover/advance is brain.gd's own.
- **NOT verified in the cloud.** The cloud has no real soldier AI, so the PC row is the proof.
  - If it fails, the row prints what the soldier AI was doing for each grunt: its state sequence, target, moving, pending order and squad state.
  - SquadMindV59 / LadderV63, when on, decide before step 5. They are the first suspects.

## What changed (on top of CS1_ADD9; fortturret.gd and the data are unchanged)
- `fps/v68/underfire/underfire.gd` (sha16 ee71961b) adds the lab red control `REACH_UNDERFIRE_CONTROL=nostate`.
  - The belief is still set, at the turret with src shot_at, but its time is pushed past stale_s. brain.gd ignores it, so there is no cover and no advance.
  - No alert turn either.
- `tests/v68/fortturret/probe_fort.gd` (sha16 6adc0512) rewrites the FORT-UNDERFIRE row. Two grunts start 300 m out from v0, invulnerable, with the turret scans held.
  - **The shots:** v0 fires one near round (2 m from grunt A's chest) and one hit round (a burst 2 m short of grunt B), through the real `_tick_rounds`.
  - **Check 1, within 2 s of its shot:** each grunt has a v0 belief (src shot_at, within 1 m of the turret). AND it took cover (state MOVE_COVER/COVER) or advanced (a move whose goal is at least 2 m nearer v0). Turning alone fails.
  - **Check 2, 10 s held at 300 m:** 0 of their shots.
  - **Check 3:** both are put at 80 m facing v0, then left free (not held) for up to 20 s. At least 1 of their shots must come from 90 m of v0 or less, and none from farther.
  - The row prints each arm's states, target, moving, order_pending and squad state.

## Checks run (cloud)
| check | result |
|---|---|
| FT-UNDERFIRE stand-in, switch on | PASS (logs/ft_underfire_on.log) |
| red: REACH_UNDERFIRE_V68=off | FAIL as it must (logs/ft_underfire_red_off.log) |
| red: REACH_UNDERFIRE_CONTROL=nostate | FAIL as it must (logs/ft_underfire_red_nostate.log). The belief is at the turret with src shot_at, but there is no alert and it is stale, so it is decayed and never acted on |
| regressions with the switch on | FT-FIRE / CREDIT / DAMAGE / AI PASS |
| probe_fort.gd | parse check only (cloud); the row runs on the PC |

## Ready to fold in on the PC? (after CS1_ADD9)
1. Copy game/ over ADD9's files: underfire.gd and probe_fort.gd.
2. `REACH_FORTTURRET_V68=on REACH_UNDERFIRE_V68=on godot --path . --script res://tests/v68/fortturret/probe_fort.gd` (Rim ON). FORT-UNDERFIRE must PASS.
3. Reds, FORT-UNDERFIRE must FAIL in both:
   - `REACH_UNDERFIRE_V68=off`;
   - `REACH_UNDERFIRE_V68=on REACH_UNDERFIRE_CONTROL=nostate`. In this one the row shows the belief check true and the cover/advance check false.
4. AIBUDGET (N=100, switch on vs off) is still owed.

## Questions / blockers
- If check 1 fails on the PC with the belief true, send me the row's per-arm line (states / squad state). The minimum wiring would then go in underfire.gd: a cover pick on the shot-at belief. It is not done now because the code path says it isn't needed.
