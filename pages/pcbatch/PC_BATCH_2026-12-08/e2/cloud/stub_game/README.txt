Cloud smoke of tests/v68/edgecaps/probe_e2_68.gd (EDGECAPS_V68 Trebuchet E2, Claude2 8 Dec 2026). Fiction: a video game. NOT the game.
REAL files: fps/v66/craftw1/aboard.gd (laptop master/fold, patched with tools/patch_aboard_edgecaps68.py), fps/v66/craftw1/loader.gd,
data/v66/craftw1/craft.json, assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json (the V68 fold copy, sha 69eb44ca...), fps/v61/veh/unstick.gd
+ loader.gd (95d), fps/v68/edgecaps/edgecaps.gd + data/v68/edgecaps/vulture_v68.json (this package).
STUBS: fps/v66/ffx02/bind.gd (Vulture -> the E2 file), fps/v59/seatdoor/use_list.gd, fps/v66/vulghost/{vulsettle,vulmodel,vulengines}.gd (no-ops; the
probe row has vulfix/vulengines off), tests/v66common/unpause_v66.gd, data/ui/tests_menu_v59.json, and fps/scenes/main.tscn = the bare game moved to
(37.5, 3.2, -21.4) and turned 31 deg with inject_e2 off, so mode=desert runs the probe's desert path (find the CraftW1 node, frame conversions, binding).
  PT_REAL=1 REACH_EDGECAPS_V68=on|off godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/probe_e2_68.gd -- mode=bare|desert
