## SHELLOPEN_V68 ADD3 DRAWBRIDGE preflight (Claude2, 9 Dec 2026). Read only. Fiction: a video game.
## 1) each file in ..\tree against the same game path in TREE: SAME / DIFF / MISSING (copy MISSING and DIFF in, see APPLY_DB_ADD3.md)
## 2) NEED: files the rows use that the tree already has (the D77 row, controller, model, ADD2b's files, the E2 bare stand-in): present / MISSING
## 3) COLLISION: the D77 collision file (the hull was cut against 2524f92a; another file = the guard refuses per part, REFUSE in BUILT)
## 4) MODEL: the D77 glb (the drawn hull came from 7fdb73af; Astra's 0f3f20c0 has the same 97,239 triangles at the same positions; other = send logs)
param([Parameter(Mandatory=$true)][string]$Tree)
$pkg = (Resolve-Path (Join-Path $PSScriptRoot '..\tree')).Path
$out = Join-Path $PSScriptRoot '..\logs'; New-Item -ItemType Directory -Force $out | Out-Null
$rows = foreach ($f in Get-ChildItem $pkg -Recurse -File) {
  $rel = $f.FullName.Substring($pkg.Length + 1); $t = Join-Path $Tree $rel
  $st = if (-not (Test-Path $t)) { 'MISSING' } elseif ((Get-FileHash $t -Algorithm SHA256).Hash -eq (Get-FileHash $f.FullName -Algorithm SHA256).Hash) { 'SAME' } else { 'DIFF' }
  '{0,-8} {1}' -f $st, ($rel -replace '\\', '/')
}
$need = @('fps/actors/dropship/controller.gd', 'fps/v66/crash/pelican77.gd', 'data/v66/crash/pelican77.json', 'fps/v66/vehsweep/clips.gd', 'fps/v66/vehsweep/loader.gd', 'assets/v66/crash/pelican77_fps.tscn', 'assets/v66/crash/pelican77-collision.json', 'assets/official/UNSC/craft/pelican_d77/air01_r4/D77_Pelican_AIR01_R4.glb', 'fps/v58/vehfix_v58.gd', 'fps/v68/shellopen/shellopen.gd', 'data/v68/shottri/shottri_v68.json', 'data/v68/shellopen/vulture_e2_open_v68.json', 'tests/v68/shellopen/so_shottri_68.json', 'tests/v68/shellopen/so_truth_68.json', 'tests/v68/shellopen/so_plate_68.json', 'tests/v68/shellopen/so_regions_68.json', 'tests/v68/edgecaps/e2_bare_game.gd', 'tests/v68/edgecaps/e2_fakecraft.gd', 'assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json', 'tests/v66common/unpause_v66.gd', 'client/v60/loadscreen/loadscreen.gd', 'data/ui/tests_menu_v59.json', 'fps/scenes/main.tscn')
$rows += foreach ($n in $need) { '{0,-8} {1}' -f ($(if (Test-Path (Join-Path $Tree $n)) { 'NEED ok' } else { 'NEED MISSING' })), $n }
$col = Join-Path $Tree 'assets/v66/crash/pelican77-collision.json'
if (Test-Path $col) { $h = (Get-FileHash $col -Algorithm SHA256).Hash.ToLower(); $rows += ('COLLISION {0} {1}' -f $h.Substring(0, 8), $(if ($h.StartsWith('2524f92a')) { 'ok (the file the hull was cut against)' } else { 'OTHER (the guard decides per part; REFUSE in db11 BUILT)' })) }
$glb = Join-Path $Tree 'assets/official/UNSC/craft/pelican_d77/air01_r4/D77_Pelican_AIR01_R4.glb'
if (Test-Path $glb) { $h = (Get-FileHash $glb -Algorithm SHA256).Hash.ToLower(); $rows += ('MODEL {0} {1}' -f $h.Substring(0, 8), $(if ($h.StartsWith('7fdb73af') -or $h.StartsWith('0f3f20c0')) { 'ok (the model the hull was drawn from, or the same geometry)' } else { 'OTHER (send logs: the drawn hull may not match this model)' })) }
$rows | Set-Content (Join-Path $out 'preflight_db.txt'); $rows
'PREFLIGHT: {0} SAME, {1} DIFF, {2} MISSING; needed files missing: {3}' -f @($rows | ? { $_ -like 'SAME*' }).Count, @($rows | ? { $_ -like 'DIFF*' }).Count, @($rows | ? { $_ -like 'MISSING*' }).Count, @($rows | ? { $_ -like 'NEED MISSING*' }).Count
