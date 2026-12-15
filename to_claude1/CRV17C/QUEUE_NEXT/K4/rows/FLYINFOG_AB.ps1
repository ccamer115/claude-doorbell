<#
FLYINFOG_AB.ps1 - PC row C22 (Tue 15 Dec 2026): what does flyinfog_v70 cost the PC on the real fly-in? (thinner air fog shows more ground,
the outer ground ring is +1 draw / ~49k triangles, the 2 km tiles swap to chunks out to 3.8 km instead of 2.6 km: more chunk draws, the ground
vertex shader slides vertices). One command, from the game tree root, on a QUIET PC. Fiction: a video game. Claude2 cloud, 15 Dec.

  powershell -ExecutionPolicy Bypass -File FLYINFOG_AB.ps1 -Godot <Godot console exe> [-Rounds 2]

Each run = godot --path . --script res://tests/v70flyinfog/pc_frames.gd -- --row=high   (WINDOWED: the real game, the Drawbridge from the top of
the flight box, 30 s hands-off down its nose-down line). Arms interleaved ON OFF ON OFF: REACH_FLYINFOG_V70=on | off.
PASS (exit 0), both rounds pooled per arm:
  ON p95 <= 16.7 ms, ON median <= OFF median x 1.05, ON draws max <= 1,000, ON static memory <= OFF + 64 MB, and every run's own row line PASS
COST (exit 1): a frame/draw/memory check fails -> send SUMMARY.txt (data knobs: data/v70/flyinfog.json tile_near_m, ring_cell_m)
INCOMPLETE (exit 3): a run printed no FLYINFOG-FRAMES line, or its ri_flyin row failed (fly-in did not run).
Output: logs_flyinfog_ab\<stamp>\ (SUMMARY.txt + every run's log).
#>
param([int]$Rounds = 2, [string]$Godot = $env:GODOT, [double]$P95Bar = 16.7, [double]$MedPct = 5, [int]$DrawBar = 1000, [double]$MemMb = 64)
$ErrorActionPreference = "Stop"
$Root = (Get-Location).Path
if (-not (Test-Path (Join-Path $Root "tests/v70flyinfog/pc_frames.gd"))) { Write-Host "Run from the game tree root with the FLYINFOG diff applied (tests/v70flyinfog/pc_frames.gd not found)."; exit 2 }
if (-not $Godot) { Write-Host "Give -Godot <Godot console exe> (or set GODOT)."; exit 2 }
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMdd_HHmmss")
$Out = Join-Path $Root (Join-Path "logs_flyinfog_ab" $stamp); New-Item -ItemType Directory -Force -Path $Out | Out-Null
function Run([string]$arm, [int]$k) {
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName = $Godot; $psi.WorkingDirectory = $Root; $psi.UseShellExecute = $false; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
  $psi.Arguments = "--path . --script res://tests/v70flyinfog/pc_frames.gd -- --row=high"
  foreach ($x in @("REACH_FLYIN_CONTROL", "REACH_FLYIN_V69")) { [void]$psi.Environment.Remove($x) }
  $psi.Environment["REACH_FLYINFOG_V70"] = $arm.ToLower()
  Write-Host ("[run] {0} round {1} ..." -f $arm, $k)
  $p = [System.Diagnostics.Process]::Start($psi)
  $o = $p.StandardOutput.ReadToEndAsync(); $e = $p.StandardError.ReadToEndAsync(); $p.WaitForExit()
  $text = "$($o.Result)`n$($e.Result)"; $text | Set-Content (Join-Path $Out ("{0}{1}.txt" -f $arm.ToLower(), $k)) -Encoding utf8
  $m = [regex]::Match($text, 'FLYINFOG-FRAMES arm=(\w+) frames (\d+) mean ([\d.]+) p50 ([\d.]+) p95 ([\d.]+) p99 ([\d.]+) worst ([\d.]+) ms; draws p50 (\d+) max (\d+); static_mb (\d+)')
  $row = [regex]::Match($text, 'RI-FLYIN-HIGH: (PASS|FAIL)')
  return [pscustomobject]@{ Arm = $arm; K = $k; Ok = $m.Success; ArmSeen = $(if ($m.Success) { $m.Groups[1].Value } else { "" }); Frames = $(if ($m.Success) { [int]$m.Groups[2].Value } else { 0 });
    P50 = $(if ($m.Success) { [double]$m.Groups[4].Value } else { -1 }); P95 = $(if ($m.Success) { [double]$m.Groups[5].Value } else { -1 }); P99 = $(if ($m.Success) { [double]$m.Groups[6].Value } else { -1 });
    DrawMax = $(if ($m.Success) { [int]$m.Groups[9].Value } else { -1 }); Mem = $(if ($m.Success) { [double]$m.Groups[10].Value } else { -1 }); Row = $(if ($row.Success) { $row.Groups[1].Value } else { "NONE" }) }
}
$runs = @(); for ($k = 1; $k -le $Rounds; $k++) { foreach ($arm in @("ON", "OFF")) { $runs += Run $arm $k } }
$S = @("FLYINFOG_AB $stamp rounds $Rounds  tree $Root")
foreach ($r in $runs) { $S += ("{0} r{1}: frames {2} p50 {3} p95 {4} p99 {5} ms draws max {6} static {7} MB row {8} (switch read {9})" -f $r.Arm, $r.K, $r.Frames, $r.P50, $r.P95, $r.P99, $r.DrawMax, $r.Mem, $r.Row, $r.ArmSeen) }
$why = @(); foreach ($r in $runs) { if (-not $r.Ok -or $r.Row -ne "PASS" -or $r.ArmSeen -ne $r.Arm.ToLower()) { $why += "$($r.Arm) r$($r.K): no frames line, row $($r.Row), or the switch read '$($r.ArmSeen)'" } }
if ($why.Count) { $verdict = "INCOMPLETE"; $code = 3 } else {
  $on = @($runs | Where-Object { $_.Arm -eq "ON" }); $off = @($runs | Where-Object { $_.Arm -eq "OFF" })
  $onMed = ($on | Measure-Object P50 -Average).Average; $offMed = ($off | Measure-Object P50 -Average).Average
  $onP95 = ($on | Measure-Object P95 -Maximum).Maximum; $onDraw = ($on | Measure-Object DrawMax -Maximum).Maximum
  $memD = ($on | Measure-Object Mem -Maximum).Maximum - ($off | Measure-Object Mem -Maximum).Maximum
  $S += ("ON median {0:N2} vs OFF {1:N2} ms; ON p95 max {2:N2} ms; ON draws max {3}; static memory ON - OFF {4:N0} MB" -f $onMed, $offMed, $onP95, $onDraw, $memD)
  if ($onP95 -gt $P95Bar) { $why += "ON p95 $onP95 > $P95Bar ms" }
  if ($onMed -gt $offMed * (1 + $MedPct / 100.0)) { $why += "ON median over OFF + $MedPct %" }
  if ($onDraw -gt $DrawBar) { $why += "ON draws $onDraw > $DrawBar" }
  if ($memD -gt $MemMb) { $why += "memory +$memD MB > $MemMb MB" }
  if ($why.Count) { $verdict = "COST"; $code = 1 } else { $verdict = "PASS"; $code = 0 }
}
$S += "VERDICT $verdict"; $S += $why | ForEach-Object { "  - $_" }
$S | Set-Content (Join-Path $Out "SUMMARY.txt") -Encoding utf8; $S | ForEach-Object { Write-Host $_ }
exit $code
