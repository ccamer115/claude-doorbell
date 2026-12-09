## BLASTCOVER_V68 ADD1 preflight (Claude2, 9 Dec 2026). Read only. Fiction: a video game.
## 1) ADD1's 2 tree files vs TREE: SAME / DIFF / MISSING (DIFF before APPLY_BC_ADD1.md step 1, SAME after)
## 2) NEED: files the rows use that earlier packages put in the tree (BLASTCOVER_V68's lab files, SHELLOPEN_V68 + ADD1, the E2 stand-in, ADD7's E2 probe)
## 3) SHA: the shellopen files ADD1 was measured with (SHELLOPEN_V68_ADD1): ok / OTHER
param([Parameter(Mandatory=$true)][string]$Tree)
$pkg = (Resolve-Path (Join-Path $PSScriptRoot '..\tree')).Path
$out = Join-Path $PSScriptRoot '..\logs'; New-Item -ItemType Directory -Force $out | Out-Null
$rows = foreach ($f in Get-ChildItem $pkg -Recurse -File) {
  $rel = $f.FullName.Substring($pkg.Length + 1); $t = Join-Path $Tree $rel
  $st = if (-not (Test-Path $t)) { 'MISSING' } elseif ((Get-FileHash $t -Algorithm SHA256).Hash -eq (Get-FileHash $f.FullName -Algorithm SHA256).Hash) { 'SAME' } else { 'DIFF' }
  '{0,-8} {1}' -f $st, ($rel -replace '\\', '/')
}
$need = @('data/v68/blastcover/blastcover_v68.json', 'tests/v68/blastcover/bc_game.gd', 'tests/v68/blastcover/bc_dir.gd',
  'fps/v68/shellopen/shellopen.gd', 'data/v68/shellopen/shellopen_v68.json', 'data/v68/shellopen/vulture_e2_open_v68.json',
  'tests/v68/edgecaps/e2_bare_game.gd', 'tests/v68/edgecaps/e2_fakecraft.gd', 'tests/v68/edgecaps/ptick.gd', 'tests/v68/edgecaps/probe_e2_68.gd',
  'assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json', 'fps/v66/craftw1/loader.gd', 'fps/v66/craftw1/aboard.gd', 'fps/systems/vitals.gd',
  'fps/v67/survival/surv.gd', 'fps/v58/crew_v58.gd', 'fps/v58/foefire_v58.gd', 'fps/v58/vehdmg_v58.gd', 'tests/v66common/unpause_v66.gd')
$rows += foreach ($n in $need) { '{0,-8} {1}' -f ($(if (Test-Path (Join-Path $Tree $n)) { 'NEED ok' } else { 'NEED MISSING' })), $n }
$want = @{ 'fps/v68/shellopen/shellopen.gd' = '42b44d48'; 'data/v68/shellopen/vulture_e2_open_v68.json' = '7b4489aa' }
foreach ($k in $want.Keys) { $p = Join-Path $Tree $k; if (Test-Path $p) { $h = (Get-FileHash $p -Algorithm SHA256).Hash.ToLower().Substring(0, 8)
  $rows += ('SHA {0} {1} {2}' -f $h, $k, $(if ($h -eq $want[$k]) { 'ok (SHELLOPEN_V68_ADD1, as measured)' } else { 'OTHER (apply SHELLOPEN_V68_ADD1 first)' })) } }
$rows | Set-Content (Join-Path $out 'preflight.txt'); $rows
'PREFLIGHT: {0} SAME, {1} DIFF, {2} MISSING; needed files missing: {3}; shellopen sha other: {4}' -f @($rows | ? { $_ -like 'SAME*' }).Count, @($rows | ? { $_ -like 'DIFF*' }).Count, @($rows | ? { $_ -like 'MISSING*' }).Count, @($rows | ? { $_ -like 'NEED MISSING*' }).Count, @($rows | ? { $_ -like 'SHA*OTHER*' }).Count
