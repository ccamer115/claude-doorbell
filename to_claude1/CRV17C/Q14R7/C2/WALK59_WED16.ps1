<#
WALK59_WED16.ps1 - the Wed 16 Dec 2026 PC walk check for objectives_v59 + rungpreset_v59 (REFILL 13 C2). Fiction: a video game.
Claude2 cloud, 14 Dec. Run from the game tree root (PC main + tonight's stack). One Godot at a time: arms run one after another.

  powershell -ExecutionPolicy Bypass -File WALK59_WED16.ps1 -Godot C:\path\Godot_v4.7.2-stable_win64_console.exe
  ... -ApplyOn     on GREEN only, also runs: git apply C2_walk59_ON_on_v3_A4_B4B6.diff (both switches ON + swreg gauge/red)
  ... -List        print the arms, run nothing

Arms (both switches forced on by env REACH_OBJECTIVES_V59=on / REACH_RUNGPRESET_V59=on; every other REACH_*_CONTROL cleared):
  R1 test_rung DATA                       must PASS      red: --control=empty  must FAIL
  R2 test_rung LIVE  (real Spirit hangar)  must PASS      red: --control=empty  must FAIL
  O1 test_objectives GOAL (60 s fight)      must PASS      red: --control=nogoal must FAIL
  O2 test_objectives DESTROY (<= 240 s)     must PASS      red: --control=nodamage must FAIL
An ON arm passes only when it exits 0 AND prints "RUNG4: PASS" / "OBJECTIVES59: PASS".
A red that passes = RED-NO-BITE = RED; a red that saw no soldiers = BLIND (it proves nothing). A timeout or a watchdog = RED (read the log).
BLIND: the arm saw no soldiers at all ("0 UNSC in 0 squads", "0 Covenant squads", "SQUAD_SPAWN n=0"): the cloud's result on 14 Dec (no ship
or soldier art, no native .so). On the PC that means the tree is missing art or bin\*.dll: fix the tree and rerun; it is not a verdict.

Final line: WALK59: GREEN | RED | BLIND. Exit 0 = GREEN, 1 = RED, 3 = BLIND, 2 = bad arguments.
GREEN -> flip both ON (C2_walk59_ON_on_v3_A4_B4B6.diff, or -ApplyOn) and add the two PLAY_SAFE lines in PLAY_SAFE_lines_walk59.txt.
RED   -> both stay OFF; retire after the demo (Mon 28 Dec row). Send back logs_walk59\<stamp>\ (results.tsv + the RED arm's log).
Logs: logs_walk59\<stamp>\ under the tree root.
#>
param(
  [string]$Godot = $env:GODOT,
  [switch]$ApplyOn,
  [switch]$List,
  [int]$TimeoutMin = 20
)
$ErrorActionPreference = "Stop"
$env:POWERSHELL_TELEMETRY_OPTOUT = "1"
$Root = (Get-Location).Path
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$OnDiff = Join-Path $Here "C2_walk59_ON_on_v3_A4_B4B6.diff"

$RUNG = "tests/v59/mapb/test_rung.gd"
$OBJ = "tests/v59/mapb/test_objectives.gd"
# Id, script, args, kind (on|red), pass text, timeout minutes
$ARMS = @(
  @{ Id = "R1";     Script = $RUNG; Args = @("--arm=DATA");                         Kind = "on";  Want = "RUNG4: PASS";        Min = 5 },
  @{ Id = "R1-red"; Script = $RUNG; Args = @("--arm=DATA", "--control=empty");      Kind = "red"; Want = "RUNG4: PASS";        Min = 5 },
  @{ Id = "R2";     Script = $RUNG; Args = @("--arm=LIVE");                         Kind = "on";  Want = "RUNG4: PASS";        Min = 10 },
  @{ Id = "R2-red"; Script = $RUNG; Args = @("--arm=LIVE", "--control=empty");      Kind = "red"; Want = "RUNG4: PASS";        Min = 10 },
  @{ Id = "O1";     Script = $OBJ;  Args = @("--arm=GOAL");                         Kind = "on";  Want = "OBJECTIVES59: PASS"; Min = 10 },
  @{ Id = "O1-red"; Script = $OBJ;  Args = @("--arm=GOAL", "--control=nogoal");     Kind = "red"; Want = "OBJECTIVES59: PASS"; Min = 10 },
  @{ Id = "O2";     Script = $OBJ;  Args = @("--arm=DESTROY");                      Kind = "on";  Want = "OBJECTIVES59: PASS"; Min = $TimeoutMin },
  @{ Id = "O2-red"; Script = $OBJ;  Args = @("--arm=DESTROY", "--control=nodamage"); Kind = "red"; Want = "OBJECTIVES59: PASS"; Min = $TimeoutMin }
)
$BLIND_RE = "0 UNSC in 0 squads|O-GOAL 0 Covenant squads|SQUAD_SPAWN n=0 "

if ($List) {
  foreach ($a in $ARMS) { Write-Host ("{0,-7} {1,-4} {2} -- {3}" -f $a.Id, $a.Kind, $a.Script, ($a.Args -join " ")) }
  exit 0
}
if ([string]::IsNullOrEmpty($Godot) -or -not (Test-Path $Godot)) { Write-Host "Give -Godot <Godot_v4.7.2 console exe> (or set GODOT)."; exit 2 }
foreach ($f in @($RUNG, $OBJ, "data/v59/mapb.json")) {
  if (-not (Test-Path (Join-Path $Root $f))) { Write-Host "Run from the game tree root: $f not found under $Root"; exit 2 }
}

$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMdd_HHmmss") + "Z"
$Out = Join-Path $Root (Join-Path "logs_walk59" $stamp)
New-Item -ItemType Directory -Force -Path $Out | Out-Null
$tsv = Join-Path $Out "results.tsv"
"id`tkind`texit`tpass_text`tblind`tverdict`tsecs`tlog" | Set-Content -Path $tsv -Encoding UTF8

# Env: both switches on, every leaked *_CONTROL cleared (kept to restore after).
$saved = @{}
foreach ($k in @([Environment]::GetEnvironmentVariables().Keys)) {
  if ($k -like "REACH_*_CONTROL" -or $k -eq "REACH_OBJECTIVES_V59" -or $k -eq "REACH_RUNGPRESET_V59") { $saved[$k] = [Environment]::GetEnvironmentVariable($k) }
}
foreach ($k in $saved.Keys) { [Environment]::SetEnvironmentVariable($k, $null) }
$env:REACH_OBJECTIVES_V59 = "on"
$env:REACH_RUNGPRESET_V59 = "on"

$red = 0; $blind = 0
try {
  foreach ($a in $ARMS) {
    $log = Join-Path $Out ($a.Id + ".log")
    $err = Join-Path $Out ($a.Id + ".err.log")
    $argv = @("--headless", "--fixed-fps", "60", "--path", ".", "--script", ("res://" + $a.Script), "--") + $a.Args
    Write-Host ("[{0}] {1} {2} ..." -f (Get-Date).ToUniversalTime().ToString("HH:mm:ss"), $a.Id, ($a.Args -join " "))
    $t0 = Get-Date
    $p = Start-Process -FilePath $Godot -ArgumentList $argv -WorkingDirectory $Root -NoNewWindow -PassThru `
         -RedirectStandardOutput $log -RedirectStandardError $err
    $done = $p.WaitForExit($a.Min * 60 * 1000)
    if (-not $done) { try { $p.Kill() } catch {} ; $p.WaitForExit() }
    $secs = [int]((Get-Date) - $t0).TotalSeconds
    $code = if ($done) { $p.ExitCode } else { -1 }
    $text = ""
    if (Test-Path $log) { $text += (Get-Content -Raw -Path $log) }
    if (Test-Path $err) { $text += (Get-Content -Raw -Path $err) }
    $saw = [regex]::IsMatch($text, [regex]::Escape($a.Want))
    $isBlind = [regex]::IsMatch($text, $BLIND_RE)
    $watchdog = [regex]::IsMatch($text, "FAIL \(watchdog\)")
    if (-not $done) { $v = "TIMEOUT" }
    elseif ($a.Kind -eq "on") {
      if ($code -eq 0 -and $saw) { $v = "PASS" } elseif ($isBlind) { $v = "BLIND" } elseif ($watchdog) { $v = "WATCHDOG" } else { $v = "FAIL" }
    } else {
      # a red that saw no soldiers proves nothing: BLIND, not RED-BITES
      if ($code -eq 0 -or $saw) { $v = "RED-NO-BITE" } elseif ($isBlind) { $v = "BLIND" } elseif ($code -eq 1) { $v = "RED-BITES" } else { $v = "RED-ODD-EXIT" }
    }
    if ($v -eq "BLIND") { $blind++ }
    elseif ($v -ne "PASS" -and $v -ne "RED-BITES") { $red++ }
    $last = ($text -split "`r?`n" | Where-Object { $_ -match "^(RUNG4|OBJECTIVES59): " } | Select-Object -Last 1)
    ("{0}`t{1}`t{2}`t{3}`t{4}`t{5}`t{6}`t{7}" -f $a.Id, $a.Kind, $code, $saw, $isBlind, $v, $secs, $log) | Add-Content -Path $tsv -Encoding UTF8
    Write-Host ("    {0}  exit {1}  {2}s  {3}" -f $v, $code, $secs, $last)
  }
} finally {
  Remove-Item Env:REACH_OBJECTIVES_V59 -ErrorAction SilentlyContinue
  Remove-Item Env:REACH_RUNGPRESET_V59 -ErrorAction SilentlyContinue
  foreach ($k in $saved.Keys) { [Environment]::SetEnvironmentVariable($k, $saved[$k]) }
}

# BLIND wins over GREEN only; any real failure is RED.
if ($red -gt 0) { $final = "RED"; $rc = 1 } elseif ($blind -gt 0) { $final = "BLIND"; $rc = 3 } else { $final = "GREEN"; $rc = 0 }
Write-Host ""
Write-Host ("WALK59: {0} ({1} arms, {2} red, {3} blind) logs {4}" -f $final, $ARMS.Count, $red, $blind, $Out)
"WALK59: $final" | Add-Content -Path $tsv -Encoding UTF8
if ($final -eq "GREEN") {
  Write-Host "GREEN: flip both ON: git apply `"$OnDiff`"  and add the lines in PLAY_SAFE_lines_walk59.txt to PLAY_SAFE.bat"
  if ($ApplyOn) {
    & git apply $OnDiff
    if ($LASTEXITCODE -ne 0) { Write-Host "git apply FAILED (tree differs from v3 + A4): flip by hand: data/v59/mapb.json flags true + swreg defaults true"; exit 1 }
    Write-Host "Applied: objectives_v59 + rungpreset_v59 ON in data/v59/mapb.json, swreg default true + gauge/red."
  }
} elseif ($final -eq "RED") {
  Write-Host "RED: both stay OFF; retire after the demo. Send back $Out (results.tsv + the RED arm's log)."
} else {
  Write-Host "BLIND: no soldiers spawned (art or bin\*.dll missing in this tree). Fix the tree and rerun; no verdict."
}
exit $rc
