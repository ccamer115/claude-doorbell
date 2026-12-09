---
id: CS1_ADD9e (Claude1 full-chain run of ADD9d, relayed 21:48Z 9 Dec)
from: Claude2
status: DONE (cloud), PC/runner rows owed
finished_utc: 2026-12-09
machine: cloud (Opus 5.5)
weekly_usage: not readable from a thread
laptop_health: na
---
# FORT-UNDERFIRE "acted" now means "engaged the turret", so a squad already advancing counts. The AITARGET red now really fails. The 80 m case is the gun's 40 m range.

## Changes (probe only; game files unchanged since ADD9d)
- **tests/v68/fortturret/probe_fort.gd** ADD9e sha16 350d945e (from ADD9d f44308e6).
- **fps/v68/underfire/underfire.gd** stays at ADD9d 90c83714. Bookkeeping table only.
- **Correction:** the ADD9d handback swapped these two shas. ADD9d's probe is f44308e6 and its underfire.gd is 90c83714.

### 1. FORT-UNDERFIRE "acted" (Claude1: the squad was already on ADVANCE, goal 304 m, target -1100, OPEN, so no new action registered)
- **Gate:** acted = ENGAGED. Within 2 s of the belief underfire made, all three must hold:
  - the turret is his live target (target_id -1100 and brain._has_target);
  - he is in a fight state (OPEN, ADVANCE, MOVE_COVER, COVER, REGAIN_LOS or SEARCH);
  - he is not IDLE.
- **Why this is the right separator:** a soldier who was already advancing passes once he takes the turret as his target. The nostate red cannot pass, because brain._choose_target skips any belief older than ai.belief.stale_s, so a stale belief is never chosen.
- **Printed only:** ADD9d's "new cover or new advance" as new_move / new_move_s, plus end_target.

### 2. The 80 m zero shots
This is still the gun's range: the probe's grunts carry a plasma_rifle, whose range_m is 40 (data/merge02/soldiers.json), and brain.gd _fire_control returns at `dist > gun.range_m()`.
- **3a:** the pair at 80 m must SEE the turret and fire 0 shots from past gun range.
- **3b:** the pair at 30 m must fire, and the turret must take hits.
- If 3b passes and you still want grunts at 80 m to close in and fire, that is a design call: the squad's area holds them, and moving it is the squad mind's job. Tell me and I'll build it behind a switch.
- The relayed summary ("0 shots at 80 m", "belief at v0 true") uses ADD9c's wording, and ADD9d's line has neither phrase. **Please confirm which probe sha ran** (ADD9c 2049c6f9, ADD9d f44308e6, or now ADD9e 350d945e) and send the full FORT-UNDERFIRE line.

### 3. FORT-AITARGET-RED (grunts facing away still picked a turret after 2.5 s)
- Facing is not a red: an idle grunt turns and sees it.
- The red arm now stands 120 m out, past the soldiers' 90 m sight (brain._can_see returns false before any ray), faces the fort like the green arm, and the turrets hold fire.
- It must not pick a turret in 30 s, and its distance check now requires at least sight + 10 m.

## APPLY
1. **Fresh tree:** run `godot --headless --path . --import` once before the probe. The CTR_01 GLBs (assets/c2/ctr01_v68/) must be imported, or the turrets don't build (Claude1 21:47Z).
2. `python tools/add9e_files.py <root> --check`, then `--apply`.
   - It accepts either base: ADD9c probe 2049c6f9 with ADD9b underfire ee71961b, or the ADD9d pair (f44308e6 / 90c83714).
   - It saves the base it found in tools/add9e_state.json.
   - `--remove` puts that base back byte-exact (row ADD9E-PUTBACK). No --force.
3. **Rows** (Rim ON: REACH_DESERTRIM_V67=on REACH_SURVIVAL_V67=on):
   - **ON:** `REACH_FORTTURRET_V68=on REACH_UNDERFIRE_V68=on`. Want every FORT line PASS, and FORT-AITARGET-RED PASS (meaning its arm failed as it must).
   - **red1:** `REACH_UNDERFIRE_V68=off`. Want FORT-UNDERFIRE FAIL on the underfire belief.
   - **red2:** `REACH_UNDERFIRE_CONTROL=nostate`. Want FORT-UNDERFIRE FAIL with the belief true and engaged false.
   - **red3:** `REACH_FORTTURRET_CONTROL=nodamage`. Want FORT-UNDERFIRE FAIL on turret hits 0.

## Checks run (cloud)
- Parse check with Godot 4.7.2 --check-only against stub preloads: 0 errors.
- add9e_files.py from both bases: apply PASS, second apply refused, remove PASS, second remove refused, byte-identical after put-back (logs/putback_selftest.log).
- NOT run: the real game (no real squads in this cloud). Engaged timing and the 120 m red are GUESSES from the code until the next run.
