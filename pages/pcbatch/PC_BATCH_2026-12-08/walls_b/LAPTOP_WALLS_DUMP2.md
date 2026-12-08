# Laptop run: wall line dump 2 (EDGECAPS_V68 WALLS_b; REPLACES WALLS' copy)

Fiction: a video game. Test code only, on the fold copy. One Godot at a time; light (about 1 minute a run, no desert scene).

1. Copy `laptop/tests/v68/edgecaps/model_dump.gd` (v2b, LF) over the fold copy's `tests/v68/edgecaps/model_dump.gd`. With no new arguments it dumps as before.
2. RIM first (the demo ground), from the game folder:
   ```
   set REACH_DESERTRIM_V67=on
   godot --headless --path . -s res://tests/v68/edgecaps/model_dump.gd -- --what=walls --ground=tiles --pose=raised
   godot --headless --path . -s res://tests/v68/edgecaps/model_dump.gd -- --what=walls --ground=tiles --pose=mid
   godot --headless --path . -s res://tests/v68/edgecaps/model_dump.gd -- --what=walls --ground=tiles --pose=lowered
   godot --headless --path . -s res://tests/v68/edgecaps/model_dump.gd -- --what=walls --ground=tiles --red=empty
   ```
   Expect `MODELDUMP ground: RIM v4 (desertrim_v67 on), height file sha 57fd7601...`, five `ground at vertex` lines (Rim: about 35.1, 37.1, 36.7,
   38.5, 40.5 m), then `MODELDUMP walls_full shapes=N`, N about 108 + 2 to 4 ground tiles (the red: 0).
3. Base (optional, low priority): the same three pose runs with `set REACH_DESERTRIM_V67=off` (expect BASE, sha 4de3a577..., about 43.5-44.4 m).
4. Send to /mnt/project-files flat: `user://edgecaps_walls_full_[mid_|lowered_]tiles_rim.json` (and `_base` if run), renamed
   `EDGECAPS_DUMP_walls_<raised|mid|lowered>_tiles_<rim|base>.json`, plus the printed MODELDUMP lines of every run. The red's file name ends _base
   whatever the ground (it builds nothing).
