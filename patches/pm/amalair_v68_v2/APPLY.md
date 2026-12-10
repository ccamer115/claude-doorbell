# amalair_v68 v2: the Amalgam shoot at aircraft (package for Claude 1)

## v2 (10 Dec 2026, cloud thread "Fix the Amalgam anti-air gauge"): what changed from v1 and why
PC gauge 9 Dec (x_pcbatch, logs OneDrive from_claude1\AMALAIR_V68_2026-12-09\): HOLD FAIL 27.5 m on the arm and the same 27.5 m on the chase red; nolead red still passed LEAD (1.49 m, bar 1).
Reproduced exactly on the Linux runner (same SEE 2558, LEAD 15.42, HOLD 27.5). Diagnosis (per-soldier trace): the 27.5 m movers were the 4 fixture soldiers themselves,
all with the player's craft (-1000) as target, walking toward it. v1's no-chase rule only blocked brain "advance"/"regain"; three other paths still walked the squad after a craft:
1. `brain._open_fight`: an advancing Covenant squad's own hop toward its target (move reason "advance"). Now skipped when the target is a craft.
2. `squad.gd` enemy centre: the leapfrog walks to it when the squad has no goal. Craft beliefs are left out.
3. V59 squad mind `mind._know` (q.known): craft beliefs placed the squad (hold shift, bound, hunt). Craft are left out of the squad's shared knowledge; each soldier still sees a craft himself (sky sight).
All three go through `amalair.skip_centre()` / `holds()`: false while OFF and under the chase red. 15 hooks in 5 files now (+ mind.gd, squad.gd, 1 more in brain.gd).

Gauge changes:
- HOLD now counts, per soldier, the metres walked TOWARD the craft's ground point on frames his target is that craft (bar 6 m). The old "most moved at all" stays as info.
- LEAD bar 1 m -> 5 m (arm ~15 m, nolead ~0.9 m).
- Fixture: the squad gets a HOLD order (squad mind door, source gm) so its own march to the base (72 m with the switch off) is not read as a chase, and it now stands
  60 m north of the pad. At the old spot, 25 m from the parked Longsword, stray bolts disabled the Longsword and it skidded into the squad at 73 m/s and crushed all 4
  (crash mgr `_crush` from deadstick ground contact). That skid is a separate crash-system bug, not amalair's.
- Prints how many fixture soldiers died (want 0), and no longer crashes on a freed soldier.

Cloud results 10 Dec (V68 fold2 tree, Godot 4.7.2 headless, logs in results-2026-12-10/):
| arm | SEE | HIT | LEAD | HOLD | QUIET | NPC | result |
|---|---|---|---|---|---|---|---|
| on | 2652 PASS | 31 PASS | 15.18 PASS | 0.0 PASS | PASS | 46 PASS | PASS (want PASS) |
| off | 0 FAIL | 0 FAIL | FAIL | PASS | PASS | FAIL | FAIL (want FAIL) |
| nosight | 0 FAIL | 0 FAIL | FAIL | PASS | PASS | FAIL | FAIL (want FAIL) |
| nolead | PASS | 22 PASS | 0.92 FAIL | PASS | PASS | PASS | FAIL (want FAIL) |
| chase | PASS | PASS | PASS | 14.8 FAIL | PASS | PASS | FAIL (want FAIL) |
| v1 code + v2 gauge | PASS | PASS | PASS | 14.2 FAIL | PASS | PASS | FAIL (the old bug is caught) |

---
(v1 notes follow)


Fiction: Project Reach is a video game. Ruling (Costa, 4 Dec 2026): "Amalgam units, infantry included, shoot at aircraft in range."
Built 7-8 Dec 2026 by a cloud thread from the V68 fold tree text (`Experiments\x_v68fold2_2026-12-07\source`, read 7 Dec ~23:45Z).
**Built, not run in Godot.** The module and the gauge pass a Godot 4.5.1 parse check, and the module passed a stubbed unit run (ranges,
3D lead, proxies, hold, pick bonus, OFF passthrough). Nothing has run in the game yet.

## Cause (diagnosed from the code)
- **A (main):** the player in a craft is nobody's target in the build Costa plays. `aggro_air_v66` (J-96) exists for exactly this but is OFF in
  `data/v66/aggro.json`, and V67S4h's PLAY.bat sets only `REACH_AGGRO_V66` and `REACH_AGGRO_SQUAD_V66`. So `PlayerProxy.alive` is false while he flies.
- **B:** a soldier sees 90 m at most, inside a flat cone round his walking heading (`ai.sight`), so a craft overhead is never seen unless it hits him.
- **C:** the aim lead is flat (x, z only) and the proxy's velocity is the parked body's (~zero) while seated, so bolts go where the craft was.
- **D:** NPC-flown MAD craft are not in `director.enemies_of` at all.
- **E:** with a craft as target, `brain._decide` would run the soldier toward it ("advance"/"regain") and pull him off his squad's march.

## What it does (switch `amalair_v68`, data `data/v68/amalair.json`, default OFF; env `REACH_AMALAIR_V68=on|off` wins)
1. `aggro.air_on()` is true while the switch is on, so the player's craft is a target through J-96's existing path. There's no second copy (Rule 10).
2. **Sky sight:** a craft is seen with no view cone out to the soldier's **air range**, through 1-2 rays that pass the craft's own hull.
   The rays come out of `d.ray_budget` and are counted in `d.stats.los_rays`.
3. **Air range** = min(gun `range_m` x 2.5, bolt speed x life x 0.9). That gives plasma rifle 100 m, plasma pistol 70 m and carbine 175 m. It's a GUESS.
4. **Aim:** full 3D lead from the belief velocity at **0.5 of a perfect lead** (Costa's 3 Dec rule: turrets track smoothly, no snapping, 0.5x accuracy).
   The gun swings onto a craft at 90 deg/s (ground: 300). The species aim error is unchanged.
5. **NPC MAD craft** join `enemies_of("cov")` as proxies (ids from 300000). They are re-scanned every 0.5 s from `game.aircraft`. A craft counts when
   `airdmg.team_of` says "unsc" and it is visible and not down.
6. **No chase:** a soldier whose target is a craft holds and shoots. He never runs after it.
7. **Pick:** a craft inside air range scores as if 30 m nearer in the base picker. V63's ladder scorer is untouched.
- Red controls: env `REACH_AMALAIR_CONTROL=nosight|nolead|chase`. OLDMODEL put-back: `force_v66()` / `reset()`.
- Crewed Amalgam vehicles (Wraith, Ghost and the others on `crew_v58`) aim their guns at the crew's brain target, so they inherit air targets through the
  same brains. Their turret elevation limits are untouched (see the gaps).

## Files
- New: `fps/v68/amalair/amalair.gd`, `data/v68/amalair.json`, `tests/v68amalair/amalair.gd`.
- Hooks: 13 anchored edits in `fps/merge02/director.gd` (4), `fps/merge02/brain.gd` (8) and `fps/v66/aggro/aggro.gd` (1). Every hook is a no-op while OFF.

## Apply
```
python -I tools\patch_amalair_v68.py <V68 source dir> --check     # every anchor must match exactly once
python -I tools\patch_amalair_v68.py <V68 source dir>             # backs up each file as *.amalair_v68.bak, hooks, copies files\
python -I tools\patch_amalair_v68.py <V68 source dir> --revert    # put back
```

## Checks to run (after the V68 --core gate, PC quiet)
1. **OFF = before:** `--core` with the switch off. The hooks must change nothing (golden hashes, AI gauges as before).
2. **Gauge** `godot --headless --fixed-fps 60 --path . -s res://tests/v68amalair/amalair.gd`. It needs 2 craft in `game.aircraft` in the
   `v66_desert_play_medium` row, so adjust the fixture if that row has fewer. Gates: SEE, HIT, LEAD, HOLD, QUIET (400 m out: no shots) and NPC.
   Reds: `-- --control=off` (SEE, HIT and NPC fail), `nosight` (SEE fails), `nolead` (LEAD fails), `chase` (HOLD fails). Each red must fail once.
3. **AIBUDGET rerun** (standing rule for AI features): n=200 soldiers plus one craft flying over them, switch on vs off in one hold with the
   V66final control. Watch sight rays a tick (aggro's `ray_cap_per_tick` 11; the gauge prints rays a tick and `amalair.stats.scan_us`) and the 5 % gate.
4. **Real input arm** (Rule 12): fly a Drawbridge from the Air Pad over a landed Amalgam squad in PLAY.bat with `REACH_AMALAIR_V68=on`. Expect
   plasma fire up at the hull, hits in the HUD and hull, and more hits hovering than passing fast.

## Gaps (shipped OFF with these written down)
- A LAN joiner's craft is not a target (only the host player's seat and NPC MAD craft are). Sync is already Claude 1's V68 network row.
- Crewed Amalgam vehicle turrets keep their own elevation limits. A Wraith may not be able to point up at a craft overhead. That's not checked.
- A soldier's arms and torso follow the gun's pitch only to about 52 degrees (cosmetic). Shots go along the true aim.
- The V63 ladder scorer (threattgt_v63) uses ground `range_m` in its hit-chance term. It's left alone, and on its own it does nothing when it's off.
- Amalgam flyers (Moths, Dragonflies, Cicada guns) shooting MAD craft air-to-air is not in this package.
- Every number is a GUESS, unratified: air_range_mult 2.5, lead_frac 0.5, air_track_dps 90, air_pick_bonus_m 30, scan_s 0.5.
