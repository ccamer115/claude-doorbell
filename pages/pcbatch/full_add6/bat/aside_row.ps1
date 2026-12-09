## ADD6 (Claude2 EDGECAPS_V68 FULL ADDENDUM 6) proof-row wrapper for row 34p (Claude1 review 6252419325). Fiction: a video game. Test runs only.
## It moves ONE tree file aside for ONE row (-Aside, a tree-relative path, renamed to <file>.aside_<Row>), runs run_row.ps1 with every other
## argument, and puts the file back in a finally block (also when the row's Godot is stopped on timeout or the runner exits early), then
## checks the file's SHA-256 against -Sha and writes the result to batch_summary.txt. It refuses to start when <file>.aside_<Row> already
## exists (an earlier run that did not get to its finally: move that file back by hand first) or when the file is not the expected one.
param(
  [Parameter(Mandatory=$true)][string]$Tree,
  [Parameter(Mandatory=$true)][string]$Godot,
  [Parameter(Mandatory=$true)][string]$Row,
  [string]$Script = '',
  [string]$Scene = '',
  [string]$MenuRow = '',
  [string]$Env = '',
  [string]$UserArgs = '',
  [switch]$Headless,
  [switch]$Windowed,
  [string]$Outputs = '',
  [string]$Grep = 'VERDICT|PASS|FAIL',
  [int]$TimeoutS = 900,
  [switch]$DryRun,
  [string]$Extra = '',
  [Parameter(Mandatory=$true)][string]$Aside,    # e.g. data\v68\edgecaps\vulture_v68.json
  [Parameter(Mandatory=$true)][string]$Sha       # its expected SHA-256 (hex)
)
$out = Join-Path $PSScriptRoot "..\logs"; New-Item -ItemType Directory -Force $out | Out-Null; $out = (Resolve-Path $out).Path
$sum = Join-Path $out 'batch_summary.txt'
$f = Join-Path $Tree $Aside; $a = "$f.aside_$Row"
if (Test-Path -LiteralPath $a) { "ROW $Row NOT RUN: $a exists (an earlier run did not put it back): move it back to $f by hand first" | % { $_; $_ | Add-Content -Encoding utf8 $sum }; exit 6 }
if (-not (Test-Path -LiteralPath $f -PathType Leaf)) { "ROW $Row NOT RUN: no $f" | % { $_; $_ | Add-Content -Encoding utf8 $sum }; exit 6 }
if ((Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash -ne $Sha.ToUpper()) { "ROW $Row NOT RUN: $f is not the expected file (SHA-256 differs from $Sha)" | % { $_; $_ | Add-Content -Encoding utf8 $sum }; exit 6 }
$p = @{}
foreach ($k in $PSBoundParameters.Keys) { if ($k -ne 'Aside' -and $k -ne 'Sha') { $p[$k] = $PSBoundParameters[$k] } }
if ($DryRun -or $env:DRYRUN -eq '1') { "DRYRUN $Row :: would move $f aside to $a for the row, then put it back"; & (Join-Path $PSScriptRoot 'run_row.ps1') @p; exit 0 }
Move-Item -LiteralPath $f -Destination $a
try { & (Join-Path $PSScriptRoot 'run_row.ps1') @p }
finally {
  Move-Item -LiteralPath $a -Destination $f -Force
  $ok = (Test-Path -LiteralPath $f -PathType Leaf) -and ((Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash -eq $Sha.ToUpper())
  "ROW $Row aside: $Aside put back, SHA-256 $(if ($ok) { 'SAME' } else { 'NOT SAME: check the tree' })" | % { $_; $_ | Add-Content -Encoding utf8 $sum }
}
