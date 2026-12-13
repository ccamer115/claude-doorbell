# CRV17 item 6: heli2once_v70 (duplicate "Old hover controls" box in the pause menu). Fiction: a video game.
Base main 8d973774, Godot 4.7.2 Linux headless, cloud. Nothing pushed. Patch `6_heli2once_v70.patch`, checked clean on 8d973774.
Switch **heli2once_v70**: env `REACH_HELI2ONCE_V70=on`. Default OFF (old code).

## Diagnosis
`fps/ui/hud.gd:171` and `:173` both call `heli2.gd option(box, game)`, so the pause menu would get two "Old hover controls" check boxes.
**In today's game this draws nothing either way:** `heli2.on()` returns false since Step 6d (helischeme_v2_v66 folded off, only tests set `_flag`), so `option()` returns at once. The fix is code craft, with no change the player can see unless heli2 comes back.

## Fix
With the switch on, the second call (line 173) is skipped. Line 171 stays.

## Gauge `tests/v70heli2once/heli2once.gd` (measured)
Forces heli2's `_flag = true`, runs the real `hud.gd setup()` on a stub game (`stub_game.gd`), and counts "Old hover controls" CheckButtons.
ON: boxes 1, `HELI2ONCE RESULT PASS`, exit 0. OFF red control: boxes 2, `FAIL`, exit 1.
Stub noise in the log (vehicle_tuner/minimap/level menu reading fields the stub doesn't have) comes after or beside the menu rows, and is the same in both runs.
