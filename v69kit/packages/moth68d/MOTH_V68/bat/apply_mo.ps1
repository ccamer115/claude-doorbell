## MOTH_V68 apply / put back (Claude2, 9 Dec 2026). Fiction: a video game. CHANGES the tree: -Mode apply copies the package's tree\ files in;
## -Mode putback copies the 4 MOTH_IN master files back (putback\) and leaves the new test files (they change nothing in play). Each copy is sha-checked.
## Refuses (changes nothing) if a target game file is OTHER (neither the master nor MOTH): someone changed it since MOTH_IN.
param([Parameter(Mandatory=$true)][string]$Tree, [ValidateSet('apply', 'putback')][string]$Mode = 'apply', [switch]$DryRun)
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$pkg = Join-Path $root 'tree'; $pb = Join-Path $root 'putback'
## MOTH_V68b (Claude1 9 Dec): the old helper was named H, but PowerShell's built-in alias h (Get-History) wins over a function, so every hash call
## ran Get-History with a path (type-conversion error, 0 MASTER). Renamed; -LiteralPath so [ ] in paths are not wildcards.
function Get-Sha256Lc([string]$p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash.ToLower() }
$bad = @()
foreach ($f in Get-ChildItem $pb -Recurse -File) {
  $rel = $f.FullName.Substring($pb.Length + 1); $t = Join-Path $Tree $rel
  if (Test-Path -LiteralPath $t) { $h = Get-Sha256Lc $t; if ($h -ne (Get-Sha256Lc $f.FullName) -and $h -ne (Get-Sha256Lc (Join-Path $pkg $rel))) { $bad += $rel } }
}
if ($bad.Count -gt 0) { "APPLY_MO $Mode REFUSED: OTHER (changed since MOTH_IN): $($bad -join ', ')"; exit 2 }
$src = if ($Mode -eq 'apply') { $pkg } else { $pb }
$n = 0; $ok = 0
foreach ($f in Get-ChildItem $src -Recurse -File) {
  $rel = $f.FullName.Substring($src.Length + 1); $t = Join-Path $Tree $rel; $n++
  if ($DryRun -or $env:DRYRUN -eq '1') { "DRYRUN copy $rel"; continue }
  New-Item -ItemType Directory -Force (Split-Path $t) | Out-Null
  Copy-Item -LiteralPath $f.FullName -Destination $t -Force
  if ((Get-Sha256Lc $t) -eq (Get-Sha256Lc $f.FullName)) { $ok++ } else { "COPY BAD $rel" }
}
"APPLY_MO ${Mode}: $ok of $n files copied and sha-checked"
