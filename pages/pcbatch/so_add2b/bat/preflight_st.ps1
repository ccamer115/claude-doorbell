## SHELLOPEN_V68 ADD2b preflight (Claude2, 9 Dec 2026). Read only. Fiction: a video game.
## 1) each file in ..\tree against the same game path in TREE: SAME / DIFF / MISSING (copy MISSING and DIFF in, see APPLY_ST_ADD2b.md)
## 2) NEED: files the rows use that earlier packages put in the tree (E2 bare stand-in, aboard.gd, the E2 collision file, ADD6's E2 probe): present / MISSING
## 3) COLLISION: the E2 collision file's sha256 (the cuts were made from 69eb44ca; another file = the guard refuses, nothing changes)
param([Parameter(Mandatory=$true)][string]$Tree)
$pkg = (Resolve-Path (Join-Path $PSScriptRoot '..\tree')).Path
$out = Join-Path $PSScriptRoot '..\logs'; New-Item -ItemType Directory -Force $out | Out-Null
$rows = foreach ($f in Get-ChildItem $pkg -Recurse -File) {
  $rel = $f.FullName.Substring($pkg.Length + 1); $t = Join-Path $Tree $rel
  $st = if (-not (Test-Path $t)) { 'MISSING' } elseif ((Get-FileHash $t -Algorithm SHA256).Hash -eq (Get-FileHash $f.FullName -Algorithm SHA256).Hash) { 'SAME' } else { 'DIFF' }
  '{0,-8} {1}' -f $st, ($rel -replace '\\', '/')
}
$need = @('tests/v68/edgecaps/e2_bare_game.gd', 'tests/v68/edgecaps/e2_fakecraft.gd', 'tests/v68/edgecaps/ptick.gd', 'tests/v68/edgecaps/probe_e2_68.gd',
  'assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json', 'fps/v66/craftw1/loader.gd', 'fps/v66/craftw1/aboard.gd', 'fps/merge02/director.gd',
  'fps/weapons/rifle.gd', 'fps/v58/vehfix_v58.gd', 'tests/v66common/unpause_v66.gd', 'fps/v68/blastcover/blastcover.gd',
  'data/v68/shellopen/shellopen_v68.json', 'tests/v68/shellopen/so_truth_68.json', 'tests/v68/shellopen/so_plate_68.json', 'tests/v68/shellopen/so_regions_68.json', 'fps/v66/vulghost/vulengines.gd',
  'fps/merge021/host_shots.gd', 'fps/v58/arms_v58.gd', 'fps/v58/hog_v58.gd', 'fps/v58/vehicle_v58.gd', 'fps/v58/crew_v58.gd', 'fps/v66/hudc/hudc.gd', 'fps/v66/l2feel/craftguns.gd',
  'fps/systems/combat.gd', 'fps/v67/survival/baseguns.gd', 'fps/v66/crash/airdmg.gd')
$rows += foreach ($n in $need) { '{0,-8} {1}' -f ($(if (Test-Path (Join-Path $Tree $n)) { 'NEED ok' } else { 'NEED MISSING' })), $n }
$col = Join-Path $Tree 'assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json'
if (Test-Path $col) { $h = (Get-FileHash $col -Algorithm SHA256).Hash.ToLower(); $rows += ('COLLISION {0} {1}' -f $h.Substring(0, 8), $(if ($h.StartsWith('69eb44ca')) { 'ok (the file the cuts were made from)' } else { 'OTHER (the guard decides per part; REFUSE line in st11)' })) }
$rows | Set-Content (Join-Path $out 'preflight.txt'); $rows
'PREFLIGHT: {0} SAME, {1} DIFF, {2} MISSING; needed files missing: {3}' -f @($rows | ? { $_ -like 'SAME*' }).Count, @($rows | ? { $_ -like 'DIFF*' }).Count, @($rows | ? { $_ -like 'MISSING*' }).Count, @($rows | ? { $_ -like 'NEED MISSING*' }).Count
