# G22A row-scratch fixes: handoff (15 Dec 2026)
Thread "Make PC test rows write to their own folders". Opus 5.5.

## What changed (one env var, safe default, no other behaviour change)
`REACH_ROW_DIR` = the caller's per-row folder (G22_RUN should set it to `logs\G22_RUN\<stamp>\<Id>` before each row). Unset = a fresh per-run folder, never a shared spot.
| Row | File | Fix |
|---|---|---|
| A06 crashtrail | tests/v70crashtrail/run.sh | all output under REACH_ROW_DIR (else mktemp); APPDATA + XDG_DATA_HOME point Godot's user:// at `<dir>/userdata` for its children only (g_crashtrail wipes user://v70crashtrail and deletes user://logs/clean_exit.flag) |
| A11 gearspawn | tests/v70gearspawn/PC_ROW_GEARSPAWN.bat | logs to REACH_ROW_DIR, else `logs\gearspawn_row\<stamp>`; no logs in the tree root |
| A15 systick | tests/v70systick/systick_ab.sh | traces to REACH_ROW_DIR (else mktemp), not /tmp/systick_*.txt |
| A18/A19/A24 | tests/v63/aibudget/run.sh | keeps the caller's REACH_SETTINGS_DIR / REACH_SAVES_ROOT_V53; unset = logs/_settings, logs/_saves as before. A24 (C20_SOLDIERCAP_V2.ps1) goes through run.sh, so it's covered |
| A28 gemini 3+5 | kit K4\rows\PC_ROW_GEMINI_3_5.bat (kit, not tree) | logs to REACH_ROW_DIR, else `logs\gemini35_row\<stamp>` |

## Proof
tests/v70rowscratch/check.sh (stub Godot/tools in a throwaway tree copy; no real Godot). Seen red on the old scripts, green after. Cloud: A06, A15, A18 red 4/5 -> green 5/5. Bat cases (A11, A28) need cmd.exe: PC run, see g22a_scratch\VERIFY_RESULT.md.

## Where
- Draft patches: claude-doorbell branch claude/project-thread-71e4dp, g22a_scratch/patches/ (drafted on blobs rebuilt from the doorbell diffs).
- PC-verified patches on b7a3f0e2: OneDrive\Project Reach\g22a_scratch\patches_final\ + kit_patched\.
- Landing: PC queue thread. Runner one-liner to add in G22_RUN.ps1 per row: `$env:REACH_ROW_DIR = Join-Path $Out $r.Id` (mkdir first), plus per-row REACH_SETTINGS_DIR / REACH_SAVES_ROOT_V53 for A18/A19/A24.
