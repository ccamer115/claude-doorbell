# Laptop run: wall line dump 2 (EDGECAPS_V68 WALLS)

Fiction: a video game. Test code only, on the fold copy. One Godot at a time; light run (about 1 minute each, no desert scene).

1. Copy `laptop/tests/v68/edgecaps/model_dump.gd` over the fold copy's `tests/v68/edgecaps/model_dump.gd` (LF, as the laptop's copy of 8 Dec 03:06Z).
   The change is `laptop/model_dump_v1_to_v2.diff`. With no new arguments it dumps exactly as before.
2. Run four times from the game folder (headless):
   ```
   godot --headless --path . -s res://tests/v68/edgecaps/model_dump.gd -- --what=walls --ground=tiles --pose=raised
   godot --headless --path . -s res://tests/v68/edgecaps/model_dump.gd -- --what=walls --ground=tiles --pose=mid
   godot --headless --path . -s res://tests/v68/edgecaps/model_dump.gd -- --what=walls --ground=tiles --pose=lowered
   godot --headless --path . -s res://tests/v68/edgecaps/model_dump.gd -- --what=walls --ground=tiles --red=empty
   ```
3. Expect, each run: `MODELDUMP ground: height file sha ...`, five `MODELDUMP ground at vertex i (x, z): h` lines, then `EDGE DUMP ...` and
   `MODELDUMP walls_full shapes=N` with N about 108 + 2 to 4 ground tiles (the red: `shapes=0`).
4. Send to /mnt/project-files flat: `user://edgecaps_walls_full_tiles.json`, `edgecaps_walls_full_mid_tiles.json`, `edgecaps_walls_full_lowered_tiles.json`
   (the raised file has no pose suffix), renamed `EDGECAPS_DUMP_walls_<raised|mid|lowered>_tiles.json`, plus the printed lines of all four runs
   and the sha256 of the master's `data/v66/desert/height_2m.r16` and `desert_map.json`.

The cloud then runs the same sweep, lock walk and walk-ins on the three poses on the real ground.
