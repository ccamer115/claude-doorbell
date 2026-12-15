# AA1 (15 Dec 2026): n09/n10 PC repro row with a per-tick recorder. Fiction: a video game.
# Trebuchet (vulture), Crossbow (falcon), Ballista (hawk), Moth (banshee); Space tap/hold on the parked map craft and on a pad-bought craft;
# contactcap_v70 ON and OFF. One console, one Godot at a time. Results: logs_aa1\<craft>_<arm>_<on|off>.log + logs_aa1\SUMMARY.txt
param([string]$Godot = $env:GODOT, [string]$At = "", [string[]]$Craft = @("vulture","falcon","hawk","banshee"), [string[]]$Arms = @("spacetap","spacehold","buytap","buyhold"))
if (-not $Godot) { $Godot = "godot" }
$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force logs_aa1 | Out-Null
$env:REACH_SURVCLEAR_V67 = "off"; $env:W2REC = "1"
if ($At) { $env:W2_AT = $At } else { Remove-Item Env:W2_AT -ErrorAction SilentlyContinue }
$sum = @("AA1 summary $(Get-Date -Format s)  W2_AT='$At'")
$fail = 0
foreach ($c in $Craft) { foreach ($a in $Arms) { foreach ($s in @("on","off")) {
  $env:REACH_CONTACTCAP_V70 = $s
  $log = "logs_aa1\${c}_${a}_${s}.log"
  Write-Host "=== $c $a contactcap $s"
  $p = Start-Process -FilePath $Godot -ArgumentList @("--headless","--path",".","--script","res://tests/v68moth/gauge_moth.gd","--","--craft=$c","--hz=60","--arms=$a") -RedirectStandardOutput $log -RedirectStandardError "$log.err" -NoNewWindow -PassThru
  if (-not $p.WaitForExit(900000)) { $p.Kill(); $sum += "--- $c $a $s TIMEOUT"; $fail++; continue }
  $rows = Select-String -Path $log -Pattern '^(CONTACTCAP|MOTHFLY .*: (PASS|FAIL)|W2REC placed)' | ForEach-Object { $_.Line }
  if ($s -eq "on" -and ($rows -match 'FAIL')) { $fail++ }
  $sum += "--- $c $a contactcap $s"; $sum += $rows
  # keep only the recorder lines (raw logs are big)
  Select-String -Path $log -Pattern '^(W2REC|W2TRACE|CONTACTCAP|MOTHFLY)' | ForEach-Object { $_.Line } | Set-Content "logs_aa1\${c}_${a}_${s}.rec.txt"
}}}
Remove-Item Env:REACH_CONTACTCAP_V70 -ErrorAction SilentlyContinue
$sum | Set-Content logs_aa1\SUMMARY.txt
$sum | Write-Host
Write-Host "Send logs_aa1\SUMMARY.txt and the .rec.txt files (not the raw .log files)."
exit ([int]($fail -gt 0))
