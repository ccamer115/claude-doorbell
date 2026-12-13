# K6 SAVE CRASH DRILL (13 Dec ~18:45Z, cloud). Fiction: a video game.

**Result: 50/50 real kills inside the save's file step left a good save that the game loads. One gap is found by a staged kill: killed between the roll and the final rename, the game says "No save yet" though save.1.json is good. No patch is made (see below).**

Tree: 8d973774 + main 895bbfae + I5 v3 (has E9 saveblobsha_v70 ON) + wreckdig/B7. Code under test: the real sim/save/save_file.gd (tmp + rename, rolling save.1-3.json) and E9's blob check sum. Saves are real 6.2-6.4 MB battle saves of the `main` fixture.

## How
- tests/v70savedrill/savedrill.gd: `--mode=writer` makes 3 good saves, then saves back to back; `--mode=check` (a fresh process) does what the game's LOAD does (client/save/save_ui.gd load_save with no path reads save.json only), then tries every rolled copy. Every loaded state hash must be one the writer logged (no "FOREIGN" torn-but-accepted save).
- tests/v70savedrill/run_drill.py: waits for the file step to start (save.json.tmp appears), then sends SIGKILL after a random 0-12 ms. The 6 MB file step takes ~2-5 ms here, so kills land while the tmp is written, during the roll and rename, or just after. A uniform random kill over the whole save would almost never hit the file step (most of a save is the capture; 0 of 50 did in a first run), so the drill aims at it.
- Staged kills (`--stage=`): the writer does one save with the same real calls in the same order and kills itself at tmp_half, tmp_done, after_roll, after_rename.

## Results
| Arm | Kills | Game loads a good save | Torn save accepted |
|---|---|---|---|
| ON (tmp + rename) | 50 (22 with the tmp half/fully written, 28 just after) | **50/50** (save.json) | 0 |
| RED --control=inplace (SaveFile.control_write_in_place) | 50 | 28/50; **22/50 "not a save file"**, no copy to fall back to | 0 |
| stage tmp_half / tmp_done | 1 each | yes (old save.json, tmp left) | 0 |
| stage after_roll | 1 | **NO: "No save yet"**. save.1.json is good (best=save.1.json) | 0 |
| stage after_rename | 1 | yes | 0 |

## The gap (after_roll)
write_bytes() renames save.json to save.1.json (in _roll) and only then renames save.json.tmp to save.json. A kill between those two renames leaves no save.json. The window is two renames (microseconds; 0 of 50 random kills hit it), but a power cut or crash there makes the LOAD row say "No save yet". The save is not lost: save.1.json and the complete save.json.tmp are both there.
Smallest fix (not made; it changes a locked X16 file, so it is Claude1's call): in load_save / load_row_text, when save.json is missing and save.1.json exists, offer save.1.json ("the last save was cut off; loading the one before"). Behind a switch, with this drill's after_roll stage as the gauge and the current code as its red.
Not covered: power loss (no fsync; the OS cache can lose the tmp bytes). Windows: DirAccess.rename_absolute onto an existing name was not checked here; the roll frees the name first, so the order matters the same way.

## Run (Linux)
`GODOT=<godot> K6_MAX_MS=12 python3 tests/v70savedrill/run_drill.py on 50` ; red: add `--control=inplace`.
Staged: `godot --headless --path . --script res://tests/v70savedrill/savedrill.gd -- --mode=writer --dir=user://k6s --stage=after_roll`, then `--mode=check --dir=user://k6s`.
Files: K6_savedrill_tests.diff (test-only, 2 new files), logs/.
