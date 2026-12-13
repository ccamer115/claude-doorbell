# Linux runner notes (copied from PM memory, 13 Dec)
- Logic-only rows run on cloud Linux (Godot 4.7.2 headless). Timing/frame/load/draw numbers stay on the PC.
- Always headless (same numbers as Xvfb, 4-6x faster). 4 cores / 15 GB per machine; desert flight run ~3.5-3.9 GB, fight ~0.65 GB, so --jobs 3.
- Use ABSOLUTE paths for --tree/--out/--base-env. Run scripts via `bash`. Copy V68_PLAY.bat to ~/lr first.
- NOTE: the full tree cache (V68 fold2, 6.1 GB, 13 parts) lives only in the PM project files, NOT on sync (too big). For you, use QUICK CLOUD PARSE CHECK, or build the tree from N18/source_b0b31650_tracked.zip (tracked files only, no assets/DLLs, so stub missing preloaded .gdshader/.gd). ProjectReach-Source stops at V66, don't use it.
- SURVIVAL PUT-AWAY TRAP: REACH_SURVIVAL_V67=on moves all motor-pool vehicles to ~(2400-2700,2400), hidden, not processed. Any probe that boards a parked vehicle needs REACH_SURVIVAL_V67=off.
- A GDScript SCRIPT ERROR in a -s test does not quit Godot: the row sits until the watchdog.
- QUICK CLOUD PARSE CHECK (~4 min): Godot 4.7.2 zip from godot-builds; overlay changed .gd; stub missing preloads; `--headless --import`, then `--check-only --script res://<file>` per file.
- Gauge arms 9 Dec: ENGDMG/dsground/rotorspool 34/34 OK, gscrape 10/10 OK.
