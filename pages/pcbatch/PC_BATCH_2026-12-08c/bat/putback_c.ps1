## PC_BATCH 2026-12-08c put-back (Claude2 L0). Fiction: a video game. Copies ..\putback\<Stamp>\ files back over TREE.
## Files the install added as NEW are listed only (delete them by hand if you want them gone; this script deletes nothing).
param([Parameter(Mandatory=$true)][string]$Tree, [Parameter(Mandatory=$true)][string]$Stamp)
$pb = Join-Path $PSScriptRoot "..\putback\$Stamp"
if (-not (Test-Path (Join-Path $pb 'PUTBACK.txt'))) { "PUTBACK_C: REFUSED: no $pb\PUTBACK.txt"; exit 2 }
foreach ($l in Get-Content (Join-Path $pb 'PUTBACK.txt')) {
  if ($l -like 'REPLACED *') { $rel = $l.Substring(9); Copy-Item (Join-Path $pb $rel) (Join-Path $Tree $rel) -Force; "RESTORED $rel" }
  elseif ($l -like 'NEW *') { "ADDED BY 08c (left in place) $($l.Substring(4))" }
}
"PUTBACK_C: done"
