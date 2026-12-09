## SHELLOPEN_V68 ADD3 LICH preflight (Claude2, 9 Dec 2026). Read only. Fiction: a video game.
## 1) each file in ..\tree against the same game path in TREE: SAME / DIFF / MISSING (copy MISSING and DIFF in, see APPLY_LI_ADD3.md)
## 2) NEED: files the rows use that the tree already has (ADD3 DRAWBRIDGE's and ADD3 BOMBARD's, the craftw1 Lich package): present / MISSING
## 3) DRAWBRIDGE: shottri_node.gd (b1146d9d) and d77_fakecraft.gd (c00a8e50)
## 4) COLLISION 762952a1 / MODEL 2a380668: the files the Lich hull was cut against and drawn from
## 5) SETUP LINE: aboard.gd setup() calls shellopen.gd ensure(c) and shellopen.gd ensure() calls SHOTTRI.ensure(craft)
param([Parameter(Mandatory=$true)][string]$Tree)
$pkg = (Resolve-Path (Join-Path $PSScriptRoot '..\tree')).Path
$out = Join-Path $PSScriptRoot '..\logs'; New-Item -ItemType Directory -Force $out | Out-Null
$rows = @(foreach ($f in Get-ChildItem $pkg -Recurse -File) {
  $rel = $f.FullName.Substring($pkg.Length + 1); $t = Join-Path $Tree $rel
  $st = if (-not (Test-Path $t)) { 'MISSING' } elseif ((Get-FileHash $t -Algorithm SHA256).Hash -eq (Get-FileHash $f.FullName -Algorithm SHA256).Hash) { 'SAME' } else { 'DIFF' }
  '{0,-8} {1}' -f $st, ($rel -replace '\\', '/')
})
$need = @('fps/v68/shottri/shottri_node.gd', 'tests/v68/shottri/d77_fakecraft.gd', 'tests/v68/shottri/fire_desert_68.gd', 'tests/v68/shottri/d77_lines_68.json', 'tests/v68/shottri/w1_longsword_lines_68.json', 'data/v68/shottri/shottri_longsword_v68.json', 'data/v68/shottri/shottri_pelican_v68.json', 'fps/v68/shellopen/shellopen.gd', 'fps/v66/craftw1/aboard.gd', 'fps/v66/craftw1/loader.gd', 'fps/actors/dropship/controller.gd', 'fps/v58/vehfix_v58.gd', 'fps/data/tuning.json', 'assets/v66/craftw1/lich_fps.tscn', 'assets/v66/craftw1/lich-collision.json', 'assets/official/Covenant/craft/wave1_fable_2026-11-26/lich/Lich.glb', 'tests/v66common/unpause_v66.gd', 'client/v60/loadscreen/loadscreen.gd', 'data/ui/tests_menu_v59.json', 'fps/scenes/main.tscn')
$rows += foreach ($n in $need) { '{0,-8} {1}' -f ($(if (Test-Path (Join-Path $Tree $n)) { 'NEED ok' } else { 'NEED MISSING' })), $n }
$p = Join-Path $Tree 'fps/v68/shottri/shottri_node.gd'; if (Test-Path $p) { $h = (Get-FileHash $p -Algorithm SHA256).Hash.ToLower(); $rows += ('DRAWBRIDGE shottri_node.gd {0} {1}' -f $h.Substring(0, 8), $(if ($h.StartsWith('b1146d9d')) { 'ok (ADD3 DRAWBRIDGE)' } else { 'OTHER (apply ADD3 DRAWBRIDGE first)' })) } else { $rows += 'DRAWBRIDGE shottri_node.gd MISSING' }
$p = Join-Path $Tree 'tests/v68/shottri/d77_fakecraft.gd'; if (Test-Path $p) { $h = (Get-FileHash $p -Algorithm SHA256).Hash.ToLower(); $rows += ('DRAWBRIDGE d77_fakecraft.gd {0} {1}' -f $h.Substring(0, 8), $(if ($h.StartsWith('c00a8e50')) { 'ok (ADD3 DRAWBRIDGE)' } else { 'OTHER (apply ADD3 DRAWBRIDGE first)' })) } else { $rows += 'DRAWBRIDGE d77_fakecraft.gd MISSING' }
$p = Join-Path $Tree 'assets/v66/craftw1/lich-collision.json'; if (Test-Path $p) { $h = (Get-FileHash $p -Algorithm SHA256).Hash.ToLower(); $rows += ('COLLISION {0} {1}' -f $h.Substring(0, 8), $(if ($h.StartsWith('762952a1')) { 'ok (the file the hull was cut against)' } else { 'OTHER (the guard decides per part; REFUSE in li11 BUILT)' })) } else { $rows += 'COLLISION MISSING' }
$p = Join-Path $Tree 'assets/official/Covenant/craft/wave1_fable_2026-11-26/lich/Lich.glb'; if (Test-Path $p) { $h = (Get-FileHash $p -Algorithm SHA256).Hash.ToLower(); $rows += ('MODEL {0} {1}' -f $h.Substring(0, 8), $(if ($h.StartsWith('2a380668')) { 'ok (the model the hull was drawn from)' } else { 'OTHER (send logs: the drawn hull may not match this model)' })) } else { $rows += 'MODEL MISSING' }
$ab = Join-Path $Tree 'fps/v66/craftw1/aboard.gd'; $so = Join-Path $Tree 'fps/v68/shellopen/shellopen.gd'
$l1 = (Test-Path $ab) -and ((Get-Content -Raw $ab).Contains('load("res://fps/v68/shellopen/shellopen.gd").ensure(c)'))
$l2 = (Test-Path $so) -and ((Get-Content -Raw $so).Contains('SHOTTRI.ensure(craft)'))
$rows += ('SETUP LINE {0} (aboard.gd shellopen ensure line {1}, shellopen.gd SHOTTRI.ensure {2})' -f $(if ($l1 -and $l2) { 'ok' } else { 'MISSING (apply ADD2 and ADD2b first)' }), $l1, $l2)
$rows | Set-Content (Join-Path $out 'preflight_li.txt'); $rows
'PREFLIGHT: {0} SAME, {1} DIFF, {2} MISSING; needed files missing: {3}' -f @($rows | ? { $_ -like 'SAME*' }).Count, @($rows | ? { $_ -like 'DIFF*' }).Count, @($rows | ? { $_ -like 'MISSING*' }).Count, @($rows | ? { $_ -like 'NEED MISSING*' }).Count
