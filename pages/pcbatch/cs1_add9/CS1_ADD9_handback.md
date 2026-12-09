---
id: CS1_ADD9 (underfire_v68, shot-at awareness; Claude1 6252773734, 01:49Z 9 Dec)
from: Claude2
status: DONE (cloud stand-in gate PASS, red FAILS; real-game row FORT-UNDERFIRE + AIBUDGET owed on the PC; switch ships OFF)
finished_utc: 2026-12-09
machine: cloud (Godot 4.7.2)
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# Amalgam grunts hit or near-missed (3 m) by a fortress turret round now learn the TURRET's position. Sight stays 90 m. Switch underfire_v68 is OFF.

## What was done (measured vs guessed)
- **Before (read in code):**
  - When a turret burst hit a grunt, brain.gd `on_damaged` learned the shooter at `from_pos`, which is the **burst point**, not the turret. MEASURED in the stand-in: 298 m off the turret at 300 m.
  - A round passing close did nothing. director.gd's near-miss test (1.5 m) only covers soldiers' and the player's shots.
- **New `fps/v68/underfire/underfire.gd`** (sha16 c0d56fa0), called only from fortturret.gd. No new line in any game file.
  - **hit:** in fortturret `_explode`, right after `take_damage`, the grunt learns the turret's chest position. The belief is src `"shot_at"`; it replaces the burst-point belief on_damaged had just made.
  - **near:** when each turret round ends, its line (muzzle to end) is checked against every Amalgam soldier's chest, the same point director.gd uses. Within `near_m` 3.0 (Claude1's ~3 m) the soldier learns the same belief and gets `on_near_miss(0.25)` suppression, the director's own amount. Flak rounds are skipped (air lane, see amalair below).
  - **reaction:** as brain.gd's unseen shooter. `alert_dir` points to the turret, `alert_until = now + ai.hit.face_s + 0.6`, the same numbers as on_damaged, plus an `under_fire` director event. If he already sees the turret (`los`), nothing changes.
  - Everything after that is brain.gd's own:
    - the turret id -1100/-1101 is known to `target_by_id` (CTR01 add2 hook), so the belief can become his target;
    - cover, search or advance follow as for any known unseen enemy;
    - **firing stays gated by brain.gd `_fire_control`:** `target_los` comes from `_can_see`, so 90 m, and `dist > gun.range_m()` returns. Nothing here fires a gun or widens sight.
  - **decay:** a `"shot_at"` belief is erased after `decay_s` 10 s (GUESS, Claude1 ~10 s), and stops being his target. If the game refreshed it since (seen, heard, hit), it is left to the game. brain.gd's own forget is 30 s.
- **fortturret.gd** (sha16 e1a52b61 = ADD8b 1bce4ead + ADD9, 42 diff lines): `"o"` origin on each round, `"end"` set in `_hit`, a `_tick_rounds` wrapper that finds the rounds that ended this tick, `UF.shot_at` in `_explode`, and `UF.tick` each physics tick. With the switch off, every UF call returns at once and `_tick_rounds` is just `super`.
- **Data** `data/v68/underfire/underfire_v68.json`: `on` false, `near_m` 3.0, `decay_s` 10.0 (GUESS), `suppress` 0.25. Env `REACH_UNDERFIRE_V68=on|off` wins.

## amalair_v68 fit (note only, NOT wired)
- The same call fits Amalgam craft hit or near-missed by turret flak: `UF.shot_at(d, crew, -1100 - i, turret, "flak")` on the craft's crew brains would let the pilot turn on the turret.
- Today the flak path is AirDmg on the craft. Craft AI has no belief table of its own, so the wiring is for the amalair_v68 job (the hook point would be fortturret `_flak` / `_air_damage`).

## Checks run (cloud)
| check | result |
|---|---|
| FT-UNDERFIRE (cloud_tests/fort_stand.gd --gate=underfire), real fortturret rounds + real underfire.gd. The brain is a stand-in with learn / on_near_miss / on_damaged unseen-shooter / `_can_see` range / the `_fire_control` holds COPIED from brain.gd 739ce7a0 | **PASS** (logs/ft_underfire_on.log). The grunts are 300 m from v0. **near** (line 2 m beside him): belief at the turret (0.0 m off) 0.87 s after the shot (round flight), src shot_at, turned to it, suppression 0.25, no damage. **hit** (burst 2 m short): belief at the turret 0.72 s after the shot (it was the burst point before). **wide** (6 m): nothing. Fire held at 300 m (no line of sight past 90 m). Decay: kept at 9.5 s, gone at 10.1 s and no longer the target |
| red: REACH_UNDERFIRE_V68=off | **FAIL as it must** (logs/ft_underfire_red_off.log): near gives no belief; hit gives a belief 298 m off the turret (the burst point, as today) |
| regressions with the switch on | FT-FIRE / CREDIT / DAMAGE / AI PASS (logs/ft_regress_underfire_on.log) |
| cost (cloud_tests/uf_bench.gd) | MEASURED 31.5 µs per round end with 100 soldiers (box pre-test, then a point-to-line test). The turrets' heavy rounds come at 1.25/s each, so GUESS about 80 µs per second of fire. AIBUDGET is owed on the PC |
- **NOT run in the cloud (real game only):** brain.gd's state change and its fire choice. Those are gated by the PC row.

## Ready to fold in on the PC? (on top of CS1_ADD8b)
1. Copy game/ into the tree. fortturret.gd replaces ADD8b's 1bce4ead. underfire.gd and its json are new. probe_fort.gd replaces ADD7b's f67575cb and adds FORT-UNDERFIRE (after FORT-CREDIT).
2. Row: `REACH_FORTTURRET_V68=on REACH_UNDERFIRE_V68=on godot --path . --script res://tests/v68/fortturret/probe_fort.gd` (Rim ON).
   - **FORT-UNDERFIRE:** two grunts at 300 m are held and invulnerable, with the turret scans held. One near round (2 m) and one hit round (burst 2 m short) come from v0. Each grunt must show, within 2 s:
     - a belief of v0 within 1 m, src shot_at;
     - a brain state change.
   - Then 0 shots during 10 s held at 300 m. Then 40 s let go: every shot's distance to v0 is listed, and a shot more than 90 m from v0 while v0 is the target fails.
3. **Red:** the same run with `REACH_UNDERFIRE_V68=off`. FORT-UNDERFIRE must FAIL.
4. **AIBUDGET (rule 11):** N=100 with the switch on vs off, turrets on.
- Not built here: any change to sight, hearing or brain.gd.

## Questions / blockers (max 3)
- **GUESS:** decay 10 s; near 3 m (Claude1's numbers).
- **GUESS:** the state brain.gd moves to. If FORT-UNDERFIRE shows a belief but no state change within 2 s, the reaction needs a brain-side nudge (for example, the squad told). That would be a separate addendum.

## Proposed next job
- amalair_v68 wiring of the flak case, if Claude1 wants it.
