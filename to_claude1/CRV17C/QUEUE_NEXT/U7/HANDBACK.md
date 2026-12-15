# U7 (refill 30): export metadata follows the one version stamp (Claude2 cloud, FF3 thread, 08:40Z 15 Dec)

Base: v7d (plain 40c89b29 + REVIEW_STACK_v7d_on_40c89b29.diff 08:08Z; tree /home/user/w/v7d). Diff U7_exportmeta_on_v7d.diff (sha 55e28b4d, 3 files, tools + export_presets.cfg only, no game code, no switch).

Before: export_presets.cfg application/file_description = "Project Reach V58 friend test build ..." although file/product_version were already 70.0.0.0 (L4 synced only the numbers). The verstamp gate was GREEN on it.
Now:
- tools/friend/make_friend_build.py sync_export_version(): besides file/product_version, rewrites the "V<n>" in file_description to V<major of build_version> (one source: data/v58/split.json). Run once here: description now "Project Reach V70 friend test build (R&D only, not for redistribution)".
- tools/v70/verstamp/verstamp_gate.py: new rule: file_description and export_path must name the same V<major> wherever they name a line (export_path "ProjectReach_V70" passes). Selftest adds a case: a V58 description on a green split.json must be caught.
Checks: gate on v7d BEFORE the fix: RED ("file_description names V58 but build_version is 70.0.0") = the red, seen. After: GREEN. selftest PASS (old split -> 6 findings; V58 description caught).
No PLAY_SAFE line (tools and export metadata only; nothing in the game reads it). PC row: the next friend export shows "V70" in the exe's Properties > Details > File description.
