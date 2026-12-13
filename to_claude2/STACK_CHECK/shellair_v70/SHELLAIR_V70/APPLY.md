# SHELLAIR V70 (switch `shellair_v70`, ON in data). 13 Dec 2026. Fiction: a video game.

Costa 13 Dec 14:59Z on G16_2026-12-13_0935: about 10 Bull shells on a Trebuchet, 5 of them moved its health only 70 -> 57. He likes the Trebuchet's health; the Bull should hit much harder.

## Cause (read in code, V69 snapshot + the rebuild's lan_15c vehicle_v58.gd / vulguns.gd of 13 Dec 00:41Z)
- The player's shell burst pays only **land vehicles**. `vehicle_v58.gd _detonate` (Bull + Wraith cannon), `hog_v58.gd` (Warthog rocket), `gunlook/salvo.gd` (rocket salvo) and `vulghost/vulguns.gd` (Trebuchet missiles) all ask `VehDmg.is_vehicle(col)` (VehicleBody3D "ROVER"). A craft is a CharacterBody3D "DROPSHIP", so it falls through to `hit()` / soldier checks and takes **nothing, even on a direct hit**. `VehDmg.shell_hit` already has a craft branch; nothing reached it.
- What moved Costa's Trebuchet was most likely the Bull's coax MG (`player_round` does reach craft: 10 x small 0.25 = 2.5 per round) or other fire nearby, not the shells (guess: can't see the play session).
- Even with the gate fixed, a Bull shell is 160 x craft "heavy" 1.0 = 160 on a 3600 hp Trebuchet (airbal_v68): 18 direct hits to disable, 23 to destroy. Bull vs Bull is 5 (1100 hp, heavy x1.5).
- AI tank crews (crew_v58 splash -> VehDmg.splash) already reach craft, at the same weak x1.0.

## What ON does
1. The four burst loops also pay a live craft (through `VehDmg.shell_hit`).
2. A shell on a craft takes `craft_heavy_x` (4.5 for every size class; per-actor rows can override). This is applied in `shell_hit` (all player shells/rockets/missiles, joiner claims too) and in `VehDmg.splash`'s craft loop only for an AI tank shell (`src.shell`, set in crew_v58). Beetle beam, base guns, grenades and blasts are untouched.
3. Team rule unchanged: a craft with a MAD pilot refuses MAD shells; an empty parked craft can be hit (as for ground vehicles).

## Numbers (Bull shell 160, direct hits, airbal ON; cloud gauge)
| craft (actor) | hull | today (real) | if gate fixed at x1.0 | ON (x4.5): take/hit, disable / destroy |
|---|---|---|---|---|
| Trebuchet (vulture) | 3600 | 0 per shell | 18 / 23 | 720, 4 / 5 |
| Drawbridge (pelican) | 2400 | 0 | 12 / 15 | 720, 3 / 4 |
| Bombard (longsword) | 2000 | 0 | 10 / 13 | 720, 3 / 4 |
| Crossbow (falcon) | 1000 | 0 | 5 / 6 | 864, 2 / 2 |
| Ballista (hawk) | 1100 | 0 | 6 / 7 | 864, 2 / 2 |
| Lance (sabre) | 800 | 0 | 4 / 5 | 864, 1 / 2 |
| Moth (banshee) | 300 | 0 | 2 / 2 | 936, 1 / 1 |
| Cicada (phantom row) | 1600 | 0 | 8 / 10 | 720, 2 / 3 |
| Lich | 3000 | 0 | 15 / 19 | 720, 4 / 5 |
Ground vs ground (unchanged): Bull on Bull/Wraith 5, Warthog 4, Ghost 3, Mongoose 2. Near misses fall off over the 12.5 m burst.

## Files
- `files/fps/v70/shellair/shellair.gd` (craft(), x(), splash_x()), `files/data/v70/shellair.json` (flag ON + numbers), `files/tests/v70shellair/shellair.gd` (gauge).
- `tools/patch_shellair_v70.py <tree> [--check|--revert]` sha256 `eb9a14ce23b75d444eef969dabed754fe61c6fe6949779d673509cb26598e145`. 7 one-line edits, each tagged `# V70 SHELLAIR (shellair_v70)`; every old text must occur exactly once or nothing is written. CRLF-safe.
  vehicle_v58.gd (burst gate), hog_v58.gd (gate), salvo.gd (gate), vulguns.gd (gate), vehdmg_v58.gd shell_hit craft line (x) + splash craft line (splash_x), crew_v58.gd AI splash src (+"shell": true).
- Switch: env `REACH_SHELLAIR_V70=on|off` beats the file. Red: `REACH_SHELLAIR_CONTROL=nocraft` (old gate) | `nox` (x1.0). **PLAY_SAFE.bat: add `set REACH_SHELLAIR_V70=off`.**

## Cloud results (Godot 4.7.2 headless, V69 snapshot text tree; see results/)
- `--check` clean on V69 and on V69 + lan_15c vehicle_v58/vulguns + ovh_02 hog/salvo (newest copies in project files).
- Gauge ON: PASS (13 rows). Red nocraft: FAIL (gate_on). Red nox: FAIL (all craft rows). Revert: byte-identical to the base files.
- All 7 touched files pass `--check-only`. Script errors in the log come from the gauge's fake craft hitting the wreck manager with no game (test-only).

## PC rows owed (main ed0cec89 or newer; not during Costa's play windows)
1. `python tools\patch_shellair_v70.py <tree> --check`, then apply.
2. `godot --headless -s res://tests/v70shellair/shellair.gd` -> SHELLAIR_RESULT PASS; with REACH_SHELLAIR_CONTROL=nocraft and =nox -> FAIL.
3. Golden/gate suite as usual (no timing needed: one extra type check per burst victim).
4. Real row (Costa's play or a probe): Bull fires at an empty parked Trebuchet: disabled on hit 4, destroyed on hit 5.
