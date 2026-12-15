<#
PC_FLIGHTFEEL.ps1 - H4 (REFILL 18, 15 Dec 2026): one flight-feel run for the 9 craft stallreview_v70 changed (COSTA_CALLS_1215 STALLTABLE,
Costa's verdicts 01:52Z) + the Moth's HOVER -> FLIGHT entry. Fiction: a video game. Claude2 cloud, 15 Dec.
Run from the game tree root (11273cdc + REVIEW_STACK v6 + STALLREVIEW diff + H4 tests diff; FLYINALT diff for row FI).
One Godot at a time: rows run one after another (~25-40 min for ALL on the PC).

  RUN_FLIGHTFEEL.bat                       (all rows; GODOT env or -Godot <Godot_v4.7.2 console exe>)
  ... -List | -Preflight | -Only LANCE,MOTH | -Craft sabre,banshee | -NoReds

Judged per row: the ON arm exits 0 and prints "STALLFLIGHT-<ARM>...: PASS", the speed table the GAME set (STALLFLIGHT-TABLE line: maximum /
boostMaximum) equals Costa's verdict, and each JUDGE number sits in its window. REF numbers are the cloud run's (stand-in model, same flight
code): printed beside the PC's, never a verdict ("DIFF" when > 25 % apart: worth a look). Every red arm must FAIL (RED-NO-BITE = FAIL).
Exit: 0 = no FAIL / TIMEOUT, 1 = at least one, 2 = bad arguments. Out: logs_flightfeel\<stamp>\results.json (+ one log per arm).
#>
param(
  [string]$Godot = $env:GODOT,
  [string[]]$Only = @(),
  [string[]]$Craft = @(),
  [switch]$List,
  [switch]$NoReds,
  [switch]$Preflight,
  [double]$WatchdogScale = 1.0
)
$ErrorActionPreference = "Stop"
$Only = @($Only | ForEach-Object { $_ -split "[, ]+" } | Where-Object { $_ })
$Craft = @($Craft | ForEach-Object { $_ -split "[, ]+" } | Where-Object { $_ })
$Root = (Get-Location).Path
if (-not $List -and -not $Preflight -and [string]::IsNullOrEmpty($Godot)) { Write-Host "Give -Godot <Godot_v4.7.2 console exe> (or set GODOT)."; exit 2 }

$SF = "tests/v69stallflight/stallflight.gd"
function GA([string]$script, [string[]]$a = @(), [hashtable]$e = @{}, [string[]]$pre = @("--headless", "--fixed-fps", "60")) {
  return @{ Args = ($pre + @("--path", ".", "--script", "res://$script") + $(if ($a.Count) { @("--") + $a } else { @() })); Env = $e } }
function SFA([string]$arm, [string]$craft, [string[]]$more = @(), [hashtable]$e = @{}) { return (GA $SF (@("--arm=$arm", "--craft=$craft", "--table") + $more) $e) }
# a number to read from the ON log: Rx has one capture group. Judge = window [Lo, Hi] decides; Ref = the cloud figure, printed only.
function NumJ([string]$name, [string]$rx, [double]$lo, [double]$hi) { return @{ Name = $name; Rx = $rx; Lo = $lo; Hi = $hi; Judge = $true } }
function NumR([string]$name, [string]$rx, [double]$ref, [string]$unit) { return @{ Name = $name; Rx = $rx; Ref = $ref; Unit = $unit; Judge = $false } }
function Row($id, $craft, $title, $on, $reds = @(), $want = "", $nums = @(), $needs = @(), $min = 12, $kind = "judge", $note = "") {
  return [pscustomobject]@{ Id = $id; Craft = $craft; Title = $title; On = $on; Reds = $reds; Want = $want; Nums = $nums; Needs = $needs; Min = $min; Kind = $kind; Note = $note } }
function Man($id, $craft, $title, $note) { return (Row $id $craft $title $null @() "" @() @() 0 "manual" $note) }

$RXMAX = "STALLFLIGHT-TABLE\[[a-z_]+\]: maximum ([0-9.]+)"
$RXBST = "STALLFLIGHT-TABLE\[[a-z_]+\]: maximum [0-9.]+ boostMaximum ([0-9.]+)"
$RXTOP = "TOP-REACH .*?: ([0-9]+) m/s of the table's"
$RXVS = "CLIMB-RECOVER .*\(stall speed ([0-9.]+)\)"
$RXVSP = "CLIMB-STALL .*\(stall speed ([0-9.]+) m/s\)"
$RXTST = "CLIMB-STALL the wing stalled after ([0-9.]+) s"
$RXLOST = "CLIMB-RECOVER .*height lost from the top ([0-9]+) m"
$RXLOSTP = "CLIMB-PILOT-OUT .*height lost from the top of the climb ([0-9]+) m"
$RXDIVE = "DIVE-GAIN .*30 deg dive ([0-9]+) m/s"
$RXNSV = "NOSTOP-MOVING .*lowest airspeed ([0-9]+) m/s"
$RXNSL = "NOSTOP-STALL .*came down ([0-9]+) m"

# Costa's verdicts 01:52Z (COSTA_CALLS_1215/in/COSTA_STALLTABLE_VERDICTS_0152Z.md) + the stall each craft flies (STALLREVIEW README: 28 % re-derived
# for Bombard/Dragonfly/Hawkmoth, own 75 Lance, 44 Moth (jetstall), 50 Drawbridge (dbstall50), 40 Trebuchet/Crossbow/Ballista (stallpair)).
# Cloud refs: 15 Dec ~04Z, 11273cdc+v6+STALLREVIEW, stand-in model, headless 60 Hz.
$C = @(
 @{ K = "LANCE";      Id = "sabre";      Name = "Lance";      Top = 260; Shift = 300; Vs = 75;   Climb = 37.6; Lost = 1022; Dive = 293; NsV = 68; NsL = 850;  Hover = $false }
 @{ K = "BOMBARD";    Id = "bombard";    Name = "Bombard";    Top = 220; Shift = 250; Vs = 62.2; Climb = 32.3; Lost = 949;  Dive = 259; NsV = 44; NsL = 491;  Hover = $false }
 @{ K = "MOTH";       Id = "banshee";    Name = "Moth";       Top = 280; Shift = 320; Vs = 44;   Climb = 44.2; Lost = 874;  Dive = 309; NsV = 42; NsL = 646;  Hover = $true }
 @{ K = "DRAGONFLY";  Id = "seraph";     Name = "Dragonfly";  Top = 260; Shift = 300; Vs = 73.5; Climb = 37.6; Lost = 993;  Dive = 293; NsV = 69; NsL = 1085; Hover = $false }
 @{ K = "HAWKMOTH";   Id = "gigas";      Name = "Hawkmoth";   Top = 220; Shift = 250; Vs = 62.2; Climb = 31.8; Lost = 940;  Dive = 256; NsV = 59; NsL = 853;  Hover = $false }
 @{ K = "DRAWBRIDGE"; Id = "drawbridge"; Name = "Drawbridge"; Top = 160; Shift = 200; Vs = 50;   Climb = 34.6; Lost = 469;  Dive = 199; NsV = 47; NsL = 588;  Hover = $true }
 @{ K = "TREBUCHET";  Id = "vulture";    Name = "Trebuchet";  Top = 120; Shift = 120; Vs = 40;   Climb = 25.4; Lost = 419;  Dive = 158; NsV = 37; NsL = 428;  Hover = $true }
 @{ K = "CROSSBOW";   Id = "falcon";     Name = "Crossbow";   Top = 120; Shift = 160; Vs = 40;   Climb = 25.4; Lost = 474;  Dive = 158; NsV = 37; NsL = 427;  Hover = $true }
 @{ K = "BALLISTA";   Id = "hawk";       Name = "Ballista";   Top = 140; Shift = 180; Vs = 40;   Climb = 31.1; Lost = 444;  Dive = 178; NsV = 37; NsL = 468;  Hover = $true }
)
$OFF = @{ REACH_STALLREVIEW_V70 = "off" }
$ROWS = @(
 (Row "G0" "all" "stallreview static gauge (every verdict row, F1/F2/F3, rules)" (GA "tests/v70stallreview/g_stallreview.gd" @() @{} @("--headless")) @((GA "tests/v70stallreview/g_stallreview.gd" @() $OFF @("--headless"))) "(?m)^STALLREVIEW: PASS" @() @("tests/v70stallreview/g_stallreview.gd") 5)
)
foreach ($c in $C) {
  $t = @((NumJ "table top" $RXMAX ($c.Top - 0.5) ($c.Top + 0.5)), (NumJ "table Shift top" $RXBST ($c.Shift - 0.5) ($c.Shift + 0.5)))
  $k = $c.K; $id = $c.Id; $n = $c.Name
  $ROWS += (Row "$k-TOP" $id "$n top speed $($c.Top) (Shift $($c.Shift))" (SFA "topspeed" $id) @((SFA "topspeed" $id @() $OFF)) "" ($t + @((NumJ "settled top m/s" $RXTOP ($c.Top * 0.95) ($c.Top * 1.03)))) @($SF) 8 "judge" "red = stallreview off: the old table must not pass")
  $vsrx = $(if ($id -eq "drawbridge") { $RXVSP } else { $RXVS }); $lrx = $(if ($id -eq "drawbridge") { $RXLOSTP } else { $RXLOST })
  $ROWS += (Row "$k-CLIMB" $id "$n 75 deg climb: bleeds, stalls at $($c.Vs), recovers" (SFA "climb" $id) @() "" ($t + @((NumJ "stall speed m/s" $vsrx ($c.Vs - 1.0) ($c.Vs + 1.0)), (NumR "stalled after" $RXTST $c.Climb "s"), (NumR "height lost" $lrx $c.Lost "m"))) @($SF) 10)
  $ROWS += (Row "$k-DIVE" $id "$n 30 deg dive passes top, level does not" (SFA "dive" $id) @() "" ($t + @((NumR "dive speed" $RXDIVE $c.Dive "m/s"))) @($SF) 8)
  $ROWS += (Row "$k-NOSTOP" $id "$n throttle shut: never parks, stalls, comes down" (SFA "nostop" $id) @() "" ($t + @((NumR "lowest airspeed" $RXNSV $c.NsV "m/s"), (NumR "came down" $RXNSL $c.NsL "m"))) @($SF) 10)
  $ROWS += (Row "$k-HANDS" $id "$n 5 s hands off: no assist holds or moves the nose" (SFA "handsoff" $id) @() "" $t @($SF) 6)
  if ($id -ne "banshee") { $ROWS += (Row "$k-SHIFT" $id "$n Shift from a standstill ($(if ($c.Hover) { 'hover craft: kick to 80 % of stall, then dives' } else { 'fixed-wing: no kick' }))" (SFA "boost" $id) @() "" $t @($SF) 8) }   # the Moth boards in HOVER (NOHANDOVER) and has no hover boost: its Shift / entry is MOTH-ENTRY
}
$ROWS += @(
 (Row "MOTH-ENTRY" "banshee" "Moth HOVER -> FLIGHT: boards in HOVER, holds, Z, drops, pulls out" (SFA "mothentry" "banshee") @((SFA "mothentry" "banshee" @("--control=noz"))) "" @(
   (NumJ "table top" $RXMAX 279.5 280.5),
   (NumR "flying speed after Z" "MOTH-FLY flying speed ([0-9.]+) s after Z" 3.9 "s"),
   (NumR "level again after Z" "MOTH-FLY .*level again ([0-9.]+) s after Z" 11.6 "s"),
   (NumR "height the entry costs" "MOTH-FLY .* ([0-9]+) m under the hover height" 651 "m")) @($SF) 8 "judge" "red = Z never pressed. Also read the HOVER Shift + W note at the end of the log (boost ticks must be 0)")
 (Row "DB-REAL" "drawbridge" "Drawbridge in the real game, real keys (ri_stallflight sf_fly)" (GA "tests/v69stallflight/ri_stallflight.gd" @("--row=sf_fly") @{ REACH_DESERTRIM_V67 = "on" } @("--audio-driver", "Dummy")) @((GA "tests/v69stallflight/ri_stallflight.gd" @("--row=sf_fly", "--control=off") @{ REACH_DESERTRIM_V67 = "on" } @("--audio-driver", "Dummy"))) "" @() @("tests/v69stallflight/ri_stallflight.gd") 20 "judge" "windowed (real art); keep the window in focus")
 (Row "FI" "drawbridge" "Survival fly-in: starts 4,105 m over the ground (Costa 01:58Z, -40 %), enters flight" (GA "tests/v70flyinalt/g_flyinalt.gd" @("--arm=entry")) @((GA "tests/v70flyinalt/g_flyinalt.gd" @("--arm=entry", "--old", "--set=start_mps=20"))) "(?m)^FLYINALT-ENTRY: PASS" @(
   (NumJ "start height over the ground" "FLYINALT-ENTRY: PASS start ([0-9]+) m up" 4090 4120), (NumR "lowest speed on the way down" "FLYINALT-ENTRY: .*lowest ([0-9]+) m/s \(bar 0.8" 162 "m/s")) @("tests/v70flyinalt/g_flyinalt.gd") 10 "judge" "needs the FLYINALT diff")
 (Man "FEEL" "all" "Costa's hands (2 min a craft, pad spawn on the desert)" "Fly each of the 9: full lever to top (Lance 260, Bombard 220, Moth 280, Dragonfly 260, Hawkmoth 220, Drawbridge 160, Trebuchet 120, Crossbow 120, Ballista 140), then Shift (Trebuchet: push only, no speed past 120). Pull up hard until the stall and fly out of it. Say per craft: right / too slow / too fast / stalls too easily.")
 (Man "MOTH-HAND" "banshee" "Moth HOVER -> FLIGHT by hand" "Board the Moth on the pad: HOVER (Z for FLIGHT). Shift + W in HOVER: no boost. Climb ~300 m, Z: it drops nose-first, ~4 s to flying speed, level again by ~12 s if you pull gently from ~105 m/s. Cloud note: W in HOVER tilts the nose ~60 deg down and keeps sinking after you let go; say if that feels wrong.")
)

$sel = $ROWS | Where-Object { $r = $_; ($Only.Count -eq 0 -or @($Only | Where-Object { $r.Id -eq $_ -or $r.Id.StartsWith("$_-") }).Count -gt 0) -and ($Craft.Count -eq 0 -or $Craft -contains $r.Craft -or $r.Craft -eq "all") }
if ($List) { $sel | ForEach-Object { "{0,-17} {1,-6} {2}" -f $_.Id, $_.Kind, $_.Title }; exit 0 }
if ($Preflight) {
  foreach ($row in $sel) { if ($row.Kind -eq "manual") { continue }
    $miss = @($row.Needs | Where-Object { -not (Test-Path (Join-Path $Root $_)) })
    if ($miss.Count) { "{0,-17} WILL SKIP: missing {1}" -f $row.Id, ($miss -join ', ') } else { "{0,-17} ready" -f $row.Id } }
  exit 0 }
if (-not $sel) { Write-Host "No rows for -Only $($Only -join ',') -Craft $($Craft -join ',')"; exit 2 }

$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMdd_HHmmss")
$LogDir = Join-Path $Root (Join-Path "logs_flightfeel" $stamp)
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null

function Run-Arm($arm, [int]$min, [string]$log) {
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName = $Godot; $psi.WorkingDirectory = $Root
  if ($PSVersionTable.PSVersion.Major -ge 7) { foreach ($a in $arm.Args) { [void]$psi.ArgumentList.Add([string]$a) } }
  else { $psi.Arguments = (($arm.Args | ForEach-Object { $x = [string]$_; if ($x -eq "" -or $x -match '[\s"]') { '"' + ($x -replace '"', '\"') + '"' } else { $x } }) -join " ") }   # Windows PowerShell 5.1
  $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true; $psi.UseShellExecute = $false
  foreach ($k in $arm.Env.Keys) { $psi.Environment[$k] = [string]$arm.Env[$k] }
  $p = [System.Diagnostics.Process]::Start($psi)
  $o = $p.StandardOutput.ReadToEndAsync(); $e = $p.StandardError.ReadToEndAsync()
  $done = $p.WaitForExit([int]([Math]::Max(1, $min) * 60000 * $WatchdogScale))
  if (-not $done) { try { if ($PSVersionTable.PSVersion.Major -ge 7) { $p.Kill($true) } else { & taskkill /T /F /PID $p.Id | Out-Null } } catch {} ; $p.WaitForExit() }
  $text = "$($o.Result)`n$($e.Result)"
  ("# " + $Godot + " " + ($arm.Args -join " ") + "`n# env " + (($arm.Env.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join " ") + "`n" + $text) | Set-Content -Path $log -Encoding utf8
  return @{ Timeout = (-not $done); Code = $(if ($done) { $p.ExitCode } else { -1 }); Text = $text }
}
# one arm judged: exit 0, the gauge's own PASS line (STALLFLIGHT-<ARM>...: PASS or the row's Want), every JUDGE number in its window
function Judge($r, $row) {
  $why = @(); $nums = @()
  if ($r.Timeout) { return @{ Ok = $false; Why = @("timeout"); Nums = @() } }
  if ($r.Code -ne 0) { $why += "exit $($r.Code)" }
  $want = $(if ($row.Want) { $row.Want } else { "(?m)^STALLFLIGHT-[A-Z_]+(\[[a-z_]+\])?: PASS" })
  if ($r.Text -notmatch $want) { $why += "pass line not printed" }
  if ($r.Text -match "(?m)^STALLFLIGHT-[A-Z_]+(\[[a-z_]+\])?: SKIP") { $why += "the test SKIPPED (" + ([regex]::Match($r.Text, "(?m)^STALLFLIGHT-.*SKIP.*$").Value.Trim()) + ")" }
  foreach ($n in $row.Nums) {
    $m = [regex]::Match($r.Text, $n.Rx)
    $v = $(if ($m.Success) { [double]$m.Groups[1].Value } else { $null })
    if ($n.Judge) {
      $ok = ($null -ne $v) -and $v -ge $n.Lo -and $v -le $n.Hi
      if (-not $ok) { $why += "$($n.Name) $(if ($null -eq $v) { 'not printed' } else { $v }) not in [$($n.Lo), $($n.Hi)]" }
      $nums += [ordered]@{ name = $n.Name; value = $v; lo = $n.Lo; hi = $n.Hi; verdict = $(if ($ok) { "PASS" } else { "FAIL" }) }
    } else {
      $d = $(if ($null -ne $v -and $n.Ref -ne 0) { [Math]::Abs($v - $n.Ref) / [Math]::Abs($n.Ref) } else { $null })
      $nums += [ordered]@{ name = $n.Name; value = $v; cloud_ref = $n.Ref; unit = $n.Unit; verdict = $(if ($null -eq $v) { "NOT-PRINTED" } elseif ($d -gt 0.25) { "DIFF" } else { "REF" }) }
    }
  }
  return @{ Ok = ($why.Count -eq 0); Why = $why; Nums = $nums }
}

$res = @(); $bad = 0; $cnt = @{}
foreach ($row in $sel) {
  $o = [ordered]@{ id = $row.Id; craft = $row.Craft; title = $row.Title; verdict = ""; detail = ""; numbers = @(); reds = @(); logs = @(); note = $row.Note }
  if ($row.Kind -eq "manual") { $o.verdict = "MANUAL"; Write-Host ("[MANUAL ] {0} {1}: {2}" -f $row.Id, $row.Title, $row.Note); $res += $o; $cnt["MANUAL"]++; continue }
  $miss = @($row.Needs | Where-Object { -not (Test-Path (Join-Path $Root $_)) })
  if ($miss.Count) { $o.verdict = "SKIP"; $o.detail = "missing $($miss -join ', ')"; Write-Host ("[SKIP   ] {0} {1}: {2}" -f $row.Id, $row.Title, $o.detail); $res += $o; $cnt["SKIP"]++; continue }
  Write-Host ("[RUN    ] {0} {1} ..." -f $row.Id, $row.Title)
  $l = Join-Path $LogDir "$($row.Id)_on.txt"; $o.logs += $l
  $r = Run-Arm $row.On $row.Min $l
  $j = Judge $r $row
  $o.numbers = $j.Nums
  if ($r.Timeout) { $o.verdict = "TIMEOUT"; $o.detail = "on arm passed the watchdog" }
  elseif (-not $j.Ok) { $o.verdict = "FAIL"; $o.detail = ($j.Why -join "; ") }
  else {
    $o.verdict = "PASS"; $i = 0
    if (-not $NoReds) { foreach ($red in $row.Reds) {
      $i++; $rl = Join-Path $LogDir "$($row.Id)_red$i.txt"; $o.logs += $rl
      $rr = Run-Arm $red $row.Min $rl
      $rj = Judge $rr $row
      $what = (($red.Env.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) + @($red.Args | Where-Object { $_ -like "--control=*" -or $_ -like "--old" -or $_ -like "--set=*" })) -join " "
      if ($rr.Timeout) { $o.verdict = "TIMEOUT"; $o.reds += [ordered]@{ red = $what; verdict = "TIMEOUT" } }
      elseif ($rj.Ok) { $o.verdict = "FAIL"; $o.reds += [ordered]@{ red = $what; verdict = "RED-NO-BITE" } }
      else { $o.reds += [ordered]@{ red = $what; verdict = "FAILS-AS-IT-MUST"; why = ($rj.Why -join "; ") } } } }
  }
  if ($o.verdict -in @("FAIL", "TIMEOUT")) { $bad++ }
  $cnt[$o.verdict]++
  $nt = ($o.numbers | ForEach-Object { if ($_.Contains("cloud_ref")) { "$($_.name) $($_.value) (cloud $($_.cloud_ref))$(if ($_.verdict -eq 'DIFF') { ' DIFF' })" } else { "$($_.name) $($_.value)" } }) -join ", "
  Write-Host ("[{0}] {1} {2}{3}{4}" -f $o.verdict.PadRight(7), $row.Id, $nt, $(if ($o.detail) { " | " + $o.detail } else { "" }), $(if ($o.reds.Count) { " | reds: " + (($o.reds | ForEach-Object { $_.verdict }) -join ",") } else { "" }))
  $res += $o
}
$summary = [ordered]@{ run = "H4 PC_FLIGHTFEEL"; utc = $stamp; tree = $Root; godot = $Godot; counts = $cnt; exit = $(if ($bad -gt 0) { 1 } else { 0 }); rows = $res }
$json = Join-Path $LogDir "results.json"
$summary | ConvertTo-Json -Depth 6 | Set-Content -Path $json -Encoding utf8
Write-Host ""
Write-Host ("SUMMARY: " + (($cnt.GetEnumerator() | Sort-Object Name | ForEach-Object { "$($_.Name) $($_.Value)" }) -join ", "))
Write-Host "results: $json"
exit $(if ($bad -gt 0) { 1 } else { 0 })
