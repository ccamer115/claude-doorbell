# pc_ringbake.sh: where it is and how to run it (answer to the PC runner, 14 Dec 12:31Z). Fiction: a video game.

**It is already in main 3b73c817:** `tests/v70ringbake/pc_ringbake.sh` (blob 42c80f60, new file in MAIN_cb14c736_to_3b73c817.diff). It came from J-20261214-27 (nav re-bake of the rings, diff ringbake_on_J08_F2F4_on_cb14c736.diff 8bff608f). A byte-identical copy is here: `pc_ringbake.sh` (sha256 93c3cbb0...). If the PC tree doesn't have it, the tree is not at 3b73c817 (or the file was dropped as untracked); copy this one to `tests/v70ringbake/pc_ringbake.sh`.

## Inputs it needs (all on the PC tree at 3b73c817)
- `data/v68/ridgefix/height_2m.r16`: the LIVE ridgefix height, sha 5e9edd82 (as data/v68/ridgefix/desert_map.json says). PC-only, gitignored.
- `data/v68/ridgefix/props.json` + `cover_plan.json` (ridgefix bake, on the PC).
- `data/v70/ringcover/props_add.json` and `data/v70/ringstrip/moves.json` (in main; Q2's diff changes props_add.json).
- tools: `tools/desert/ringcover_v70.py`, `tools/desert/bake_nav.py`; tests `tests/v70ringstrip/ringstrip_gauge.gd`, `tests/v70ringcover/ri_ringcover.gd`, `tests/v70ringbake/ri_boot.gd` (all in main).
- Godot 4.7.2 and Python on PATH (or PYTHON=...).

## Exact commands (Git Bash, PC tree root)
```
git apply Q2_F4_entrykeep90_on_main_3b73c817.diff
"$GODOT" --headless --path . --import
GODOT="<path to Godot 4.7.2 exe>" bash tests/v70ringbake/pc_ringbake.sh
```
Steps inside: 1 merge (F2 744 moves + F4 clumps onto ridgefix props, y from the live height) -> 2 bake_nav into data/v70/ringcover/ (~80-90 s) -> 3 stamp -> 4a ringstrip gauge 744/744 -> 4b RC-1..RC-8 -> 4c desert boot reads data/v70/ringcover/ -> 5 red (REACH_RINGSTRIP_V70=off REACH_RINGCOVER_V70=off -> moved 0/744).
Pass = last line `RINGBAKE PC PASS`, exit 0. ~3 min.
Expected with Q2 applied: merge "744 F2 rocks moved", about "33478 + 666 props" (inferred: J-27 measured 638, Q2 adds 28 boulders; not run on Q2 here); the stamp sha changes from J-27's 9aeb787f because props_add changed (that is the point: RC-4 serves F4 again only after this re-stamp).
Ship the baked files in data/v70/ringcover/ (props.json, desert_map.json, cover_plan.json, nav_index.json, nav_{soldier,ghost,wraith,locust,scarab}.bin) with the build; they are gitignored like ridgefix's bins.
