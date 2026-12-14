<#
SQUADBRAIN_AB.ps1 - B8 (refill 12): does the C++ squad brain (squadbrain_v66 + squaddecide_v66, turned ON 14 Dec) cost or save frame time
in the AIBUDGET Kerel fight? One command, run from the game tree root on a QUIET PC (exclusive lock is taken by run.sh per arm).
Fiction: a video game. Claude2 cloud, 14 Dec. W9 suspect #1.

  powershell -ExecutionPolicy Bypass -File SQUADBRAIN_AB.ps1 [-Godot <console exe>] [-Ns "100 200"] [-Rounds 2] [-Bash <git bash>]

Arms, interleaved A B C A B C ... (ABAB rule), same seed (the gauge's own):
  A ON      data as shipped (squadbrain_v66 + squaddecide_v66 true)
  B OFF     REACH_SQUADBRAIN_V66=off REACH_SQUADDECIDE_V66=off  (per-soldier GDScript targeting, the 13 Dec state)
  C DECOFF  REACH_SQUADDECIDE_V66=off only (squad brain shares contacts, each soldier still picks): splits the two
Each run = bash tests/v63/aibudget/run.sh --arm=on --ns=<N> (the stored-baseline verdict is printed but NOT what this row judges).
Output: logs_squadbrain_ab\<stamp>\ (one log per run, runs.tsv, SUMMARY.txt). Verdict per N on frame_mean (ms), mean of the rounds:
  ON - OFF <= +0.5 ms           -> KEEP ON (exit 0)
  ON - OFF  > +0.5 ms           -> COST (exit 1): look at DECOFF to see which half costs; send SUMMARY.txt back
  any run VOID / NORUN / no AIBUDGET line -> INCOMPLETE (exit 3): rerun in a quiet window
Red control (proves the arms really differ): the 'squad brain' counters are not printed by AIBUDGET, so the check is that OFF and ON
logs differ in shots/kills or ai_ms; identical lines in every round = the env did not reach the game -> INCOMPLETE (exit 3).
#>
param([string]$Godot = $env:GODOT, [string]$Ns = "100 200", [int]$Rounds = 2, [string]$Bash = "C:\Program Files\Git\bin\bash.exe", [double]$BarMs = 0.5)
$ErrorActionPreference = "Stop"
$Root = (Get-Location).Path
if (-not (Test-Path (Join-Path $Root "tests/v63/aibudget/run.sh"))) { Write-Host "Run from the game tree root (tests/v63/aibudget/run.sh not found)."; exit 2 }
if (-not (Test-Path $Bash)) { Write-Host "Git Bash not found at $Bash (-Bash <path>)."; exit 2 }
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMdd_HHmmss")
$Out = Join-Path $Root (Join-Path "logs_squadbrain_ab" $stamp); New-Item -ItemType Directory -Force -Path $Out | Out-Null
$ARMS = [ordered]@{
  ON     = @{}
  OFF    = @{ REACH_SQUADBRAIN_V66 = "off"; REACH_SQUADDECIDE_V66 = "off" }
  DECOFF = @{ REACH_SQUADDECIDE_V66 = "off" }
}
$rows = @()
"round`tarm`tn`tverdict`tframe_mean`tp95`tai_ms`tshots`tkills`tline" | Set-Content (Join-Path $Out "runs.tsv") -Encoding utf8
for ($r = 1; $r -le $Rounds; $r++) {
  foreach ($arm in $ARMS.Keys) {
    $log = Join-Path $Out ("r{0}_{1}.txt" -f $r, $arm)
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $Bash; $psi.WorkingDirectory = $Root; $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
    $batch = "sqab{0}r{1}{2}" -f $stamp.Substring(9), $r, $arm.ToLower()
    $psi.Arguments = "tests/v63/aibudget/run.sh --arm=on `"--ns=$Ns`" --batch=$batch"
    if ($Godot) { $psi.Environment["GODOT"] = $Godot }
    foreach ($k in @("REACH_SQUADBRAIN_V66", "REACH_SQUADDECIDE_V66")) { [void]$psi.Environment.Remove($k) }   # no leak from the console
    foreach ($k in $ARMS[$arm].Keys) { $psi.Environment[$k] = $ARMS[$arm][$k] }
    Write-Host ("[run] round {0} arm {1,-6} n={2} ..." -f $r, $arm, $Ns)
    $p = [System.Diagnostics.Process]::Start($psi)
    $o = $p.StandardOutput.ReadToEndAsync(); $e = $p.StandardError.ReadToEndAsync(); $p.WaitForExit()
    $text = "$($o.Result)`n$($e.Result)"; $text | Set-Content $log -Encoding utf8
    foreach ($line in ($text -split "`n" | Where-Object { $_ -match '^AIBUDGET: ' })) {
      $m = [regex]::Match($line, 'AIBUDGET: (\w+) .*? n=(\d+) .*?frame_mean=([\d.]+) p95=([\d.]+) .*?ai_ms=([\d.]+) .*?shots=(\d+) kills=(\d+)')
      if ($m.Success) {
        $row = [pscustomobject]@{ Round = $r; Arm = $arm; N = [int]$m.Groups[2].Value; Verdict = $m.Groups[1].Value; Mean = [double]$m.Groups[3].Value; P95 = [double]$m.Groups[4].Value; Ai = [double]$m.Groups[5].Value; Shots = [int]$m.Groups[6].Value; Kills = [int]$m.Groups[7].Value }
      } else { $row = [pscustomobject]@{ Round = $r; Arm = $arm; N = -1; Verdict = "NORUN"; Mean = [double]::NaN; P95 = [double]::NaN; Ai = [double]::NaN; Shots = -1; Kills = -1 } }
      $rows += $row
      "$r`t$arm`t$($row.N)`t$($row.Verdict)`t$($row.Mean)`t$($row.P95)`t$($row.Ai)`t$($row.Shots)`t$($row.Kills)`t$($line.Trim())" | Add-Content (Join-Path $Out "runs.tsv")
      Write-Host "   $($line.Trim())"
    }
  }
}
$sum = @("SQUADBRAIN_AB $stamp  Ns=$Ns rounds=$Rounds bar=+$BarMs ms (ON - OFF frame_mean)")
$code = 0
foreach ($n in ($Ns -split '\s+' | Where-Object { $_ })) {
  $n = [int]$n
  $bad = @($rows | Where-Object { ($_.N -eq $n -or $_.N -eq -1) -and $_.Verdict -in @("VOID", "NORUN") })
  $mean = @{}; foreach ($arm in $ARMS.Keys) { $v = @($rows | Where-Object { $_.N -eq $n -and $_.Arm -eq $arm -and -not [double]::IsNaN($_.Mean) }); $mean[$arm] = $(if ($v.Count) { ($v | Measure-Object Mean -Average).Average } else { [double]::NaN }) }
  $same = $true
  for ($r = 1; $r -le $Rounds; $r++) { $a = $rows | Where-Object { $_.N -eq $n -and $_.Arm -eq "ON" -and $_.Round -eq $r }; $b = $rows | Where-Object { $_.N -eq $n -and $_.Arm -eq "OFF" -and $_.Round -eq $r }
    if ($a -and $b -and ($a.Shots -ne $b.Shots -or $a.Kills -ne $b.Kills -or $a.Ai -ne $b.Ai)) { $same = $false } }
  if ($bad.Count -or [double]::IsNaN($mean.ON) -or [double]::IsNaN($mean.OFF)) { $v = "INCOMPLETE (VOID/NORUN runs: rerun quiet)"; $code = [Math]::Max($code, 3) }
  elseif ($same) { $v = "INCOMPLETE (ON and OFF identical in every round: the env did not reach the game)"; $code = [Math]::Max($code, 3) }
  else {
    $d = $mean.ON - $mean.OFF; $dd = $mean.DECOFF - $mean.OFF
    if ($d -le $BarMs) { $v = "KEEP ON (ON - OFF = {0:+0.00;-0.00} ms)" -f $d } else { $v = "COST (ON - OFF = {0:+0.00} ms; DECOFF - OFF = {1:+0.00;-0.00} ms)" -f $d, $dd; $code = [Math]::Max($code, 1) }
  }
  $sum += ("n={0}: ON {1:0.00} / OFF {2:0.00} / DECOFF {3:0.00} ms frame_mean -> {4}" -f $n, $mean.ON, $mean.OFF, $mean.DECOFF, $v)
}
$sum += "exit $code (0 keep ON, 1 cost over the bar, 3 incomplete)"
$sum | Set-Content (Join-Path $Out "SUMMARY.txt") -Encoding utf8
$sum | ForEach-Object { Write-Host $_ }
exit $code
