# R3_15 row 19: personal paths in the launchers (PERSPATH), for REVIEW_STACK v5
Base: e7219965 + REVIEW_STACK v3 (cloud tree /home/user/w/x4v3). Diff perspath_v70_on_e7219965_v3.diff (8 files), git apply --check CLEAN on a fresh e7219965+v3 export.

## What changed
- No user name left in any launcher or in any script a launcher starts. The Godot default now comes from the machine's own home:
  GDL="${USERPROFILE:-$HOME}" with backslashes turned to "/" + /Downloads/Godot_v4.7.2-stable_win64.exe. GODOT env still wins.
  On Costa's PC and laptop this resolves to exactly the same path as before (checked: C:/Users/costa/Downloads/...; PLAY_DRYRUN m02_play.sh 5 prints the same command).
  Files: tools/v38_godot.sh (the lock wrapper every gate uses), tools/v38_lockmodes.sh, tools/merge02/m02_play.sh + m02_net.sh (PLAY_V65_TWO_SEATS.bat chain), tools/m01_play.sh.
- tools/names_v1/run_names_probe.ps1: source = $PSScriptRoot\..\.., runs beside it; Godot = $env:GODOT or %USERPROFILE%\Downloads\...; laptop_health from $env:OneDrive (or %USERPROFILE%\OneDrive).
- tests/v67s4_beetlegun/run_bg.sh: install folder from REACH_INSTALL_DIR (required; stops with a message if unset).
- Root .bat launchers (PLAY_DESERT, PLAY_V65, PLAY_V65_TWO_SEATS, SURVIVAL_JOIN) were already clean (%~dp0, %USERPROFILE%, %OneDrive%, Program Files); not touched.

## Gate tools/v70/perspath/perspath.py (no runtime switch: tooling only, nothing to turn off in play)
Scans every tracked *.bat/*.cmd/*.ps1 and follows every .sh/.py/.ps1/.bat they name, any depth (15 files today); flags C:\Users\<name>, /c/Users/<name>, /Users/<name>, /home/<name> outside comments.
- GREEN after the fix: gate_green.txt (rc 0).
- Red 1, the tree before the fix: gate_red_before_fix.txt, RED 8 hits (rc 1).
- Red 2, --red: built-in fixture launcher with C:\Users\someone: RED 1 hit (rc 1), gate_red_fixture.txt.
Suggest adding it to the stack gate list: python3 tools/v70/perspath/perspath.py (and --red must exit 1).

## Not done / owed
- tools/v63_launchers.py (LAUNCHERS gauge) needs cmd.exe and _old_launchers: Windows-only, fails 6/6 in the cloud before and after this diff. PC row owed (expect unchanged: no .bat was edited).
- not_swept_dev_scripts.txt: dev/one-off scripts outside the launcher chain that still name the user folder (old lane tools, plots, copy scripts). Not launchers, so not swept tonight; the gate can widen to them later (--all) if Costa wants.
