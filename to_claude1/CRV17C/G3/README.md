# CRV17C G3: files deleted in git stay inside the binary-patched pck (tooling only). Fiction: a video game.
Cloud, Godot 4.7.2 Linux. Nothing pushed. The game is not touched.
**Limit:** `tools/buildloop/manifests/G16.json` and the G16 pck are PC-only (not in git, sync or project files), so the cloud could not list or clean G16's 12 paths itself. What's here is the tool and the cut stage that clean them; the PC runs one command for G16 (below).

## Diagnosis
reach_build.py `cut` copies the base pck and runs `patchpck --overlay`. An overlay can add or replace files, but nothing can **remove** one. Every source file deleted in git since the base pck was exported stays in every later build (the review counts 12 at G16). The manifest has no key for deletions.

## Fix
- `pckstale.py` (new, next to reach_build.py): reads a Godot pck directory (format 2/3/4; 4.7.2 writes 4: `GDPC`, ver, 4.7.2, flags, file_base u64, dir_offset u64, entries at the END).
  - `list`
  - `check` (exit 1 = stale paths found)
  - `drop`: rewrites only the directory at the end, without the deleted paths and their export companions (`.remap`, `.import`, `.gdc`, `.uid`). It works in place in seconds even on 4 GB; the dropped bytes stay as dead space. Format 2 is refused.
  - The list comes from `--deleted FILE` or `--git REPO --since <base pck commit>` (`git diff --diff-filter=D`).
- `reach_build.py` (= A5's version + G3; diff `G3_reach_build_on_A5.diff`, apply after A5): new manifest keys `"deleted": [...]` and/or `"deleted_since": "<commit>"` + `"repo"`.
  - `cut` drops them from the NEW pck, re-checks, and records `stale.dropped` in BUILD_RESULT.json.
  - `"stale": "check"` makes it RED instead.
  - With no key it prints "stale files not checked", which is the old behaviour.

## Checks (measured)
- `reach_build.py selftest`: SELFTEST GREEN, with all of A5's reds plus 2 new rows:
  - **red** `stale check`: "2 file(s) deleted in git are still in the pck: fps/old/gone.gd, fps/old/gone.gd.uid".
  - **green** drop: the new pck keeps `fps/a.gd`, `keep.txt`; the base pck still has all 4. (`logs/selftest.log`)
- Real Godot round trip (`logs/godot_pck_roundtrip.log`):
  - A pck made by Godot's own PCKPacker: `check` RED (1 stale), then `drop`, then `check` GREEN.
  - Godot loads both packs (`load_resource_pack`): before, `gone.gd` is present; after, it is gone. The other files are byte-identical (5,000-byte bin sha 2a41b646 both).
  - Scripts: `pckpacker_make.gd`, `pckload_check.gd`.
- Not measured: an exported game pck (remapped `.gdc`/`.scn` names). The companion rules cover the 4.x export names, but run `check` on the real pck first.

## On the PC (G16 now)
1. `python -I tools\buildloop\pckstale.py check "<G16 build>\ProjectReach.pck" --git "<repo>" --since <commit the base pck was exported from>` shows the stale list (expect about 12).
2. Next cut: add `"deleted_since": "<that commit>", "repo": "<repo>"` to the manifest. `cut` drops them, and BUILD_RESULT.json `stages.cut.stale.dropped` lists them.
3. `project.godot` (the other half of the review line) still can't change through an overlay. That needs a full re-export; not done here.
