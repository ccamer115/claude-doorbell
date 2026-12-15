# J7 HANDBACK: demo-only export preset, UK-DEMO upkeep row, STATE / TELEMETRY refresh, lists (CRV17C QUEUE_NEXT, cloud)

Fiction: a video game. Base: REVIEW_STACK v7b HEAD `b41d8750` (PC main 11273cdc + v6 + v7a + v7b). Commit `6b02d00f` in the cloud worktree (not pushed).
Diff: `J7_on_v7b.diff` (`git diff b41d8750 HEAD --binary`, 9 files, all mine; sha256 in STATUS.md). Nothing deleted (rule 14).

## Result
- **New export preset** `[preset.1]` "V70 Desert Firebase demo (Windows)", Windows Desktop, `runnable=false` (preset.0 stays the runnable one), file and
  product version `70.0.0.0`, description "V70 Desert Firebase demo", export path `../../../Friend Builds/ProjectReach_V70_DesertDemo/ProjectReach.exe`.
  `export_filter="resources"`, `export_files` = the 11 doors (6 autoloads, `client/app.tscn`, `fps/scenes/main.tscn`, 3 `bin/*.gdextension`),
  `include_filter` = 1425 globs (folder globs where a whole folder is needed), `exclude_filter` = tests/tools/docs/ci/logs, bats, md, py, pyc, sh, logs,
  stats.jsonl, claude_jobs.txt, the import logs, `.gitignore`, `*_bak`. **preset.0 is byte-identical** (the diff only appends).
- **How the include list was made (mechanical, `tools/v70/demopack/demopack.py`; `write .` regenerates the preset, `verify .` checks it):**
  CODE = static reach from the doors (res:// literals, preloads, class_name uses) plus every .gd/.gdshader under fps/ client/ sim/;
  RUN = every project file the engine opened in 4 cloud runs (`runtime_seen.txt`: survival host x2, a LAN joiner, the main menu with no args;
  strace, play_env.json env); WHOLE = wfx01/; DATA = data and art named by demo-lane scripts (fps/, sim/v66-v70) and by every json / scene
  reached, plus the folder of each seen file the lanes name. **Left out** (`docs/EXPORT_EXCLUDES.md`, one row per folder with the files that
  name it): 2143 files, 172.7 MB + 1147 binaries, all reached only through space-layer loaders that did not run in the demo
  (data/env03 and data/systems except the files the menu boot read, data/shields, assets/hulls, data/deaths, client/shields, dfx01, ...).
- **Size (measured on this tree; binary art is gitignored in the cloud, so it is counted, not weighed):**
  | preset | files | text/data measured | binaries (count) |
  |---|---|---|---|
  | preset.0 Windows Friend Build (old) | 14136 | 303.8 MB | 9406 |
  | preset.1 V70 Desert Firebase demo | 11636 | 128.7 MB | 8069 |
  | old minus demo | 2500 | 175.1 MB | 1337 |
  Cloud `--export-pack` (stand-in art from the ic2 tree, real heightmaps): demo pck **199.3 MB**, old pck **374.4 MB** (about -47 %). The PC
  number will differ by the 1337 binaries the demo leaves out (their size is unknown here).
- **Dry run:** export templates are missing in the cloud (`~/.local/share/godot/export_templates/` is empty), so no exe; `--export-pack` needs
  none and worked for both presets (rc 0). Then the packs were RUN with `--main-pack` (the exported game's way of loading): main menu 45 s:
  demo and old packs give the same 9 ERROR lines (the missing native .so only); survival host 150-170 s: **the same set of distinct ERROR /
  WARNING lines in the demo pack and the old pack** (156 distinct, all missing cloud art; ticks 9331 vs 8127); a LAN joiner on the demo pack
  was welcomed by a demo-pack host. `demopack.py verify .`: DEMOPACK PASS (0 needed files not packed, 0 dead globs).

## Gate lines
```
UPKEEP ROW UK-DEMO PASS preset.1 'V70 Desert Firebase demo (Windows)' v70.0.0.0, 1425 include globs, resources
UPKEEP PASS (0 fails)                                       # check . on this tree, rc 0
UPKEEP ROW UK-DEMO FAIL preset.1 file_version='58.0.0.0' (< 70); preset.1 product_version='58.0.0.0' (< 70); preset.1 file_description names V58
UPKEEP FAIL (1 fails)                                       # red control: this tree's presets with V58 metadata planted in preset.1, rc 1
UPKEEP ROW UK-DEMO FAIL no export preset named for the Desert Firebase demo
UPKEEP FAIL (1 fails)                                       # base b41d8750's export_presets.cfg, rc 1
UPKEEP SELFTEST red planted V58 metadata  -> UK-DEMO FAIL ... (< 70); ... names V58
UPKEEP SELFTEST red no include filter     -> UK-DEMO FAIL preset.1 has no include filter
UPKEEP SELFTEST red all_resources         -> UK-DEMO FAIL preset.1 export_filter=all_resources (packs every lane)
UPKEEP SELFTEST red no demo preset        -> UK-DEMO FAIL no export preset named for the Desert Firebase demo
UPKEEP SELFTEST PASS (old rows all FAIL: True, new rows all PASS: True, UK-DEMO reds all FAIL: True)
DEMOPACK PASS (0 needed-but-not-packed, 0 include globs that match nothing, 0 export_files not in the tree)
U5SCAN GREEN (0 problems); DEADCODE PASS; PERSPATH GREEN (0 personal paths)
```
UK-DEMO is red when: no preset named for the Desert Firebase demo; file or product version below 70; a V<70 label in its name, description,
product name or export path; an empty include filter; or `export_filter="all_resources"` (that last one is mine: with it the include filter means nothing).
The checklist row in `docs/v70_ship_checklist.md` now names the demo preset and adds `demopack.py verify .`.

## Docs
- `STATE.md`: a new V70 block on top (tree = 11273cdc + v7b, how to play: cut bats / LAN host + join / from source, export preset, switches and
  where PLAY_SAFE is, gates, docs map); every older block kept below as history.
- `docs/TELEMETRY.md`: a new top section, read from the code: heartbeat (recorder.gd), fps3drec, load ledger, ENet totals (counted in session.gd,
  printed only in the gauges' NETSTAT lines), the desfps overlay, memtrace. The V5-era register is kept below, marked history. Finding listed
  there, not changed: the heartbeat `build=` (and the LAN version check id) reads `58.0.0+V68-2026-12-10` from `data/v58/split.json`.
- No email addresses or personal paths in either (checked).

## Lists (no deletes)
- `PERSONAL_PATHS.tsv`: 1431 rows in 212 files (211 with the Windows profile path, user name written `<USER>`; 1 with a cloud `/home/claude`
  path in .gd code). 957 rows / 102 files are packed by the demo preset (1148 / 126 by the old one): mostly json provenance fields
  (`source`, `path`, `reference`, ...) and PROVENANCE.txt files under assets/. Columns: file:line, demo y/n, old y/n, kind, proposed fix, excerpt.
  Of the three named in the brief: `fps/data/slice.json:1` is packed by the demo; `data/deaths/stn01_cis_fx.json:820` and
  `client/fx/engines/fx05/unsc/bindings.json:145` are not (old preset: yes).
- `ROOT_DEBRIS.tsv`: 25 rows (24 debris candidates with a proposed move/delete and its reason, plus `maps/` marked keep: the game reads it).
- `PYC.tsv`: no .pyc or __pycache__ is tracked at b41d8750 or anywhere in this clone's history (33 commits): the finding did not reproduce here.
  `.gitignore` already had `__pycache__/`; `*.pyc` added. This job's own ignored cache `tools/v70/demopack/__pycache__/` is listed.

## Not done / caveats
- The trace covers the first ~2.5 min of a host and a joiner and the menu boot with stand-in art. Later waves, every vehicle, the end screen and
  the TESTS menu rows are covered only by the static rules (all fps/ scripts' data, wfx01 whole). The TESTS page's older space rows and START
  (the space game) will open and find no data: they are not the demo.
- `raw_bundle.pck` (raw-read art, `tools/friend/pack_raw.gd`) is built beside the export as before: not changed.
- The include list is long (1425 globs). It goes stale when a lane adds a data folder: `demopack.py verify .` turns red; `write .` refreshes.

## PC rows owed
1. Real export: in the Godot editor on the PC, Project > Export > "V70 Desert Firebase demo (Windows)" > Export Project (release), then build
   raw_bundle.pck as for a cut. Expected: export finishes with no missing-file errors; note the .pck size vs a preset.0 export of the same tree.
2. Play it: the cut's PLAY bat (survival, 10+ min into the later waves, drive / fly / gun at least one vehicle each), then SURVIVAL_HOST.bat +
   SURVIVAL_JOIN.bat on two PCs. Expected: no `Resource file not found` / `cannot open res://` lines in play_last.log or survival_*.log that a
   preset.0 export of the same tree does not also print (`grep -E "not found|cannot open" *.log`). Any new one: add its folder to the include
   filter (or rerun the trace with that path) and say which.
3. Double-click ProjectReach.exe with no bat (main menu): expected the menu opens as with preset.0; START / old TESTS rows are not demo paths.
