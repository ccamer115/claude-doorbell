---
id: CS1_ADD9d (Claude1 review 6267866720, 19:41Z 9 Dec; PC F9c FORT-UNDERFIRE)
from: Claude2
status: DONE (cloud), PC rows owed
finished_utc: 2026-12-09
machine: cloud (Opus 5.5)
weekly_usage: not readable from a thread
laptop_health: na
---
# FORT-UNDERFIRE: gate reads only underfire's own belief; ON and the reds now separate. The 69 m and walk-away grunts come from the probe, not a game bug.

## Why F9c could not separate ON from red2 (code read of the real files; not run on the real game here)
1. **The hit arm is aggro's, not ours.** The burst damages him, so aggro_v66 (fps/v66/aggro/aggro.gd, on_damaged) learns the turret's true position and holds it for aggro_s (20 s). Its perceive rewrites the src to "aggro" on every think. This is the game's rule for any hit, with underfire on or off. With nostate, aggro makes the stale belief live again, so red2 acts exactly like ON. **A hit cannot test underfire while aggro_v66 is on.**
2. **Both arms were one squad.** aggro shares within a squad (aggro_shared, 120 m), so the hit arm's aggro also reached the near-arm grunt.
3. **The verdict read the brain's src**, which aggro overwrites. This explains the -1 for the hit arm and the "src aggro" on the near arm.

## Ask 2: the two grunts (code read; GUESS until the new traces confirm)
- **Grunt A, 0 shots at 69 m.** This is the game's rule. The probe gives the grunts a plasma_rifle, whose range_m is 40 (data/merge02/soldiers.json). brain.gd _fire_control returns at `dist > gun.range_m()`. Sight is 90 m, but the gun is 40 m.
- **Why A did not close in.** ADD9c teleported the grunts from 300 m to 80 m. The squad's area did not move with them: the squad mind's assign position was set at the 300 m spawn, and its area is about 18 m plus a margin. fps/v61/squad/commit.gd clamp_in puts his own advance on the line back toward that area, and refuse_turn refuses the turn round. So he stood.
- **Grunt B walking away (81 to 140 m).** The squad mind's "back into the squad's area" walk (mind.gd _decide_own, a squad_move run in ADVANCE) is taking him toward the 300 m spot.
- **Turret hull and Rule 21.** Sight: ft_sees casts on layers 1 and 4 and excludes the turret's own two hulls, so its own hull cannot hide it (ADD7b already measured sight at 80 m on the PC). Shots: the new 3b step counts the turret's own hits_taken. With REACH_FORTTURRET_CONTROL=nodamage it must read 0, which is the red.
- **No game AI line changed.** If the PC says otherwise, the new traces will show it: state, move_reason, squad state, squad-mind state, target and distance, twice a second.

## What changed
- **fps/v68/underfire/underfire.gd** (ADD9b ee71961b to f44308e6). It adds the `made` table: per soldier, the time, position, why and stale flag of each belief THIS file made. Only the probe reads it. No behaviour change.
- **tests/v68/fortturret/probe_fort.gd** (ADD9c 2049c6f9 to 90c83714). Only _underfire and 4 helpers changed:
  1. **Arms.** One grunt per arm, each in its own squad (uf9d_near, uf9d_hit), 300 m out and 60 m apart.
     - Belief = UF.made for him, within 2 s, within 1 m of the turret's chest.
     - Acted = new cover, or a new move toward v0 (5 m or more from his pre-shot goal), after the belief and within 2 s. It is watched for 6 s, so a late act is printed.
     - **Only the NEAR arm (no damage, so no aggro) decides belief and acted.** For the hit arm the gate checks only that underfire made a belief; its src and act are printed as info.
  2. **Held at 300 m.** 0 shots in 10 s (unchanged).
  3. **Range, with fresh squads and no teleport:**
     - **3a.** A pair at 80 m (inside sight, past the gun's range): it sees the turret and fires 0 shots from past gun range in 15 s.
     - **3b.** A pair at gun range minus 10 m (30 m): at least 1 shot, every one from inside gun range, and the turret takes at least 1 hit. The step stops after 3 hits. The turret's hp is given back, and the pairs are moved 2 km away so FORT-DAMAGE is not affected.
  4. **Forced red inside every run.** 3b's "fired" rule applied to the 80 m pair's first 3 s must FAIL.

## Rows (x_pcbatch, Rim ON: REACH_DESERTRIM_V67=on REACH_SURVIVAL_V67=on; one Godot at a time)
- **Apply:** `python tools/add9d_files.py <root> --check`, then `--apply`. It refuses unless the probe is at 2049c6f9 and underfire.gd is at ee71961b. Put-back: `--remove` (row ADD9D-PUTBACK). No --force.
- **F9d-ON:** `REACH_FORTTURRET_V68=on REACH_UNDERFIRE_V68=on`. Want FORT-UNDERFIRE PASS and every other FORT line PASS.
- **F9d-red1:** `REACH_UNDERFIRE_V68=off`. Want FAIL: near belief false, hit belief made false.
- **F9d-red2:** `REACH_UNDERFIRE_V68=on REACH_UNDERFIRE_CONTROL=nostate`. Want FAIL with near belief true and acted false. This is the one that must differ from ON.
- **F9d-red3:** `REACH_UNDERFIRE_V68=on REACH_FORTTURRET_CONTROL=nodamage`. Want FAIL: turret hits taken 0. FORT-DAMAGE also fails, as before.
- **If ON still fails on "acted"** while near belief is true, that is a real game gap: an unseen-shooter belief does not move a soldier on a squad move. Send me the line's trace_2hz: move_reason squad_move plus the mind state will show it. The fix would then go in underfire.gd, behind its switch.

## Checks run (cloud; MEASURED where stated)
- Parse check of probe_fort.gd ADD9d with Godot 4.7.2 --check-only against stub preloads: 0 errors (logs/cloud_checks.log).
- underfire.gd `made`, run 3 ways:
  - ON: stale false;
  - nostate: stale true, t_seen pushed 13 s back;
  - off: empty.
- add9d_files.py self-test: apply PASS, second apply refused, remove PASS, second remove refused, byte-identical after put-back (logs/putback_selftest.log).
- NOT run: the real game probe. The cloud has no Rim/survival desert with real squads. All verdict behaviour above is GUESS until F9d runs.
- AIBUDGET is not affected (bookkeeping only), but it is still owed for underfire_v68 overall (Rule 11).
