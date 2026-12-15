# Where things are (for the reviewer)

Godot 4.7.2 project; open project.godot. GDScript game code, C++ GDExtensions, Python tools.
- fps/: the game. fps/systems/ (demo, possession, combat, camera), fps/vehicles/ and fps/actors/ (craft, rover, dropship), fps/merge02/ (soldiers, director, brains),
  fps/v58..v69/ (feature layers by version), fps/v70/<name>/ (one folder per v70 switch: <name>.gd reads data/v70/<name>.json).
- data/: JSON settings. data/v70/<name>.json has flags + values per switch; data/v70/swreg.json is the switch register (owner, default, gauge, red).
- native/reach_soldier/src, native/reach_ai/src: the C++ soldier/brain kernels (built DLLs are not included).
- fps/v67/net/ and fps/v68/survnet/: LAN multiplayer (ENet; host authority).
- fps/v67/survival/: the survival mode (waves, dropships, ceilings).
- tests/: headless gauges (tests/v70<name>/ for each switch), golden dumps (tests/golden/).
- tools/v70/: repository gates (switch register, warnings, per-tick loads, coverage).
- docs/: v70_architecture.md, v70_switches.md (generated switch list), v70_coverage.md, v70_ship_checklist.md, SPEC.md, VERSIONING.md.
Every v70 switch can be turned off with an environment variable REACH_<NAME>_V70=off.
