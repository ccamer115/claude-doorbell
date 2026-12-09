## MOTH_V68 red row mo12 (Claude2, 9 Dec 2026). Fiction: a video game. CHANGES the tree for one row only: data/v66/names/names_v1.json is set aside,
## the MOTH_IN master copy (putback\) goes in, the names probe runs (must FAIL: SPACE_BANSHEE leaks), then MOTH's file goes back and its sha is checked.
param([Parameter(Mandatory=$true)][string]$Tree, [Parameter(Mandatory=$true)][string]$Godot)
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$rel = 'data\v66\names\names_v1.json'; $t = Join-Path $Tree $rel; $m = Join-Path $root "putback\$rel"; $mine = Join-Path $root "tree\$rel"
$out = Join-Path $root 'logs'; New-Item -ItemType Directory -Force $out | Out-Null
## MOTH_V68b (Claude1 9 Dec): the old helper was named H, but PowerShell's built-in alias h (Get-History) wins over a function, so every hash call
## ran Get-History with a path (type-conversion error, 0 MASTER). Renamed; -LiteralPath so [ ] in paths are not wildcards.
function Get-Sha256Lc([string]$p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash.ToLower() }
if ((Get-Sha256Lc $t) -ne (Get-Sha256Lc $mine)) { "ROW mo12 NOT RUN: names_v1.json is not MOTH's (apply first)" | % { $_; $_ | Add-Content -Encoding utf8 (Join-Path $out 'batch_summary.txt') }; exit 2 }
if ($env:DRYRUN -eq '1') { "DRYRUN mo12: swap $rel <- putback, run the names probe, restore"; exit 0 }
Copy-Item -LiteralPath $t -Destination (Join-Path $out 'names_v1.json.moth_aside') -Force
Copy-Item -LiteralPath $m -Destination $t -Force
try {
  & (Join-Path $PSScriptRoot 'run_row.ps1') -Tree $Tree -Godot $Godot -Row mo12_names_red_putback -Script res://tests/v68moth/probe_moth_names.gd -Headless -Grep '^MOTHNAMES' -TimeoutS 400
} finally {
  Copy-Item -LiteralPath (Join-Path $out 'names_v1.json.moth_aside') -Destination $t -Force
  $r = if ((Get-Sha256Lc $t) -eq (Get-Sha256Lc $mine)) { 'RESTORED sha ok (MOTH names_v1.json back)' } else { 'RESTORE BAD: copy tree\data\v66\names\names_v1.json in by hand' }
  "ROW mo12 $r" | % { $_; $_ | Add-Content -Encoding utf8 (Join-Path $out 'batch_summary.txt') }
}
