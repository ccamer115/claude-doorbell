# CRV17B item 17: cut tooling, an --import check and build_sha.txt

Base: main 8d973774 plus the CRV17 stack. The diff only adds two new files (`git apply crv17b_17_precut.diff`), so it touches no game script and no F1-F4 file.

## Diagnosis
- The cut tool (`tools\buildloop\reach_build.py`) lives on the laptop. It is not in the tracked tree, so I could not patch it from here.
  This item ships a standalone step that the cut runs between `godot --headless --import` and `--export-release`.
- **The trap:** `tools/v58/req_pictures.gd` writes new or re-rendered PNGs and says "Run --import after it". If the export runs without
  that step, the pack ships either without the picture or with the old copy, and nothing complains.
  Godot records each import as `<file>.import` (dest_files) plus `.godot/imported/<name>-<hash>.md5` (source_md5). Those records are
  what this check reads.
- `build_sha.txt`: CRV17 item 14 reads `res://build_sha.txt` (after env `REACH_BUILD_SHA`). The `include_filter` in export_presets
  already ships `*.txt`, so a file written at the root goes into the pack.

## Tool: tools/v70/cut/precut.py
`python3 tools/v70/cut/precut.py --root <tree> [--sha <main sha>]`. Exit 0 means ready to export. Exit 1 means do not export.

The tool walks every importable source the way Godot sees the tree: `.gdignore` folders and `.godot` are skipped. Each source file must pass three checks:
1. It has a `.import` file.
2. Its dest_files exist.
3. Its `.md5` source_md5 equals the file's md5 now.

It reports what is wrong as NOIMPORTDIR, NOIMPORT, MISSING, STALE or NOSHA. Only on PASS does it write `build_sha.txt` (sha from --sha, else git HEAD).

**Switch:** on by default. `REACH_CRV17B_PRECUT=off` gives the old cut (no check, no file) and is also the red.

**PC/laptop step:** in reach_build.py, after `--import`, run `python tools/v70/cut/precut.py --root <cut tree> --sha <main sha>`, and stop the cut on exit 1.

## Gauge: tests/crv17b/g17_precut.py (exit 0 = PASS)
The gauge builds five tiny trees from a real imported PNG (`fps/assets/req/jackrabbit.png`):

| Tree | Expected result |
|---|---|
| good | PASS, and build_sha.txt is written |
| no .godot | FAIL |
| PNG changed after import | FAIL |
| new PNG never imported | FAIL |
| PNG under .gdignore | ignored |

Cloud results:
- **Patched:** PASS on 5/5 cases (`g17_on.log`).
- **Red `REACH_CRV17B_PRECUT=off`:** FAIL, because 4 of the 5 cases go wrong (`g17_red_off.log`).
- **Base (no tool):** FAIL.
- **Real tree after --import:** `PRECUT PASS sources=59`. The cloud tree has no art; the full laptop/PC tree will have thousands of sources.

## Not done
I could not edit reach_build.py itself, because it is laptop-only. The step above is the hook it needs. It has not been timed on a full tree: it md5s every source, which I expect to take seconds (not measured).
