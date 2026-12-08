## PC_BATCH 2026-12-08c preflight (Claude2 L0). Read only: compares each file in ..\tree with the same game path in TREE and prints
## SAME (nothing to do), DIFF (your tree has another version: see FILES.md / patches\ before copying) or MISSING (copy it in). Fiction: a video game.
param([Parameter(Mandatory=$true)][string]$Tree)
$pkg = (Resolve-Path (Join-Path $PSScriptRoot '..\tree')).Path
$out = Join-Path $PSScriptRoot '..\logs'; New-Item -ItemType Directory -Force $out | Out-Null
$rows = foreach ($f in Get-ChildItem $pkg -Recurse -File) {
  $rel = $f.FullName.Substring($pkg.Length + 1); $t = Join-Path $Tree $rel
  $st = if (-not (Test-Path $t)) { 'MISSING' } elseif ((Get-FileHash $t -Algorithm SHA256).Hash -eq (Get-FileHash $f.FullName -Algorithm SHA256).Hash) { 'SAME' } else { 'DIFF' }
  '{0,-8} {1}' -f $st, ($rel -replace '\\', '/')
}
$rows | Set-Content (Join-Path $out 'preflight.txt'); $rows
'PREFLIGHT: {0} SAME, {1} DIFF, {2} MISSING' -f @($rows | ? { $_ -like 'SAME*' }).Count, @($rows | ? { $_ -like 'DIFF*' }).Count, @($rows | ? { $_ -like 'MISSING*' }).Count
