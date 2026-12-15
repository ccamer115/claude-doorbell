<#
WAVEBUDGET_AB.ps1 - PC row C21 (Tue 15 Dec 2026): does the PC heavy budget (wavebudget_v70, CRV-05 risk 7 option A) hold the frame bar?
One command, from the game tree root, on a QUIET PC. Fiction: a video game. Claude2 cloud, 15 Dec.

  powershell -ExecutionPolicy Bypass -File WAVEBUDGET_AB.ps1 [-Rounds 2] [-Secs 150] [-Bash <git bash>] [-Godot <exe>]

Each run = bash tools/play_lock.sh wbab <godot> --path . --script res://tests/v67surv/probe_surv.gd -- --gate=peak --secs=<Secs>
(the shipped SURV-PEAK row: windowed survival host from 19:55, every frame timed, endless cycles at 20:00, 21:00, 22:00 ...).
Arms, interleaved ON OFF ON OFF (ABAB rule):
  ON   REACH_WAVEBUDGET_V70=on   the wave is sized by the PC budget (data heavies_max, 20 = 10 Dragonflies + 10 Titan Beetles); the clock decides nothing
  OFF  REACH_WAVEBUDGET_V70=off  today's frame/draw governor (for comparison; also the red: its cycle lines must NOT carry the wavebudget tag)
Verdict:
  every ON run: SURV-PEAK PASS (p95 <= 16.67 ms, draw calls <= 1,000) AND peak heavies out (Dragonflies up + Titan Beetles out) >= heavies_max,
  and every ON run asked the same heavies on the same cycle (determinism)                                  -> PASS (exit 0): heavies_max 20 stands
  an ON run misses the frame or draw bar                                                                    -> COST (exit 1): lower heavies_max; send SUMMARY.txt
  ON runs asked different heavies on the same cycle                                                         -> NOT-SAME (exit 1): send SUMMARY.txt + logs
  no SURV-PEAK line, fewer than 2 endless cycles, ON lines without the wavebudget tag or OFF lines with it   -> INCOMPLETE (exit 3)
This row does NOT flip the switch: wavebudget_v70 stays OFF in data until Costa picks A (then flags.wavebudget_v70 -> true).
Output: logs_wavebudget_ab\<stamp>\ (SUMMARY.txt, cycles.tsv, every run's log).
#>
param([int]$Rounds = 2, [int]$Secs = 150, [string]$Bash = "C:\Program Files\Git\bin\bash.exe", [string]$Godot = $env:GODOT)
$ErrorActionPreference = "Stop"
$Root = (Get-Location).Path
foreach ($f in @("tests/v67surv/probe_surv.gd", "tools/play_lock.sh")) { if (-not (Test-Path (Join-Path $Root $f))) { Write-Host "Run from the game tree root ($f not found)."; exit 2 } }
$data = Join-Path $Root "data/v70/wavebudget.json"
if (-not (Test-Path (Join-Path $Root "fps/v70/wavebudget/wavebudget.gd")) -or -not (Test-Path $data)) { Write-Host "This tree has no wavebudget_v70 (apply the R7_WAVEBUDGET diff first)."; exit 2 }
if (-not (Test-Path $Bash)) { Write-Host "Git Bash not found at $Bash (-Bash <path>)."; exit 2 }
if (-not $Godot) { Write-Host "Give -Godot <Godot exe> (or set GODOT)."; exit 2 }
$Budget = [int]((Get-Content $data -Raw | ConvertFrom-Json).values.heavies_max)
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMdd_HHmmss")
$Out = Join-Path $Root (Join-Path "logs_wavebudget_ab" $stamp); New-Item -ItemType Directory -Force -Path $Out | Out-Null
"arm`trun`tcycle`tbombers_want`tbeetles_want`tframe_ms`tdraws`ttag" | Set-Content (Join-Path $Out "cycles.tsv")

function Launch([string]$arm, [int]$k) {
  $label = "wbab_{0}{1}" -f $arm.ToLower(), $k
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName = $Bash; $psi.WorkingDirectory = $Root; $psi.UseShellExecute = $false; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
  $psi.Arguments = "tools/play_lock.sh wbab `"$Godot`" --path . --script res://tests/v67surv/probe_surv.gd -- --gate=peak --secs=$Secs"
  foreach ($x in @("REACH_SURVIVAL_CONTROL", "REACH_SURVIVAL_PROFILE", "REACH_SURVIVAL_START_S", "REACH_SURVIVAL_PREFILL", "REACH_SURVIVAL_CAP")) { [void]$psi.Environment.Remove($x) }
  $psi.Environment["REACH_WAVEBUDGET_V70"] = $arm.ToLower()
  Write-Host ("[run] {0} round {1} ({2} s past 20:00) ..." -f $arm, $k, $Secs)
  $p = [System.Diagnostics.Process]::Start($psi)
  $o = $p.StandardOutput.ReadToEndAsync(); $e = $p.StandardError.ReadToEndAsync(); $p.WaitForExit()
  $text = "$($o.Result)`n$($e.Result)"
  $text | Set-Content (Join-Path $Out "$label.txt") -Encoding utf8
  $cyc = @()
  foreach ($m in [regex]::Matches($text, '(?m)ENDLESS cycle (\d+): .*?want (\d+)\), .*?want (\d+)\), frame ([\d.]+) ms, draws (\d+)(.*)$')) {
    $tag = $m.Groups[6].Value.Contains("wavebudget_v70")
    $c = [pscustomobject]@{ Cycle = [int]$m.Groups[1].Value; B = [int]$m.Groups[2].Value; E = [int]$m.Groups[3].Value; Ms = [double]$m.Groups[4].Value; Dr = [int]$m.Groups[5].Value; Tag = $tag }
    $cyc += $c
    "$arm`t$k`t$($c.Cycle)`t$($c.B)`t$($c.E)`t$($c.Ms)`t$($c.Dr)`t$tag" | Add-Content (Join-Path $Out "cycles.tsv")
  }
  $pk = [regex]::Match($text, '(?m)SURV-PEAK: (PASS|FAIL) \(.*?p50 ([\d.]+) p95 ([\d.]+) p99 ([\d.]+) .*?draw calls p50 \d+ p95 \d+ max (\d+); peak alive (\d+), Spirits up \d+, Dragonflies up (\d+), Titan Beetles out (\d+); governor holds (\d+)')
  return [pscustomobject]@{ Arm = $arm; K = $k; Label = $label; Cyc = $cyc; Peak = $pk.Success; Pass = $(if ($pk.Success) { $pk.Groups[1].Value -eq "PASS" } else { $false });
    P50 = $(if ($pk.Success) { [double]$pk.Groups[2].Value } else { -1 }); P95 = $(if ($pk.Success) { [double]$pk.Groups[3].Value } else { -1 }); P99 = $(if ($pk.Success) { [double]$pk.Groups[4].Value } else { -1 });
    Draws = $(if ($pk.Success) { [int]$pk.Groups[5].Value } else { -1 }); Alive = $(if ($pk.Success) { [int]$pk.Groups[6].Value } else { -1 });
    Heavies = $(if ($pk.Success) { [int]$pk.Groups[7].Value + [int]$pk.Groups[8].Value } else { -1 }); Holds = $(if ($pk.Success) { [int]$pk.Groups[9].Value } else { -1 }) }
}

$runs = @()
for ($k = 1; $k -le $Rounds; $k++) { foreach ($arm in @("ON", "OFF")) { $runs += Launch $arm $k } }
$S = @("WAVEBUDGET_AB $stamp  rounds $Rounds  secs $Secs  PC budget heavies_max $Budget  tree $Root")
foreach ($r in $runs) {
  $S += ("{0} r{1}: SURV-PEAK {2}  p50 {3} p95 {4} p99 {5} ms  draws max {6}  peak alive {7}  heavies out {8}  governor holds {9}  cycles {10}: {11}" -f $r.Arm, $r.K,
    $(if ($r.Peak) { $(if ($r.Pass) { "PASS" } else { "FAIL" }) } else { "NONE" }), $r.P50, $r.P95, $r.P99, $r.Draws, $r.Alive, $r.Heavies, $r.Holds, $r.Cyc.Count,
    (($r.Cyc | ForEach-Object { "c{0} {1}+{2} @{3}ms" -f $_.Cycle, $_.B, $_.E, $_.Ms }) -join ", "))
}
$on = @($runs | Where-Object { $_.Arm -eq "ON" }); $off = @($runs | Where-Object { $_.Arm -eq "OFF" })
$why = @()
foreach ($r in $runs) { if (-not $r.Peak -or $r.Cyc.Count -lt 2) { $why += "$($r.Label): no SURV-PEAK line or < 2 endless cycles" } }
foreach ($r in $on) { if (@($r.Cyc | Where-Object { -not $_.Tag }).Count) { $why += "$($r.Label): ON cycle lines without the wavebudget_v70 tag (switch not live)" } }
foreach ($r in $off) { if (@($r.Cyc | Where-Object { $_.Tag }).Count) { $why += "$($r.Label): OFF cycle lines carry the wavebudget tag (red did not bite)" } }
$verdict = ""; $code = 0
if ($why.Count) { $verdict = "INCOMPLETE"; $code = 3 }
else {
  $same = $true
  foreach ($c in $on[0].Cyc) { foreach ($r in $on) { $m = @($r.Cyc | Where-Object { $_.Cycle -eq $c.Cycle }); if ($m.Count -and ($m[0].B -ne $c.B -or $m[0].E -ne $c.E)) { $same = $false; $why += "cycle $($c.Cycle): $($on[0].Label) $($c.B)+$($c.E) vs $($r.Label) $($m[0].B)+$($m[0].E)" } } }
  $cost = @($on | Where-Object { -not $_.Pass -or $_.Heavies -lt $Budget })
  foreach ($r in $cost) { $why += "$($r.Label): p95 $($r.P95) ms (bar 16.67), draws $($r.Draws) (bar 1000), heavies out $($r.Heavies) of $Budget" }
  if (-not $same) { $verdict = "NOT-SAME"; $code = 1 }
  elseif ($cost.Count) { $verdict = "COST: lower heavies_max (data/v70/wavebudget.json) toward the peak that held, and send SUMMARY.txt"; $code = 1 }
  else { $verdict = "PASS: heavies_max $Budget holds the frame bar and gives the same wave every run" }
}
$S += "VERDICT $verdict"; $S += $why | ForEach-Object { "  - $_" }
$S += "(wavebudget_v70 stays OFF in data until Costa picks A; this row only sets the PC budget.)"
$S | Set-Content (Join-Path $Out "SUMMARY.txt") -Encoding utf8
$S | ForEach-Object { Write-Host $_ }
exit $code
