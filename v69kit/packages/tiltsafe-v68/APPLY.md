# TILTSAFE v68 (switch `tiltsafe_v68`, OFF). 10 Dec 2026. Fiction: a video game.

Costa 10 Dec 12:07Z, after the Crossbow eject: "you need a certain level of speed, not just tilt, to blow up the plane."

## What it changes (ON)
1. `fps/v66/enginedmg/engines.gd _hover_post`: a hover craft tipping past `upset_disable_deg` (70) is no longer disabled as "Engine failure". Physics and the pilot decide; if it meets the ground the speed rules judge it (controller contact rule; touchdown judge).
2. `fps/v66/crash/deadstick.gd outcome()`: the TILT column can make a touchdown HARD at most, never FATAL. Only sink speed (> 18 m/s, or freefall's 25) or ground speed (> 0.5 of top) make it fatal (blow up, everyone dies).
Not touched: the blow-up-on-contact speed (data/v58 contact rule 120 m/s; airbal_v68 proposes 160, thread "Balance aircraft health"), hovertrim_v68, dsground.

Pairs with hovertrim_v68 (MOTH_V68e): hovertrim stops a HEALTHY craft tipping; tiltsafe stops tilt alone from killing a craft that does tip (a real engine loss).

## v1.3 (10 Dec 12:40Z): HOLD E for craft
A flipped CRAFT shows "Hold E · Flip <name>" and rights after E is held `flip_hold_s` = 1 s (the game's other holds), via UseList's own hold entries (kind "hold", id flip_craft) and a timer in tiltsafe.hold_tick (one more line in flip.gd tick). Ground vehicles keep their tap. Hooks now 8. Cloud gauge PASS, red FAIL, revert byte-exact. PC row: the flip row below, held 1 s (a tap must NOT right it).

## v1.2 (10 Dec 12:30Z) Costa 12:17Z: "under a certain speed, you shouldn't take damage, no matter the tilt ... if you're upside down and not moving, it should kick you out, and you'll have to do the halo hold E to flip"
ON also:
3. Touchdown rule: the TILT column counts for nothing (level or severity). Sink + ground speed alone decide belly / hard / fatal and how much it hurts (scales with speed). (v1/v1.1 capped tilt at hard; superseded.)
4. A damaged hover craft touching at <= soft_land_mps (3) is a plain landing whatever its tilt (engines.gd _hover_touchdown).
5. An impact (sink and slide together) under `no_hurt_mps` = **6 m/s** (my pick: a firm landing) hurts nobody aboard (mgr.gd on_touchdown). Above it the old belly/hard hurt applies.
6. FLIP: reuses the existing Halo-rules flip (flipeject_v59, fps/v59/feelb1/flip.gd, ON in play): a craft lying on its side or roof (up < 0.35, ~70 deg) at rest (< 1 m/s) for 1.5 s throws everyone out; "E · Flip" beside it sets it upright. It is a press of E today (the existing rule), not a hold. A crashed hull / wreck never counts. Craft righting is set straight + stopped in tiltsafe.right_craft (craft have no pending_pose); its rest height uses flip.gd's default 0.9 m (+0.15), so it may drop a little onto its gear.
Hooks now 6 (engines.gd x2, deadstick.gd, mgr.gd, flip.gd x2). flip.gd is CRLF: the patcher keeps its line ends (revert byte-exact on all 4 files, cloud).
PC rows added: flip a Crossbow onto its roof (tacmap teleport or the dev console), sit in it: thrown out after ~1.5 s; E beside it rights it; fly it off. With the switch off: nothing happens (craft keep their pilot, old rule).

## v1.1 log lines (10 Dec 12:20Z)
Costa's play logs showed NO cause for the Crossbow/Trebuchet deaths. v1.1 prints a `TILTSAFE event:` line every time either hook fires, with the switch on or off (the craft, pitch/roll at the upset; fatal-by-tilt touchdowns). Fold tiltsafe with the switch OFF if need be: the log lines alone tell the next playtest why a craft died.

## Apply
`python -I tools/patch_tiltsafe_v68.py <source_dir> --check`, then without `--check`. `--revert` restores both files byte for byte (checked in cloud). Env `REACH_TILTSAFE_V68=on|off` wins; red `REACH_TILTSAFE_CONTROL=old`. Order vs hovertrim / airbal does not matter (different anchors; airbal edits airdmg.gd + flightdmg.json, not these lines).

## Cloud 10 Dec (V68 fold2 tree, Godot 4.7.2)
`godot --headless --path <tree> --script res://tests/v68tiltsafe/gauge_tiltsafe.gd`: TILTSAFE: PASS (slow 80 deg nose-in: old fatal, on belly (v1.2); 12 m/s tilted = hard; no hurt under 6 m/s; 30 m/s sink still fatal; fast slide still fatal; upset hook off/on). Red control=old: FAIL.

## Owed on the PC
| row | env | want |
|---|---|---|
| gauge_tiltsafe | (none) | TILTSAFE: PASS |
| gauge_tiltsafe red | REACH_TILTSAFE_CONTROL=old | FAIL |
| Moth mo01 (MOTH tree) | REACH_HOVERTRIM_V68=off, REACH_TILTSAFE_V68=on | no "Engine failure" disable (it tips; pilot keeps the seat until it hits) |
| Crossbow/Hawk hover rows (queued tonight) | add an arm with REACH_TILTSAFE_V68=on | no disable from tilt |
Core gate with the switch off.

## Open (Costa's call later)
- A slow touch at a big tilt is now a HARD crash at full severity (player takes ~90 % health, climbs out). Severity could be made speed-only too.
- A healthy craft that tips with no disable keeps flying with no assists; with hovertrim ON a healthy craft no longer tips, so this mostly matters after a real engine loss.
