<#
C20_SOLDIERCAP_V2.ps1 - PC row C20 v2 (REFILL 19 I1, 15 Dec 2026, quiet PC): survival soldier ceiling 140 vs 200 with 7 full player squads.
Costa (01:02Z 15 Dec, via Claude1 6342497584): the survival soldier cap goes 140 -> 200 only after the PC timing row passes (7 full squads).
v2: with drawadmit_v70 ON (data/v70/drawadmit.json) the ceiling is LOCKED at locked_max 140 whatever survadmit's total_max says; passing THIS row is
the only thing that unlocks it: -Apply on PASS sets drawadmit values.c20_pass false -> true, and the ceiling becomes total_max_c20 (200). The draw
budget (soldier_draw_budget) still holds ships near a player's view on top of that. Fiction: a video game. Claude2 cloud, 15 Dec.

  powershell -ExecutionPolicy Bypass -File C20_SOLDIERCAP_V2.ps1 [-Godot <console exe>] [-Rounds 3] [-Bash <git bash>] [-Apply]

What runs: the AIBUDGET fight (tests/v63/aibudget/run.sh, exclusive Godot hold, outside load measured, VOID when the PC is busy) with
AIBUDGET_UNSC_SQUADS=21: 21 Marine squads of four = 7 players x 12 Marines (data/v59/feelb2.json + data/v70/marinelan.json squad cap), the rest Amalgam.
  N140  --ns=140: 84 Marines + 56 Amalgam  (today's ceiling, the reviewer's case: 7 full squads + 56)
  N200  --ns=200: 84 Marines + 116 Amalgam (the proposed ceiling)
interleaved N140 N200 per round (ABAB rule).
PASS (exit 0) when, over the rounds at n=200:  frame_mean <= 8.33 ms (120 fps, the engine target "200 NPCs ~120 fps")  AND  p95 <= 16.7 ms (60 fps held).
FAIL (exit 1): either bar missed at 200 -> the ceiling stays locked at 140; SUMMARY says which bar and by how much.
INCOMPLETE (exit 3): a run VOID / NORUN, or the red control: the 200 arm's mean alive count is not >= 170 and >= 140-arm + 40 (the arms did not differ).
SETUP (exit 2): not the tree root, Git Bash missing, tests/v63/aibudget/aibudget.gd lacks AIBUDGET_UNSC_SQUADS (apply soldiercap_row_tests diff), or
data/v70/drawadmit.json missing / has no c20_pass (apply the I1 drawadmit diff).
-Apply: on PASS only, sets data/v70/drawadmit.json values.c20_pass false -> true and shows git diff (commit it with the run's SUMMARY.txt). Nothing else
changes: survadmit total_max stays 140, so PLAY_SAFE (REACH_DRAWADMIT_V70=off) still plays at 140.
Expected (GUESS, not measured): 140 -> 200 adds 60 Amalgam brains + bodies; AIBUDGET on the PC was ~in budget at 100 (W9); 200 is the open question.
AIBUDGET is the Kerel boarding fight: soldier cost (brains, bodies, shots), not desert draws. The draw side is drawadmit's budget, read in the survival
host log: every HOLD line names "soldier draws X + Y vs budget Z".
Output: logs_soldiercap_ab\<stamp>\ (SUMMARY.txt, runs.tsv, one log per run).
#>
param([string]$Godot = $env:GODOT, [int]$Rounds = 3, [string]$Bash = "C:\Program Files\Git\bin\bash.exe", [switch]$Apply,
      [double]$MeanBarMs = 8.33, [double]$P95BarMs = 16.7)
$ErrorActionPreference = "Stop"
$Root = (Get-Location).Path
$AB = Join-Path $Root "tests/v63/aibudget/aibudget.gd"
if (-not (Test-Path (Join-Path $Root "tests/v63/aibudget/run.sh"))) { Write-Host "Run from the game tree root (tests/v63/aibudget/run.sh not found)."; exit 2 }
if (-not (Select-String -Path $AB -Pattern "AIBUDGET_UNSC_SQUADS" -Quiet)) { Write-Host "SETUP: apply CRV17C/Q14R7/PCTIME/soldiercap_row_tests_on_11273cdc_v6.diff (AIBUDGET_UNSC_SQUADS knob) first."; exit 2 }
$DJ = Join-Path $Root "data/v70/drawadmit.json"
if (-not (Test-Path $DJ) -or -not (Select-String -Path $DJ -Pattern '"c20_pass"' -Quiet)) { Write-Host "SETUP: data/v70/drawadmit.json with values.c20_pass not found: apply CRV17C/QUEUE_NEXT/I1/DRAWADMIT_on_11273cdc_v6v7.diff first."; exit 2 }
if (-not (Test-Path $Bash)) { Write-Host "Git Bash not found at $Bash (-Bash <path>)."; exit 2 }
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMdd_HHmmss")
$Out = Join-Path $Root (Join-Path "logs_soldiercap_ab" $stamp); New-Item -ItemType Directory -Force -Path $Out | Out-Null
$rows = @()
"round`tarm`tn`tverdict`talive`tframe_mean`tp95`tai_ms`tline" | Set-Content (Join-Path $Out "runs.tsv") -Encoding utf8
for ($r = 1; $r -le $Rounds; $r++) {
  foreach ($n in @(140, 200)) {
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $Bash; $psi.WorkingDirectory = $Root; $psi.UseShellExecute = $false; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
    $batch = "scap{0}r{1}n{2}" -f $stamp.Substring(9), $r, $n
    $psi.Arguments = "tests/v63/aibudget/run.sh --arm=on --ns=$n --batch=$batch"
    if ($Godot) { $psi.Environment["GODOT"] = $Godot }
    foreach ($k in @($psi.Environment.Keys | Where-Object { $_ -like "REACH_*_CONTROL" })) { [void]$psi.Environment.Remove($k) }
    $psi.Environment["AIBUDGET_UNSC_SQUADS"] = "21"
    Write-Host ("[run] round {0} n={1} (84 Marines + {2} Amalgam) ..." -f $r, $n, ($n - 84))
    $p = [System.Diagnostics.Process]::Start($psi)
    $o = $p.StandardOutput.ReadToEndAsync(); $e = $p.StandardError.ReadToEndAsync(); $p.WaitForExit()
    $text = "$($o.Result)`n$($e.Result)"; $text | Set-Content (Join-Path $Out ("r{0}_n{1}.txt" -f $r, $n)) -Encoding utf8
    $line = ($text -split "`n" | Where-Object { $_ -match '^AIBUDGET: ' } | Select-Object -Last 1)
    $m = [regex]::Match("$line", 'AIBUDGET: (\w+) .*? n=(\d+) \(alive ([\d.]+) mean.*?frame_mean=([\d.]+) p95=([\d.]+) .*?ai_ms=([\d.]+)')
    if ($m.Success) { $row = [pscustomobject]@{ Round = $r; N = $n; Verdict = $m.Groups[1].Value; Alive = [double]$m.Groups[3].Value; Mean = [double]$m.Groups[4].Value; P95 = [double]$m.Groups[5].Value; Ai = [double]$m.Groups[6].Value } }
    else { $row = [pscustomobject]@{ Round = $r; N = $n; Verdict = "NORUN"; Alive = [double]::NaN; Mean = [double]::NaN; P95 = [double]::NaN; Ai = [double]::NaN } }
    $rows += $row
    "$r`tN$n`t$n`t$($row.Verdict)`t$($row.Alive)`t$($row.Mean)`t$($row.P95)`t$($row.Ai)`t$("$line".Trim())" | Add-Content (Join-Path $Out "runs.tsv")
    Write-Host "   $("$line".Trim())"
  }
}
function Avg($n, $f) { $v = @($rows | Where-Object { $_.N -eq $n -and -not [double]::IsNaN($_.$f) }); if ($v.Count -eq $Rounds) { return ($v | Measure-Object $f -Average).Average } else { return [double]::NaN } }
$a140 = Avg 140 "Alive"; $a200 = Avg 200 "Alive"; $m140 = Avg 140 "Mean"; $m200 = Avg 200 "Mean"; $p140 = Avg 140 "P95"; $p200 = Avg 200 "P95"
$sum = @("C20_SOLDIERCAP_V2 $stamp (PC row Tue 15 Dec 2026)  rounds=$Rounds  7 full squads (AIBUDGET_UNSC_SQUADS=21)  bars at n=200: frame_mean <= $MeanBarMs ms, p95 <= $P95BarMs ms")
$sum += ("n=140: alive {0:0} frame_mean {1:0.00} p95 {2:0.00} ms | n=200: alive {3:0} frame_mean {4:0.00} p95 {5:0.00} ms | 200 - 140: {6:+0.00;-0.00} ms mean, {7:+0.00;-0.00} ms p95" -f $a140, $m140, $p140, $a200, $m200, $p200, ($m200 - $m140), ($p200 - $p140))
$bad = @($rows | Where-Object { $_.Verdict -in @("VOID", "NORUN") })
$code = 0
if ($bad.Count -or [double]::IsNaN($m200) -or [double]::IsNaN($m140)) { $v = "INCOMPLETE: $($bad.Count) VOID/NORUN run(s); rerun in a quiet window"; $code = 3 }
elseif (-not ($a200 -ge 170 -and $a200 -ge $a140 + 40)) { $v = "INCOMPLETE (red control): the 200 arm held {0:0} alive vs {1:0}: the arms did not differ" -f $a200, $a140; $code = 3 }
elseif ($m200 -le $MeanBarMs -and $p200 -le $P95BarMs) { $v = "PASS: 200 holds 120 fps mean and 60 fps p95 -> the ceiling unlocks: drawadmit c20_pass true (200)" }
else {
  $why = @(); if ($m200 -gt $MeanBarMs) { $why += ("frame_mean {0:0.00} > {1} ms" -f $m200, $MeanBarMs) }; if ($p200 -gt $P95BarMs) { $why += ("p95 {0:0.00} > {1} ms" -f $p200, $P95BarMs) }
  $v = "FAIL: " + ($why -join ", ") + " -> the ceiling stays locked at 140"; $code = 1
}
$sum += "verdict: $v"
if ($Apply -and $code -eq 0) {
  $t = Get-Content $DJ -Raw
  $t2 = [regex]::Replace($t, '("c20_pass"\s*:\s*)false\b', '${1}true')
  if ($t2 -ne $t) { [System.IO.File]::WriteAllText($DJ, $t2); $sum += "APPLIED: data/v70/drawadmit.json values.c20_pass false -> true: the survival ceiling is now total_max_c20 (git diff below; commit with this SUMMARY)"; & git -C $Root --no-pager diff -- data/v70/drawadmit.json }
  else { $sum += "APPLY: c20_pass was not false in data/v70/drawadmit.json: nothing changed" }
} elseif ($Apply) { $sum += "APPLY skipped: the row did not pass" }
$sum += "exit $code (0 pass: unlock, 1 fail: stays 140, 3 incomplete)"
$sum | Set-Content (Join-Path $Out "SUMMARY.txt") -Encoding utf8
$sum | ForEach-Object { Write-Host $_ }
exit $code
