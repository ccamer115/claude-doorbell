## BLASTCOVER_V68 preflight (Claude2, 9 Dec 2026). Read only. Fiction: a video game.
## 1) each file in ..\tree against the same game path in TREE: SAME / DIFF / MISSING (copy MISSING and DIFF in, see APPLY_BLASTCOVER.md)
## 2) NEED: files the rows use that earlier packages put in the tree (the E2 bare stand-in, the 4 splash files, the E2 collision file): present / MISSING
## 3) the 4 hook lines: hook_blastcover_v68.py --check (absent before bc01, present after)
param([Parameter(Mandatory=$true)][string]$Tree)
$pkg = (Resolve-Path (Join-Path $PSScriptRoot '..\tree')).Path
$out = Join-Path $PSScriptRoot '..\logs'; New-Item -ItemType Directory -Force $out | Out-Null
$rows = foreach ($f in Get-ChildItem $pkg -Recurse -File) {
  $rel = $f.FullName.Substring($pkg.Length + 1); $t = Join-Path $Tree $rel
  $st = if (-not (Test-Path $t)) { 'MISSING' } elseif ((Get-FileHash $t -Algorithm SHA256).Hash -eq (Get-FileHash $f.FullName -Algorithm SHA256).Hash) { 'SAME' } else { 'DIFF' }
  '{0,-8} {1}' -f $st, ($rel -replace '\\', '/')
}
$need = @('tests/v68/edgecaps/e2_bare_game.gd', 'tests/v68/edgecaps/e2_fakecraft.gd', 'tests/v68/edgecaps/ptick.gd', 'assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json',
  'fps/v66/craftw1/loader.gd', 'fps/v66/craftw1/aboard.gd', 'fps/systems/vitals.gd', 'fps/v67/survival/surv.gd', 'fps/v58/crew_v58.gd', 'fps/v58/foefire_v58.gd', 'fps/v58/vehdmg_v58.gd',
  'tests/v66common/unpause_v66.gd')
$rows += foreach ($n in $need) { '{0,-8} {1}' -f ($(if (Test-Path (Join-Path $Tree $n)) { 'NEED ok' } else { 'NEED MISSING' })), $n }
$rows | Set-Content (Join-Path $out 'preflight.txt'); $rows
'PREFLIGHT: {0} SAME, {1} DIFF, {2} MISSING; needed files missing: {3}' -f @($rows | ? { $_ -like 'SAME*' }).Count, @($rows | ? { $_ -like 'DIFF*' }).Count, @($rows | ? { $_ -like 'MISSING*' }).Count, @($rows | ? { $_ -like 'NEED MISSING*' }).Count
