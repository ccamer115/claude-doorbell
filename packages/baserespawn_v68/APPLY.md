# baserespawn_v68: after a death you respawn at the base, never where you died

Fiction: Project Reach is a video game. Ask (Costa, 10 Dec 01:13Z): "I respawn where I die. So now I'm just getting killed over and over again by the same unit. I should respawn at the base."

## Cause (reproduced in the cloud)
Both death doors (fps/systems/vitals.gd `_recover_c1`, on foot; fps/v58/foefire_v58.gd `_player_up_c1`, vehicle knocked out / vehdmg) respawn with
`game.reset_player("demo")`. That checks the start with Recovery.supported_pose (ray + 0.35 m capsule). If ANYTHING stands on the start
(a parked/delivered vehicle, a wreck, a marine, a dropped building), it says "Review start obstructed; position retained" and returns false:
the body is healed where it died (the message is then overwritten by "Medical recovery · returned to hangar", so it looks like a respawn).
Gauge red BR-BLOCK: crate on the start, death 277 m out -> respawned 0.0 m from the death spot with the switch off.
Also: the deployed-Elephant respawn (elephantspawn_v66, ON) picks the Elephant nearest the DEATH spot; with this switch on the base wins (data `elephant_wins: false`).

## What it does (switch `baserespawn_v68`, data `data/v68/baserespawn.json`, OFF in data; ON via bats `set "REACH_BASERESPAWN_V68=on"`)
After the old respawn (and after the death camera), `fps/v68/baserespawn/baserespawn.gd apply()`:
releases a seat if still held; if the player is within 8 m of the base start (review_starts "demo" = Firebase Anvil start in the desert) nothing changes;
else the start if clear, else the first clear spot on rings 4/7/10/14 m round it, else the start forced onto the floor. Message "Respawned at Firebase Anvil".
Never the death spot. GDScript + JSON only, no art, no imports. Works on foot and in any vehicle.

## Apply (either way)
A) `python -I tools\patch_baserespawn_v68.py <source> --check` then without --check (one anchored hook in each of vitals.gd and foefire_v58.gd,
   keeps CRLF, backs up *.baserespawn_v68.bak, copies the module, data, gauge). `--revert` undoes.
B) copy `tree\` over `<source>` ONLY if the two originals match SHAS.txt (fold2 shas).
Then add `set "REACH_BASERESPAWN_V68=on"` to PLAY.bat / MENU.bat (and any survival bat). Recommended ON for V68_1.

## Gauge (cloud Linux, V68 fold2 tree + V68_PLAY.bat env, headless) - ALL GREEN 10 Dec ~01:35Z
`godot --headless --fixed-fps 60 --path . -s res://tests/v68baserespawn/probe_baserespawn.gd` with PLAY.bat env + `REACH_BASERESPAWN_V68=on`
- ON: PASS 4/4. BR-VEH: Warthog bought, moved 300 m out, knocked out -> on foot at the start, 302 m from the death spot.
  BR-FOOT: killed on foot 300 m out -> at the start. BR-BLOCK: crate on the start, killed 277 m out -> 4.0 m from the start (ring), "Respawned at Firebase Anvil". 82 s, 3.4 GB.
- Red `REACH_BASERESPAWN_V68=off`: FAIL (BR-SWITCH, BR-BLOCK: 0.0 m from the death spot) as wanted. BR-VEH/BR-FOOT pass off too (start clear = old path works).
Logs results/ (BR_on.log, BR_red_off.log, SUMMARY.txt); rows results_rows.json.

## PC rows owed (logic only, no timing)
1. Apply --check on the V68_1 tree. 2. ON row + off red (exit 0 / 1). 3. Costa: die out in the field (on foot and in a vehicle) -> stand at Firebase Anvil.
Perf: nothing per frame; runs only at a death.
