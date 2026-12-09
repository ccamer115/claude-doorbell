## MOTH_V68 preflight (Claude2, 9 Dec 2026). Read only. Fiction: a video game.
## 1) the package's tree files vs TREE: SAME / DIFF / MISSING (DIFF or MISSING before APPLY_MOTH.md step 1, SAME after)
## 2) the 4 changed game files: MASTER (the MOTH_IN copy they were made from: not applied yet) / MOTH (applied) / OTHER (someone changed it: stop, ask)
## 3) NEED: game files the rows use
param([Parameter(Mandatory=$true)][string]$Tree)
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$pkg = Join-Path $root 'tree'; $pb = Join-Path $root 'putback'
$out = Join-Path $root 'logs'; New-Item -ItemType Directory -Force $out | Out-Null
## MOTH_V68b (Claude1 9 Dec): the old helper was named H, but PowerShell's built-in alias h (Get-History) wins over a function, so every hash call
## ran Get-History with a path (type-conversion error, 0 MASTER). Renamed; -LiteralPath so [ ] in paths are not wildcards.
function Get-Sha256Lc([string]$p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash.ToLower() }
$rows = foreach ($f in Get-ChildItem $pkg -Recurse -File) {
  $rel = $f.FullName.Substring($pkg.Length + 1); $t = Join-Path $Tree $rel
  $st = if (-not (Test-Path -LiteralPath $t)) { 'MISSING' } elseif ((Get-Sha256Lc $t) -eq (Get-Sha256Lc $f.FullName)) { 'SAME' } else { 'DIFF' }
  '{0,-8} {1}' -f $st, ($rel -replace '\\', '/')
}
foreach ($f in Get-ChildItem $pb -Recurse -File) {
  $rel = $f.FullName.Substring($pb.Length + 1); $t = Join-Path $Tree $rel; $m = Join-Path $pkg $rel
  $st = if (-not (Test-Path -LiteralPath $t)) { 'MISSING' } else { $h = Get-Sha256Lc $t; if ($h -eq (Get-Sha256Lc $f.FullName)) { 'MASTER (not applied)' } elseif ($h -eq (Get-Sha256Lc $m)) { 'MOTH (applied)' } else { 'OTHER (changed since MOTH_IN: stop, ask)' } }
  $rows += ('STATE {0} {1}' -f ($rel -replace '\\', '/'), $st)
}
$need = @('fps/v68/nohandover/nohandover.gd', 'fps/v65/dropmode/loader.gd', 'fps/v67/flightctl', 'fps/v66/names/names.gd', 'fps/v66/names/names_translation.gd',
  'fps/actors/dropship/controller.gd', 'fps/systems/demo.gd', 'fps/scenes/main.tscn', 'sim/v66/desert/terrain.gd', 'tests/v66common/unpause_v66.gd',
  'tests/v68jetstall/gauge_dive.gd', 'data/ui/tests_menu_v59.json')
$rows += foreach ($n in $need) { '{0,-12} {1}' -f ($(if (Test-Path (Join-Path $Tree $n)) { 'NEED ok' } else { 'NEED MISSING' })), $n }
$rows | Set-Content (Join-Path $out 'preflight.txt'); $rows
'PREFLIGHT: {0} SAME, {1} DIFF, {2} MISSING; game files MASTER {3}, MOTH {4}, OTHER {5}; needed files missing: {6}' -f @($rows | ? { $_ -like 'SAME*' }).Count, @($rows | ? { $_ -like 'DIFF*' }).Count, @($rows | ? { $_ -like 'MISSING*' }).Count, @($rows | ? { $_ -like 'STATE*MASTER*' }).Count, @($rows | ? { $_ -like 'STATE*MOTH (*' }).Count, @($rows | ? { $_ -like 'STATE*OTHER*' }).Count, @($rows | ? { $_ -like 'NEED MISSING*' }).Count
