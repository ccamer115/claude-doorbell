## PC_BATCH 2026-12-08e oldmodel: copy the 2 NEW files of ..\tree into the tree (Claude2 L0, 8 Dec 2026). Fiction: a video game.
## A file already there and the same = SAME; already there and different = REFUSED (nothing copied, exit 1); else NEW. Nothing is deleted.
param([Parameter(Mandatory=$true)][string]$Tree)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path (Join-Path $Tree 'project.godot'))) { "COPY_O: REFUSED: no project.godot in $Tree"; exit 2 }
$pkg = (Resolve-Path (Join-Path $PSScriptRoot '..\tree')).Path
$todo = @(); $bad = 0
foreach ($f in Get-ChildItem $pkg -Recurse -File) {
  $rel = $f.FullName.Substring($pkg.Length + 1); $t = Join-Path $Tree $rel
  if (Test-Path $t) {
    if ((Get-FileHash $t -Algorithm SHA256).Hash -eq (Get-FileHash $f.FullName -Algorithm SHA256).Hash) { "SAME     $rel" } else { "REFUSED  $rel (exists and differs)"; $bad++ }
  } else { "NEW      $rel"; $todo += ,@($f.FullName, $t) }
}
if ($bad) { "COPY_O: REFUSED ($bad); nothing copied"; exit 1 }
foreach ($x in $todo) { New-Item -ItemType Directory -Force (Split-Path $x[1]) | Out-Null; Copy-Item $x[0] $x[1] }
"COPY_O: $($todo.Count) new, nothing replaced"
