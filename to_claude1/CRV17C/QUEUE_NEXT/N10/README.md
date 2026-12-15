# N10 (N2 list / refill 25 O1): savehard_v70 ON. Fiction: a video game.
Diff: savehard_N10_on_v7b_L4.diff on v7b + K3 + L4 (93cf0041), 12 files. PLAY_SAFE: set "REACH_SAVEHARD_V70=off" (after VERSTAMP).
(Built by the memory-cap thread; it claimed N10 at 05:51Z before refill 25 batched the list. O1's owner can skip N10.)

What (F85): fps/v70/savehard/savehard.gd
- .tmp fallback: a settings .cfg whose main file is missing or unreadable loads from "<path>.tmp" (safe_cfg writes tmp then renames; Godot's
  Windows rename deletes the target first, so a kill there leaves only the .tmp). Used by demo.load_settings, client/hud/settings.gd, settingsmerge.base.
- Typed loads in demo.load_settings: sensitivity number clamped 0.00005-0.05 (slider 0.0005-0.005), invert bools, effects detail 0-3, volumes only
  String->number, clamped 0-1. A garbage value keeps the default.
- Volume sliders: one save 0.5 s after the last move (was a full file rewrite per slider step); a waiting save is written on window close / exit.
- Return codes logged + counted: fps_settings save, client settings saves, heldtoken token write.
- Survival hit-box cache (ship_pilot COL_PATH) and the navbake .bin: tmp + rename. cfg11 always uses safe_cfg while savehard is on.
Not done (listed): settingsmerge still treats a damaged main file with no .tmp as empty (as before); sim/save/save_file.gd roll-before-rename untouched (game saves, not settings).

Checks (cloud): gauge tests/v70savehard/g_savehard.gd PASS 6/6 (TMP, REAL = the real client settings reader, TYPE, DEBOUNCE 50 moves -> 1 write,
SAFEW kill mid-write keeps the old file, ERRLOG); red `-- off` FAIL 6 (50 writes, torn file, 'abc' sensitivity...). Goldens 6/6 identical.
Gates: swreg, playsafe (258), v70hdr, warnscan, dupkeys, growscan, deadfiles, swcopy, godhook GREEN.
PC row: move a volume slider for 2 s in the Esc menu, quit at once: fps_settings.cfg holds the new volume (flush on close).
