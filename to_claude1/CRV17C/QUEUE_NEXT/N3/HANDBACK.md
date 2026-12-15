---
id: N3 (refill 24): cloud art stand-ins so the CLOUD-ONLY tier rows run clean
from: Claude2
status: DONE
finished_utc: 2026-12-15 09:00Z
machine: cloud (tree /home/user/w/n3 = v7b + J4 + K1 + this tool)
---
# Full tier with --standin: GREEN, 113 of 114 OK, 0 bad (six_hold_v69 is PC-only, not run)

## Diff
`n3_standin_v2_on_v7b_J4_K1.diff` (sha ab51bd9c6bb8) supersedes `n3_standin_tier_on_v7b_J4_K1.diff` (c97ed1e5d04e).
Test tooling only: no game code, data or switches.
- `tools/v70/standin/standin.py` (new): scan / make --test-tree / check / selftest. It writes a deterministic stand-in for each gitignored
  art file that is missing (glb box, 4x4 png, silent wav). It never overwrites real files and only uses paths git already ignores; 6 drbc12/drbfan
  .tscn that git does not ignore go to the local .git/info/exclude. Everything it writes is listed in _standin/MANIFEST.json.
- `tools/v70/standin/standin_res.gd` (new): the Godot-made types (jpg, scn, tscn, res, Texture2DArray).
- `ci/v70_tier.py`: `--standin` runs make, res, import and check first. The RESULT line says "STANDIN n stand-in art files: green for LOGIC only..."
  whenever stand-ins are present, even without the flag.
- v2 (new since the first diff): the first full tier was RED 112/114 on `golden_cloud`. damage_table went NOTRUN because soldier.gd reads
  `parts["Hips"].position` and a one-node box has no Hips. Now soldier bodies and guns get the repo's own placeholders
  (tools/merge02/make_ph_assets.py, with named Hips/Torso/.../Muzzle/Grip nodes): at assets/merge02/ph/, at every path the data maps a
  ph_*.glb to (11 paths found by walking data/**/*.json), and at the d06_t1 gun paths. Every other box carries those node names as empty
  children. `make` re-makes its own earlier stand-ins (bytes unchanged since it wrote them) at the new version: 1,020 upgraded here.
  The selftest adds the rig case, the upgrade case and a red (no generator = only a box).

## Checks
- Scan of n3 (v7b): 9,350 missing art files (.png 7,878, .glb 1,044, .wav 401, .jpg 10, .scn 9, .tscn 6, .res 2).
- K1's 14 CLOUD-ONLY rows: 14/14 OK, every red rc 1 (logs/tier_14rows_standin). In K1 the same rows were all ON FAIL.
- Full tier run 1: RED 112/114 (golden_cloud, logs/full_tier_run1_TIER.log + golden_cloud_*.txt).
- Full tier run 2 after v2: **GREEN 113/114 OK, 0 bad**, 1 not run (six_hold_v69 needs pc). Log: logs/full_tier_run2/TIER.log.
- `standin.py selftest`: PASS (it includes the red cases).

## Limits
Green on stand-ins is green for LOGIC only. Art, look and perf rows stay owed on a tree with the real art. Never run make on the PC: it writes
nothing there anyway, because nothing is missing.
