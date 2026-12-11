# baserespawn_v68 v1.1: after a death you respawn INSIDE Firebase Anvil (Command's courtyard), never where you died

## v1.1 (10 Dec ~12:20Z), Costa 12:05Z on V68_2: "I spawned in a different place, but I didn't spawn where the base was. I want to spawn in the fire base."
- v1 sent the body to review_starts "demo" = the desert's anvil_player_start (29, 78): 83 m south of Command, OUTSIDE Command's wall ring (46.8 m),
  by the Supply Depot. The drop-in used to hand the body over in Command's courtyard (S4G.spawn_point, s4gspawn_v67); with the V69 fly-in replacing
  the drop-in nobody does, and the death respawn never did.
- v1.1 target, first that exists: (1) Command's courtyard by its door, S4G.spawn_point() = (0, floor, 4), yaw 180 (s4gspawn_v67, ON in the bats);
  (2) Command's crew deck (dropin.json spawn_building/spawn_local, floor ray); (3) the old game start. Ring fallback + forced floor unchanged.
- Upgrade from v1 (V68_2): run the patcher again (hooks report ALREADY, the 3 files are re-copied) or copy tree/ (vitals.gd/foefire_v58.gd unchanged from v1).
- Gauge v1.1 also requires every death row to end < 46 m from Command (0, 0) and < 15 m from the courtyard. New red `REACH_BASERESPAWN_CONTROL=oldstart` (= v1).
- Cloud 10 Dec ~12:25Z: ON PASS 4/4 (vehicle death 300 m out -> (0, 46, 4), 4 m from Command centre; on foot -> same; courtyard blocked -> 4 m ring spot, 5.7 m from centre).
  Red off FAIL 4 rows; red oldstart FAIL 3 rows (83 m from Command = the V68_2 miss). Logs results/.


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

## v1 gauge (cloud Linux, V68 fold2 tree + V68_PLAY.bat env, headless) - ALL GREEN 10 Dec ~01:35Z
`godot --headless --fixed-fps 60 --path . -s res://tests/v68baserespawn/probe_baserespawn.gd` with PLAY.bat env + `REACH_BASERESPAWN_V68=on`
- ON: PASS 4/4. BR-VEH: Warthog bought, moved 300 m out, knocked out -> on foot at the start, 302 m from the death spot.
  BR-FOOT: killed on foot 300 m out -> at the start. BR-BLOCK: crate on the start, killed 277 m out -> 4.0 m from the start (ring), "Respawned at Firebase Anvil". 82 s, 3.4 GB.
- Red `REACH_BASERESPAWN_V68=off`: FAIL (BR-SWITCH, BR-BLOCK: 0.0 m from the death spot) as wanted. BR-VEH/BR-FOOT pass off too (start clear = old path works).
Logs results/ (BR_on.log, BR_red_off.log, SUMMARY.txt); rows results_rows.json.

## PC rows owed (logic only, no timing)
1. Apply --check on the V68_1 tree. 2. ON row + off red (exit 0 / 1). 3. Costa: die out in the field (on foot and in a vehicle) -> stand at Firebase Anvil.
Perf: nothing per frame; runs only at a death.

## v1.2 patcher (10 Dec ~12:30Z, PC finding: a foefire_v58.gd.baserespawn_v68.bak left behind differed from the reverted file)
Cause: apply writes the .bak only when it patches. On a tree that already had the hook (V68_2 carries v1) it says ALREADY and writes none, so a
.bak there came from an earlier apply on an older tree. The old --revert copied that .bak back, which would roll back other folded changes in foefire.
Fix: --revert now undoes the hook by text (the inserted lines out, nothing else touched), deletes any .bak, and exits 1 if the hook was hand-edited.
Checked: apply, plant a stale .bak, revert -> both files back to the fold2 shas (99ce1256 / 0bebf42b), .baks gone, re-apply clean. Game files unchanged from v1.1.
