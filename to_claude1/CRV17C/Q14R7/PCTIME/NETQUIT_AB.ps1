<#
NETQUIT_AB.ps1 - N1 x-netquit as ONE command, red included (PC HEAD 11273cdc carries tests/v70netquit). Fiction: a video game. Claude2 cloud, 15 Dec.
Host-alone LAN survival boots and quits N times; every quit must exit 0 (quit_clear empties the statics on tree_exiting).
Red: tests/v70netquit/red_noclear.patch (never hook the clear) is applied IN PLACE, the quits must crash (exit != 0), then the patch is
reverted on every exit path and git must show fps/systems/quit_clear.gd clean again.

  powershell -ExecutionPolicy Bypass -File NETQUIT_AB.ps1 [-Runs 3] [-RedRuns 2] [-Godot <console exe>] [-Bash <git bash>] [-NoRed]

Judged on nq.sh's own NETQUIT PASS/FAIL line (nq.sh itself always exits 0).
Exit 0 = ON every run exit 0 AND the red crashed; 1 = ON failed or the red did not bite; 2 = setup (quit_clear.gd has local changes,
the patch does not apply, nq.sh missing); 3 = restore failed (fix by hand: git checkout fps/systems/quit_clear.gd).
Expected (measured in the cloud on 11273cdc): ON 3/3 rc 0; red 2/2 crash (on Windows 0xC0000005 per C1).
Logs: logs/nq_pcon_<i>.txt, logs/nq_pcred_<i>.txt, and logs_netquit_ab\<stamp>\SUMMARY.txt.
#>
param([int]$Runs = 3, [int]$RedRuns = 2, [string]$Godot = $env:GODOT, [string]$Bash = "C:\Program Files\Git\bin\bash.exe", [switch]$NoRed)
$ErrorActionPreference = "Stop"
$Root = (Get-Location).Path
$Patch = "tests/v70netquit/red_noclear.patch"; $Target = "fps/systems/quit_clear.gd"
if (-not (Test-Path (Join-Path $Root "tests/v70netquit/nq.sh"))) { Write-Host "Run from the game tree root (tests/v70netquit/nq.sh not found)."; exit 2 }
if (-not (Test-Path $Bash)) { Write-Host "Git Bash not found at $Bash (-Bash <path>)."; exit 2 }
if ([string]::IsNullOrEmpty($Godot)) { Write-Host "Give -Godot <Godot_v4.7.2 console exe> (or set GODOT)."; exit 2 }
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMdd_HHmmss")
$Out = Join-Path $Root (Join-Path "logs_netquit_ab" $stamp); New-Item -ItemType Directory -Force -Path $Out | Out-Null

function NQ([string]$label, [int]$n) {
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName = $Bash; $psi.WorkingDirectory = $Root; $psi.UseShellExecute = $false; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
  $psi.Arguments = "tests/v70netquit/nq.sh $label $n"
  $psi.Environment["GODOT"] = $Godot
  foreach ($k in @($psi.Environment.Keys | Where-Object { $_ -like "REACH_*_CONTROL" })) { [void]$psi.Environment.Remove($k) }
  Write-Host "[run] nq.sh $label $n ..."
  $p = [System.Diagnostics.Process]::Start($psi)
  $o = $p.StandardOutput.ReadToEndAsync(); $e = $p.StandardError.ReadToEndAsync(); $p.WaitForExit()
  $text = "$($o.Result)`n$($e.Result)"; $text | Set-Content (Join-Path $Out "$label.txt") -Encoding utf8
  # nq.sh always exits 0: its verdict is the line "NETQUIT <label> PASS|FAIL clean n/m exit codes: ..." (no line = FAIL)
  $m = [regex]::Match($text, "(?m)^NETQUIT $label (PASS|FAIL) .*$")
  $last = $(if ($m.Success) { $m.Value.Trim() } else { "no NETQUIT line (nq.sh exit $($p.ExitCode))" })
  Write-Host "   $last"
  return @{ Code = $(if ($m.Success -and $m.Groups[1].Value -eq "PASS") { 0 } else { 1 }); Last = $last }
}

& git -C $Root diff --quiet -- $Target
if ($LASTEXITCODE -ne 0) { Write-Host "SETUP: $Target has local changes: restore it first."; exit 2 }
$sum = @("NETQUIT_AB $stamp  runs=$Runs redruns=$RedRuns")
$code = 0
if ($Runs -le 0) { $sum += "ON: skipped (-Runs 0, red only)"; $on = @{ Code = 0; Last = "" } } else { $on = NQ "pcon" $Runs }
if ($Runs -le 0) { }
elseif ($on.Code -eq 0) { $sum += "ON: PASS, $Runs/$Runs quits exit 0 ($($on.Last))" } else { $sum += "ON: FAIL ($($on.Last))"; $code = 1 }
if (-not $NoRed) {
  & git -C $Root apply --check $Patch
  if ($LASTEXITCODE -ne 0) { $sum += "RED: SETUP the red patch does not apply on this tree"; $code = [Math]::Max($code, 2) }
  else {
    try {
      & git -C $Root apply $Patch
      $red = NQ "pcred" $RedRuns
      if ($red.Code -ne 0) { $sum += "RED: bites as it must ($($red.Last))" } else { $sum += "RED-NO-BITE: with the clear never hooked the quits still exit 0"; $code = [Math]::Max($code, 1) }
    } finally {
      & git -C $Root apply -R $Patch 2>$null
      & git -C $Root diff --quiet -- $Target
      if ($LASTEXITCODE -ne 0) { $sum += "RESTORE FAILED: run git checkout $Target"; $code = 3 } else { $sum += "restored: $Target clean in git" }
    }
  }
} else { $sum += "red skipped (-NoRed)" }
$sum += "exit $code (0 pass + red bites, 1 fail or red no bite, 2 setup, 3 restore failed)"
$sum | Set-Content (Join-Path $Out "SUMMARY.txt") -Encoding utf8
$sum | ForEach-Object { Write-Host $_ }
exit $code
