Cloud smoke of tests/v68/edgecaps/probe_anvil68.gd (EDGECAPS_V68 Anvil, Claude2 8 Dec 2026). Fiction: a video game. NOT the game.
A stub project: flat ground, a stub game (fps/scenes/stub_game.gd: a player running the controller's tick ptick.gd and the real unstick, driven by
game.test_command), stub terrain/loader/survival/unpause, and the REAL fps/v66/desert/anvil_layout.gd (patched with tools/patch_anvil_edgecaps68.py)
through fps/v66/desert/stub_anvil.gd, which only swaps every GLB scene for a 1 cm box (the cloud has no art; collision comes from the art json as in the game).
To rebuild: copy in fps/v66/desert/anvil_layout.gd (laptop master) + patch it, fps/v68/edgecaps/edgecaps.gd, fps/v61/veh/unstick.gd + loader.gd (95d),
data/v66/desert/anvil_*.json, data/v68/edgecaps/anvil_v68.json + edgecaps.json, tests/v68/edgecaps/{probe_anvil68,ptick,ptbody}.gd, then
  REACH_ANVIL_SURVONLY=off PT_REAL=1 REACH_EDGECAPS_V68=on|off [REACH_ANVILCOLLMERGE_V67=on] godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_anvil68.gd
Results: cloud/anv68_stub7_on.log PASS, cloud/anv68_stub7_merged.log PASS, cloud/anv68_stub7_off.log FAIL (the red).
