<#
SPLITS_AB.ps1 - PC timing row for the MON_1 splits (brain.gd / wave.gd / motion.gd, each 3 files since REVIEW_STACK v4, on PC HEAD 9eafa8af).
Question: does the 3-part split (brain.gd extends brain_act.gd extends brain_base.gd, same for wave and motion) cost frame time? Pure refactor,
same code; only the script inheritance chain is new. One command, from the game tree root, on a QUIET PC. Fiction: a video game. Claude2 cloud, 14 Dec.

  powershell -ExecutionPolicy Bypass -File SPLITS_AB.ps1 [-Godot <console exe>] [-Ns "100 200"] [-Rounds 2] [-Bash <git bash>] [-Python python]

Arms, interleaved SPLIT UNSPLIT SPLIT UNSPLIT ... (ABAB rule), each one `bash tests/v63/aibudget/run.sh --arm=on --ns=<N>`
(AIBUDGET Kerel fight: soldiers run brain.gd + motion.gd, battle_sim runs wave.gd; run.sh takes the exclusive Godot lock):
  SPLIT    the tree as it is (HEAD: 3 files each)
  UNSPLIT  brain.gd / wave.gd / motion.gd replaced IN PLACE by one-file versions that unsplit.py builds from the 3 parts
           (base + middle + top bodies, one `extends`; the part files stay on disk, unused). Restored after every run and on every exit path.
Setup checks (exit 2, nothing timed): tree root; the 3 files clean in git; unsplit.py selftest PASS (red control: a planted duplicate name FAILs);
unsplit.py merge OK; Godot --check-only parses the 3 unsplit files.
Verdict per N on AIBUDGET frame_mean (ms), mean of the rounds:
  UNSPLIT - SPLIT >= -0.3 ms (split costs at most 0.3 ms)  -> KEEP SPLIT (exit 0)
  split costs more than 0.3 ms                              -> COST (exit 1): send SUMMARY.txt back (the stack can revert db269a62)
  a run VOID / NORUN / no AIBUDGET line, or a restore check failed -> INCOMPLETE (exit 3)
Expected (GUESS, not measured): 0.0 +- noise. GDScript resolves an inherited method through the script chain; per call that is one or two more
lookups, well under 0.1 ms per frame at n=200. Output: logs_splits_ab\<stamp>\ (SUMMARY.txt, runs.tsv, one log per run, the unsplit files).
#>
param([string]$Godot = $env:GODOT, [string]$Ns = "100 200", [int]$Rounds = 2, [string]$Bash = "C:\Program Files\Git\bin\bash.exe",
      [string]$Python = "python", [double]$BarMs = 0.3)
$ErrorActionPreference = "Stop"
$Root = (Get-Location).Path
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$FILES = @("fps/merge02/brain.gd", "sim/merge02/wave.gd", "fps/merge021/motion.gd")
if (-not (Test-Path (Join-Path $Root "tests/v63/aibudget/run.sh"))) { Write-Host "Run from the game tree root (tests/v63/aibudget/run.sh not found)."; exit 2 }
if (-not (Test-Path (Join-Path $Root "fps/merge02/brain_act.gd"))) { Write-Host "This tree has no MON_1 split (fps/merge02/brain_act.gd missing): nothing to time."; exit 2 }
if (-not (Test-Path $Bash)) { Write-Host "Git Bash not found at $Bash (-Bash <path>)."; exit 2 }
if ([string]::IsNullOrEmpty($Godot)) { Write-Host "Give -Godot <Godot_v4.7.2 console exe> (or set GODOT)."; exit 2 }
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMdd_HHmmss")
$Out = Join-Path $Root (Join-Path "logs_splits_ab" $stamp); New-Item -ItemType Directory -Force -Path $Out | Out-Null

function Sha([string]$p) { return (Get-FileHash -Algorithm SHA256 -LiteralPath $p).Hash }
function Run([string]$exe, [string[]]$argv, [string]$log) {
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName = $exe; $psi.WorkingDirectory = $Root; $psi.UseShellExecute = $false; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
  if ($PSVersionTable.PSVersion.Major -ge 7) { foreach ($a in $argv) { $psi.ArgumentList.Add($a) } } else { $psi.Arguments = ($argv | ForEach-Object { if ($_ -match '[\s"]') { '"' + ($_ -replace '"', '\"') + '"' } else { $_ } }) -join ' ' }
  $psi.Environment["GODOT"] = $Godot
  $p = [System.Diagnostics.Process]::Start($psi)
  $o = $p.StandardOutput.ReadToEndAsync(); $e = $p.StandardError.ReadToEndAsync(); $p.WaitForExit()
  $text = "$($o.Result)`n$($e.Result)"; if ($log) { $text | Set-Content $log -Encoding utf8 }
  return @{ Code = $p.ExitCode; Text = $text }
}

# ---- setup checks ----
& git -C $Root diff --quiet -- $FILES
if ($LASTEXITCODE -ne 0) { Write-Host "SETUP: $($FILES -join ', ') have local changes: commit or restore them first."; exit 2 }
$st = Run $Python @("-I", (Join-Path $Here "unsplit.py"), "selftest") (Join-Path $Out "unsplit_selftest.txt")
if ($st.Code -ne 0) { Write-Host "SETUP: unsplit.py selftest FAILED (see unsplit_selftest.txt)"; exit 2 }
$un = Join-Path $Out "unsplit"
$mk = Run $Python @("-I", (Join-Path $Here "unsplit.py"), $Root, $un) (Join-Path $Out "unsplit_merge.txt")
Write-Host ($mk.Text.Trim())
if ($mk.Code -ne 0) { Write-Host "SETUP: unsplit.py could not merge the parts"; exit 2 }
$bak = Join-Path $Out "split_backup"; $orig = @{}; $unsha = @{}
foreach ($f in $FILES) {
  $d = Join-Path $bak $f; New-Item -ItemType Directory -Force -Path (Split-Path $d) | Out-Null
  Copy-Item -LiteralPath (Join-Path $Root $f) -Destination $d -Force
  $orig[$f] = Sha (Join-Path $Root $f); $unsha[$f] = Sha (Join-Path $un $f)
}
function Use-Arm([string]$arm) {
  foreach ($f in $FILES) {
    $src = $(if ($arm -eq "UNSPLIT") { Join-Path $un $f } else { Join-Path $bak $f })
    Copy-Item -LiteralPath $src -Destination (Join-Path $Root $f) -Force
    $want = $(if ($arm -eq "UNSPLIT") { $unsha[$f] } else { $orig[$f] })
    if ((Sha (Join-Path $Root $f)) -ne $want) { throw "RESTORE-CHECK: $f is not the $arm file" }
  }
}
$code = 0; $rows = @()
try {
  Use-Arm "UNSPLIT"
  foreach ($f in $FILES) {
    $c = Run $Godot @("--headless", "--path", ".", "--check-only", "--script", "res://$f") $null
    if ($c.Text -match "SCRIPT ERROR|Parse Error") { throw "SETUP: the unsplit $f does not parse: $(([regex]::Match($c.Text, '(?m)^.*(SCRIPT ERROR|Parse Error).*$')).Value)" }
  }
  Use-Arm "SPLIT"
  "round`tarm`tn`tverdict`tframe_mean`tp95`tai_ms`tshots`tkills`tline" | Set-Content (Join-Path $Out "runs.tsv") -Encoding utf8
  for ($r = 1; $r -le $Rounds; $r++) {
    foreach ($arm in @("SPLIT", "UNSPLIT")) {
      Use-Arm $arm
      Write-Host ("[run] round {0} arm {1,-7} n={2} ..." -f $r, $arm, $Ns)
      $batch = "splab{0}r{1}{2}" -f $stamp.Substring(9), $r, $arm.ToLower()
      $res = Run $Bash @("tests/v63/aibudget/run.sh", "--arm=on", "--ns=$Ns", "--batch=$batch") (Join-Path $Out ("r{0}_{1}.txt" -f $r, $arm))
      $lines = @($res.Text -split "`n" | Where-Object { $_ -match '^AIBUDGET: ' })
      if (-not $lines.Count) { $lines = @("AIBUDGET: NORUN (no AIBUDGET line, exit $($res.Code))") }
      foreach ($line in $lines) {
        $m = [regex]::Match($line, 'AIBUDGET: (\w+) .*? n=(\d+) .*?frame_mean=([\d.]+) p95=([\d.]+) .*?ai_ms=([\d.]+) .*?shots=(\d+) kills=(\d+)')
        if ($m.Success) { $row = [pscustomobject]@{ Round = $r; Arm = $arm; N = [int]$m.Groups[2].Value; Verdict = $m.Groups[1].Value; Mean = [double]$m.Groups[3].Value; P95 = [double]$m.Groups[4].Value; Ai = [double]$m.Groups[5].Value; Shots = [int]$m.Groups[6].Value; Kills = [int]$m.Groups[7].Value } }
        else { $row = [pscustomobject]@{ Round = $r; Arm = $arm; N = -1; Verdict = "NORUN"; Mean = [double]::NaN; P95 = [double]::NaN; Ai = [double]::NaN; Shots = -1; Kills = -1 } }
        $rows += $row
        "$r`t$arm`t$($row.N)`t$($row.Verdict)`t$($row.Mean)`t$($row.P95)`t$($row.Ai)`t$($row.Shots)`t$($row.Kills)`t$($line.Trim())" | Add-Content (Join-Path $Out "runs.tsv")
        Write-Host "   $($line.Trim())"
      }
    }
  }
} catch {
  Write-Host "STOPPED: $($_.Exception.Message)"; $code = 3
} finally {
  try { Use-Arm "SPLIT"; Write-Host "restored: the 3 split files are back (sha checked)" } catch { Write-Host "RESTORE FAILED: copy $bak back by hand"; $code = 3 }
  & git -C $Root diff --quiet -- $FILES
  if ($LASTEXITCODE -ne 0) { Write-Host "RESTORE-CHECK: git still sees changes in $($FILES -join ', ')"; $code = 3 }
}
$sum = @("SPLITS_AB $stamp  Ns=$Ns rounds=$Rounds bar: split may cost at most $BarMs ms (SPLIT - UNSPLIT frame_mean)")
foreach ($n in ($Ns -split '\s+' | Where-Object { $_ })) {
  $n = [int]$n
  $bad = @($rows | Where-Object { ($_.N -eq $n -or $_.N -eq -1) -and $_.Verdict -in @("VOID", "NORUN") })
  $mean = @{}; foreach ($arm in @("SPLIT", "UNSPLIT")) { $v = @($rows | Where-Object { $_.N -eq $n -and $_.Arm -eq $arm -and -not [double]::IsNaN($_.Mean) }); $mean[$arm] = $(if ($v.Count -eq $Rounds) { ($v | Measure-Object Mean -Average).Average } else { [double]::NaN }) }
  if ($code -eq 3 -or $bad.Count -or [double]::IsNaN($mean.SPLIT) -or [double]::IsNaN($mean.UNSPLIT)) { $v = "INCOMPLETE (VOID/NORUN run or stopped: rerun quiet)"; $code = 3 }
  else {
    $d = $mean.SPLIT - $mean.UNSPLIT
    if ($d -le $BarMs) { $v = "KEEP SPLIT (SPLIT - UNSPLIT = {0:+0.00;-0.00} ms)" -f $d } else { $v = "COST (SPLIT - UNSPLIT = {0:+0.00} ms)" -f $d; $code = [Math]::Max($code, 1) }
  }
  $sum += ("n={0}: SPLIT {1:0.00} / UNSPLIT {2:0.00} ms frame_mean -> {3}" -f $n, $mean.SPLIT, $mean.UNSPLIT, $v)
}
$sum += "exit $code (0 keep split, 1 split costs over the bar, 3 incomplete)"
$sum | Set-Content (Join-Path $Out "SUMMARY.txt") -Encoding utf8
$sum | ForEach-Object { Write-Host $_ }
exit $code
