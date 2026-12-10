# beetleslow_v68 v1: slow the Titan Beetle's weapons (Costa, playing V68, 10 Dec 2026 01:16Z + 01:17Z)

Costa: "both of their weaponry are way too fast. The top gun, bullet travel speed cut to maybe 25%, and the laser cut down slower than that." + "slightly less damage, maybe 50% each."

## What changes (switch `beetleslow_v68`, env `REACH_BEETLESLOW_V68=on|off` wins; OFF = V68 exactly)
- **Top gun** (the AA turret on the Beetle's back: LMB main plasma bolt + RMB repeater, same barrels): bolt speed x0.25 (main 240 -> 60 m/s, repeater 300 -> 75 m/s). The bolts are now real flying bolts, stepped every 0.05 s along their line. Before, the hit was decided by a ray at the moment of firing and always landed on that body when the bolt "arrived", so a slow bolt would still have followed its target. Now anything that has moved off the line gets missed. That's the point of slow bolts: you can dodge them.
- **Laser** (white-gold focus beam): x0.2, which is "slower than the top gun's cut", on BOTH of these:
  - how fast the beam front runs out: 1200 -> 240 m/s (about 0.9 s to reach 220 m, was 0.2 s)
  - how fast the focus barrel sweeps and tracks onto you: yaw 0.6 -> 0.12 rad/s (about 7 deg/s), pitch 0.5 -> 0.1 rad/s
  Charge (0.9 s), beam length (3.5 s) and cooldown (9 s) are unchanged.
- **Damage x0.5** on all three (vehicle, soldier and player values; splash follows).
- Every number is a scale in `data/v68/beetleslow.json` for Costa to tune.

## Files
- `files/data/v68/beetleslow.json` sha256 a2f34ab1ce80b1fb
- `files/fps/v68/beetleslow/beetleslow.gd` sha256 626fe235e56d0f22
- `files/tests/v68beetleslow/probe_beetleslow.gd` sha256 63804f0e3de6abd6
- `tools/patch_beetleslow_v68.py` sha256 828638f529eeabb5

## Apply (PC, V68_1 source tree)
1. Copy `files/*` over the source root (3 new files, no existing file is replaced).
2. `python tools/patch_beetleslow_v68.py <source root>`: patches `fps/v67/beetleguns/beetleguns.gd`. Expected before = **70995ef44f8c15ed** (V68 fold2), after = **aba9eaf9930151ad**. It's idempotent and refuses if an anchor is missing. `--check` dry-runs.
3. Bats: add `set "REACH_BEETLESLOW_V68=on"` next to `REACH_BEETLEGUNS_V67=on` in PLAY.bat, PLAY_NOISE_OFF.bat, MENU.bat, SURVIVAL_HOST.bat and SURVIVAL_JOIN.bat.
4. No new .gdextension and no import pass needed (plain GDScript + JSON).

## Gauge (ran in the Linux cloud runner on the V68 fold2 tree, PLAY.bat env, headless 60 fps: 4/4 rows OK, ~160 s each)
`--script res://tests/v68beetleslow/probe_beetleslow.gd -- --gate=guns` (it extends the V67S4b BEETLEGUN probe: the desert's parked Beetle, a stand-in AI crew, a target vehicle 220 m out). The line to read is `BS-GAUGE: PASS|FAIL`.
| row | env | want | got |
|---|---|---|---|
| arm | REACH_BEETLESLOW_V68=on | PASS | PASS (7/7) |
| red | REACH_BEETLESLOW_V68=off | FAIL | FAIL (6) |
| red | + REACH_BEETLESLOW_CONTROL=nostep (old homing landing) | FAIL | FAIL (BS-DODGE 99 % hits) |
| red | + REACH_BEETLESLOW_CONTROL=noscale | FAIL | FAIL (5) |
Arm numbers: main bolt 3.75 s to 220 m (V68 0.95 s); repeater 3.00 s (V68 0.98 s); per hit main 67.5 (V68 135), repeater 5 (10), beam tick 39 (78); beam front reaches the target in 0.82 s (V68 0.17 s); barrel turn 0.120 rad/s (V68 0.600); a target strafing at 8 m/s took 25 % of bolts (V68 101 %). Logs are in `gauge_results/`.
PC rows (optional, timing-free): the same 4 rows through the V68_1 pck.

## Watch in play
With the AI crew aiming at where you are now (it doesn't lead), a target that keeps moving will mostly be missed by the top gun at range. If that turns out too easy, the next knob is AI lead, not more speed.
