## PC_BATCH 2026-12-08b install (Claude2 L0, 8 Dec 2026). Fiction: a video game. Put-back safe:
## 1. every file in ..\tree that already exists in TREE is first copied to ..\putback\<UTC>\<game path> (nothing is deleted);
## 2. then the package file is copied in; a file is written only when its sha256 differs; ..\putback\<UTC>\PUTBACK.txt lists what to restore.
## -DryRun prints what it would do and writes nothing. Put-back: putback_b.ps1 -Stamp <UTC> copies the saved files back (new files are listed, not deleted).
param([Parameter(Mandatory=$true)][string]$Tree, [switch]$DryRun)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path (Join-Path $Tree 'project.godot'))) { "INSTALL_B: REFUSED: no project.godot in $Tree"; exit 2 }
$pkg = (Resolve-Path (Join-Path $PSScriptRoot '..\tree')).Path
$stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ')
$pb = Join-Path $PSScriptRoot "..\putback\$stamp"
$list = @(); $n = @{ new = 0; replaced = 0; same = 0 }
foreach ($f in Get-ChildItem $pkg -Recurse -File) {
  $rel = $f.FullName.Substring($pkg.Length + 1); $t = Join-Path $Tree $rel
  if (Test-Path $t) {
    if ((Get-FileHash $t -Algorithm SHA256).Hash -eq (Get-FileHash $f.FullName -Algorithm SHA256).Hash) { $n.same++; "SAME     $rel"; continue }
    $n.replaced++; "REPLACE  $rel"; $list += "REPLACED $rel"
    if (-not $DryRun) { $b = Join-Path $pb $rel; New-Item -ItemType Directory -Force (Split-Path $b) | Out-Null; Copy-Item $t $b -Force }
  } else { $n.new++; "NEW      $rel"; $list += "NEW $rel" }
  if (-not $DryRun) { New-Item -ItemType Directory -Force (Split-Path $t) | Out-Null; Copy-Item $f.FullName $t -Force }
}
if (-not $DryRun -and $list.Count -gt 0) { New-Item -ItemType Directory -Force $pb | Out-Null; $list | Set-Content (Join-Path $pb 'PUTBACK.txt') -Encoding utf8 }
'INSTALL_B: {0}{1} new, {2} replaced (saved under putback\{3}), {4} same' -f $(if ($DryRun) { 'DRYRUN ' } else { '' }), $n.new, $n.replaced, $stamp, $n.same
