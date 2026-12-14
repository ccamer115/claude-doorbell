<#
SEATCAP_AB.ps1 - PC timing row for the 7-player cap (seatcap_v70 ON since REVIEW_STACK v3, on PC HEAD 9eafa8af: host + 6 friends = 7).
Question: what does the 7th player cost the HOST's frame rate? One command, from the game tree root, on a QUIET PC (nothing else running;
the launcher takes the exclusive Godot hold). Fiction: a video game. Claude2 cloud, 14 Dec.

  powershell -ExecutionPolicy Bypass -File SEATCAP_AB.ps1 [-Rounds 2] [-HoldS 300] [-Bash <git bash>] [-Godot <console exe>] [-NoRed]

Each run = bash tests/v69lan/six_launch.sh <label> <port> <HoldS> -   (the shipped six-player hold, lan_09: host windowed with the
SURVIVAL_JOIN.bat env, joiners headless on this PC, joined one by one after the host has loaded). Arms, interleaved P6 P7 P6 P7 (ABAB rule):
  P6   SIX_N=6  host + 5 friends (the old full game)
  P7   SIX_N=7  host + 6 friends (the new full game, seatcap ON)
  RED  SIX_N=7 with REACH_SEATCAP_V70=off, short hold: the 6th friend must be refused, so the host's SIX-JOIN line must FAIL (6 of 7).
       If it passes, the P7 arm did not prove 7 seats -> RED-NO-BITE (exit 1).
Read from the host log (logs/<label>_i0.txt): "SIXHOLD t=<s> host roster <n> fps <f>" samples every 5 s; kept: t >= 60 s and roster == SIX_N.
Verdict (both rounds pooled per arm):
  P7 host roster reached 7 (SIX-JOIN host PASS) in every P7 run, and
  P7 host fps p5 >= 60, and P7 median fps >= 95% of P6 median fps             -> KEEP 7 (exit 0)
  any of the fps checks fails                                                 -> COST (exit 1): send SUMMARY.txt + host logs back
  P7 roster never reached 7, no samples, launcher error                       -> INCOMPLETE (exit 3)
Expected (GUESS, not measured): P7 median within 2-3% of P6. The host sends one more snapshot stream and this PC runs one more headless
joiner process; both small next to the desert fight. If the host sits at its vsync cap in both arms, the row still passes (it held the cap).
Note: joiners share this PC's CPU, so this is an upper bound on the host cost; the real LAN test (7 machines) is the 19-20 Dec row.
Output: logs_seatcap_ab\<stamp>\ (SUMMARY.txt, samples.tsv, copies of every host log).
#>
param([int]$Rounds = 2, [int]$HoldS = 300, [string]$Bash = "C:\Program Files\Git\bin\bash.exe", [string]$Godot = $env:GODOT, [switch]$NoRed,
      [double]$MinFps = 60, [double]$MaxDropPct = 5)
$ErrorActionPreference = "Stop"
$Root = (Get-Location).Path
if (-not (Test-Path (Join-Path $Root "tests/v69lan/six_launch.sh"))) { Write-Host "Run from the game tree root (tests/v69lan/six_launch.sh not found)."; exit 2 }
if (-not (Test-Path (Join-Path $Root "fps/v70/seatcap/seatcap.gd"))) { Write-Host "This tree has no seatcap_v70 (fps/v70/seatcap/seatcap.gd): nothing to time."; exit 2 }
if (-not (Test-Path $Bash)) { Write-Host "Git Bash not found at $Bash (-Bash <path>)."; exit 2 }
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMdd_HHmmss")
$Out = Join-Path $Root (Join-Path "logs_seatcap_ab" $stamp); New-Item -ItemType Directory -Force -Path $Out | Out-Null

function Launch([string]$arm, [int]$n, [int]$hold, [hashtable]$env, [int]$k) {
  $label = "scab{0}_{1}{2}" -f $stamp.Substring(9), $arm.ToLower(), $k
  $port = 25400 + 10 * $k + $(if ($arm -eq "RED") { 5 } else { 0 })
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName = $Bash; $psi.WorkingDirectory = $Root; $psi.UseShellExecute = $false; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
  $psi.Arguments = "tests/v69lan/six_launch.sh $label $port $hold -"
  if ($Godot) { $psi.Environment["GODOT"] = $Godot }
  foreach ($x in @("REACH_SEATCAP_V70", "REACH_NET_MAX_PLAYERS", "REACH_NET_CONTROL", "SIX_SHOTS_HZ", "SIX_FIGHT_S", "SIX_EARLY")) { [void]$psi.Environment.Remove($x) }
  $psi.Environment["SIX_N"] = "$n"
  foreach ($x in $env.Keys) { $psi.Environment[$x] = $env[$x] }
  Write-Host ("[run] {0} SIX_N={1} hold {2} s label {3} ..." -f $arm, $n, $hold, $label)
  $p = [System.Diagnostics.Process]::Start($psi)
  $o = $p.StandardOutput.ReadToEndAsync(); $e = $p.StandardError.ReadToEndAsync(); $p.WaitForExit()
  "$($o.Result)`n$($e.Result)" | Set-Content (Join-Path $Out "$label.launcher.txt") -Encoding utf8
  $hl = Join-Path $Root "logs/${label}_i0.txt"
  $text = $(if (Test-Path $hl) { Copy-Item $hl (Join-Path $Out "${label}_host.txt"); Get-Content $hl -Raw } else { "" })
  $samples = @()
  foreach ($m in [regex]::Matches($text, '(?m)^SIXHOLD t=(\d+) host roster (\d+) fps (\d+)')) {
    $t = [int]$m.Groups[1].Value; $r = [int]$m.Groups[2].Value; $f = [double]$m.Groups[3].Value
    "$arm`t$label`t$t`t$r`t$f" | Add-Content (Join-Path $Out "samples.tsv")
    if ($t -ge 60 -and $r -eq $n) { $samples += $f }
  }
  $join = [regex]::Match($text, '(?m)^SIX-JOIN host (PASS|FAIL): (\d+) of (\d+)')
  return [pscustomobject]@{ Arm = $arm; Label = $label; Code = $p.ExitCode; Join = $(if ($join.Success) { $join.Groups[1].Value } else { "NONE" }); Got = $(if ($join.Success) { [int]$join.Groups[2].Value } else { -1 }); Fps = $samples }
}
function Pct([double[]]$v, [double]$q) { if (-not $v.Count) { return [double]::NaN }; $s = $v | Sort-Object; return $s[[Math]::Min($s.Count - 1, [Math]::Floor($q * ($s.Count - 1)))] }

"arm`tlabel`tt_s`troster`tfps" | Set-Content (Join-Path $Out "samples.tsv") -Encoding utf8
$runs = @(); $k = 0
for ($r = 1; $r -le $Rounds; $r++) {
  foreach ($arm in @("P6", "P7")) { $k++; $runs += Launch $arm $(if ($arm -eq "P6") { 6 } else { 7 }) $HoldS @{} $k }
}
$red = $null
if (-not $NoRed) { $k++; $red = Launch "RED" 7 60 @{ REACH_SEATCAP_V70 = "off"; SIX_JOIN_WAIT_S = "240" } $k }

$p6 = [double[]]@($runs | Where-Object Arm -eq "P6" | ForEach-Object { $_.Fps } | ForEach-Object { $_ })
$p7 = [double[]]@($runs | Where-Object Arm -eq "P7" | ForEach-Object { $_.Fps } | ForEach-Object { $_ })
$p7join = @($runs | Where-Object Arm -eq "P7" | Where-Object { $_.Join -ne "PASS" -or $_.Got -lt 7 })
$m6 = Pct $p6 0.5; $m7 = Pct $p7 0.5; $q7 = Pct $p7 0.05
$sum = @("SEATCAP_AB $stamp  rounds=$Rounds hold=$HoldS s  bars: P7 p5 >= $MinFps fps, P7 median >= $(100 - $MaxDropPct)% of P6 median")
foreach ($x in $runs) { $sum += ("  {0} {1}: SIX-JOIN {2} ({3}), {4} samples, launcher exit {5}" -f $x.Arm, $x.Label, $x.Join, $x.Got, $x.Fps.Count, $x.Code) }
$sum += ("P6 host fps median {0:0} p5 {1:0} ({2} samples) | P7 host fps median {3:0} p5 {4:0} ({5} samples)" -f $m6, (Pct $p6 0.05), $p6.Count, $m7, $q7, $p7.Count)
$code = 0
if ($p7join.Count -or -not $p6.Count -or -not $p7.Count) { $v = "INCOMPLETE (P7 roster did not reach 7, or no samples: see the host logs)"; $code = 3 }
else {
  $drop = 100.0 * ($m6 - $m7) / [Math]::Max($m6, 1)
  if ($q7 -ge $MinFps -and $drop -le $MaxDropPct) { $v = "KEEP 7 (median drop {0:0.0}%, P7 p5 {1:0} fps)" -f $drop, $q7 }
  else { $v = "COST (median drop {0:0.0}%, P7 p5 {1:0} fps)" -f $drop, $q7; $code = 1 }
}
if ($red) {
  if ($red.Join -eq "FAIL" -and $red.Got -le 6) { $sum += "RED REACH_SEATCAP_V70=off: SIX-JOIN host FAIL $($red.Got) of 7 as it must (the 6th friend refused)" }
  elseif ($red.Join -eq "PASS") { $sum += "RED-NO-BITE: with REACH_SEATCAP_V70=off the host still took 7: the P7 arm does not prove the cap"; $code = [Math]::Max($code, 1) }
  else { $sum += "RED inconclusive: no SIX-JOIN host line ($($red.Label))"; if ($code -eq 0) { $code = 3 } }
} else { $sum += "red skipped (-NoRed)" }
$sum += "verdict: $v"
$sum += "exit $code (0 keep 7, 1 cost or red did not bite, 3 incomplete)"
$sum | Set-Content (Join-Path $Out "SUMMARY.txt") -Encoding utf8
$sum | ForEach-Object { Write-Host $_ }
exit $code
