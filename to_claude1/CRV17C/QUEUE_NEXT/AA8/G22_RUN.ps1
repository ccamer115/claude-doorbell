# G22_RUN.ps1 (REFILL 35 AA8, Claude2 cloud, 15 Dec 2026): every unattended G22 PC row in ONE ordered run, stop on the first fail. Fiction: a video game.
# Run from the game tree root (G22 tree = 40c89b29 + v7d + v7e + v7f), quiet PC, nothing else running, one Godot at a time.
#   powershell -NoProfile -ExecutionPolicy Bypass -File G22_RUN.ps1 -Godot <console exe> -Kit <QUEUE_NEXT folder> [-From A05] [-Only A12] [-NoStop]
# -Kit = the copied CRV17C\QUEUE_NEXT folder (K4\rows, S4_MOTIONPOSE\dll, S4_MF_PCROWS, AA1). Rows whose files are not in the tree are SKIPPED (named in SUMMARY).
# Classes:  GATE = PASS/FAIL text; a fail STOPS the run.  READ = a measurement judged afterwards against R5/G22_PASS_CRITERIA.md;
#           it stops the run only when the row printed none of its result lines (the game did not boot or crashed).
#           DLL = CS1 build; a fail does not stop: the S4 cloud DLLs go into bin\ instead and SUMMARY says "NO SYMBOLS".
# Output: logs\G22_RUN\<stamp>\<id>_<name>.txt + SUMMARY.txt. On a stop: SUMMARY names the row, its flip line (R5) and the resume command.
param(
  [Parameter(Mandatory=$true)][string]$Godot,
  [Parameter(Mandatory=$true)][string]$Kit,
  [string]$From = "",
  [string]$Only = "",
  [switch]$NoStop,
  [string]$GitBash = "C:\Program Files\Git\bin\bash.exe"
)
$ErrorActionPreference = "Continue"
$GB = $GitBash
# BB8 (Windows dry-read): native output is UTF-8 (Godot, python); the process cwd must be the tree for cmd/bash/python children
try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false } catch { }
[Environment]::CurrentDirectory = (Get-Location).Path
$bad = @()
if (-not (Test-Path -LiteralPath $Godot)) { $bad += "Godot exe not found: $Godot" }
if (-not (Test-Path -LiteralPath $GB)) { $bad += "Git Bash not found: $GB (give -GitBash)" }
if (-not (Get-Command python -ErrorAction SilentlyContinue)) { $bad += "python not on PATH" }
if (-not (Test-Path -LiteralPath $Kit)) { $bad += "kit folder not found: $Kit" }
if (($Godot + $Kit) -match "'") { $bad += "Godot or kit path has a ' (breaks the bash quoting)" }
if ($bad.Count -gt 0) { $bad | ForEach-Object { Write-Host "G22_RUN PREFLIGHT FAIL: $_" }; exit 2 }
$GodotFwd = $Godot -replace '\\','/'
$K4 = Join-Path $Kit "K4\rows"
$MfDll = Join-Path $Kit "S4_MOTIONPOSE\dll"
$Stamp = Get-Date -Format "yyyyMMdd_HHmm"
$Out = Join-Path (Get-Location) ("logs\G22_RUN\" + $Stamp)
New-Item -ItemType Directory -Force -Path $Out | Out-Null
$Sum = Join-Path $Out "SUMMARY.txt"
"G22_RUN $Stamp godot=$Godot kit=$Kit from=$From only=$Only nostop=$NoStop" | Set-Content -Encoding UTF8 $Sum
$env:GODOT = $Godot

# bash -c gets ONE argument with no double quotes in it (Windows PowerShell 5.1 does not escape embedded " for native commands)
function Bash([string]$cmd) {
  if ($cmd.Contains('"')) { throw "Bash(): no double quotes allowed in: $cmd" }
  & $GB -c ("export GODOT='" + $GodotFwd + "'; " + $cmd)
}
# A .bat is run through a temp .cmd in %TEMP%: cmd /c strips the first and last quote when the bat path AND an argument are quoted
# (both have spaces here: "Project Reach - Installation 00", the OneDrive kit), so "& bat arg" breaks. Exit code comes back in $LASTEXITCODE.
function Run-Bat([string]$bat, [string[]]$batArgs) {
  if (-not (Test-Path -LiteralPath $bat)) { Write-Output ("RUNBAT MISSING " + $bat); $global:LASTEXITCODE = 9009; return }
  $q = @('"' + $bat + '"')
  foreach ($a in $batArgs) { if ($a.StartsWith("-")) { $q += $a } else { $q += ('"' + $a + '"') } }
  $tmp = Join-Path $env:TEMP ("g22_" + [guid]::NewGuid().ToString("N").Substring(0, 8) + ".cmd")
  $lines = @("@echo off", ('cd /d "' + (Get-Location).Path + '"'), ("call " + ($q -join " ")), "exit /b %errorlevel%")
  Set-Content -LiteralPath $tmp -Value $lines -Encoding Default
  & $env:ComSpec /d /c $tmp
  $rc = $LASTEXITCODE
  Remove-Item -LiteralPath $tmp -ErrorAction SilentlyContinue
  $global:LASTEXITCODE = $rc
}

# Each row: Id, Name, Min (GUESS), Class, Needs (paths that must exist, else SKIP), Run (scriptblock, output -> log),
#           Pass (regexes that must ALL match the log; a hashtable value = minimum match count), Fail (any match = FAIL), Flip (R5 line to set on a FAIL)
$Rows = @(
 @{Id="A01";Name="cs1_build_symbols";Min=5;Class="DLL";Needs=@("native\reach_soldier\build.sh","tests\v70crashsym\run.sh");
   Run={ Bash "bash native/reach_soldier/build.sh && python -I tools/v70/nativestamp/native_stamp.py stamp . reach_soldier --add --builder pc bin/reach_soldier.windows.template_debug.x86_64.dll bin/reach_soldier.windows.template_release.x86_64.dll" };
   Pass=@("CPPBUILD: PASS");Fail=@("CPPBUILD: FAIL");Flip="(none: S4 DLLs are copied in instead, no PDB for this cut)"},
 @{Id="A02";Name="row0_nativestamp";Min=2;Class="GATE";Needs=@("tools\v70\nativestamp\native_stamp.py");
   Run={ python -I tools/v70/nativestamp/native_stamp.py check . };
   Pass=@("NATIVESTAMP RESULT GREEN");Fail=@("NATIVESTAMP RESULT RED");Flip="(none: rebuild/restamp the DLLs; every native row is void until GREEN)"},
 @{Id="A03";Name="c27_tunebake";Min=5;Class="GATE";Needs=@("tools\v70\tunebake\tunebake.py");
   Run={ python -I tools/v70/tunebake/tunebake.py write $Godot; python -I tools/v70/tunebake/tunebake.py check $Godot };
   Pass=@("TUNEBAKE wrote","TUNEBAKE RESULT GREEN");Fail=@("TUNEBAKE RESULT RED");Flip="REACH_TUNEBAKE_V70=off (then commit nothing)"},
 @{Id="A04";Name="row15_golden_datalits";Min=10;Class="GATE";Needs=@("tests\golden\run_golden.py");
   Run={ python -I tests/golden/run_golden.py check };
   Pass=@(@{Re='(?m)^\[[a-z_]+\] PASS';N=6});Fail=@('(?m)^\[[a-z_]+\] FAIL');Flip="(none: STOP the cut, send the diff; R5 row 15)"},
 @{Id="A05";Name="row14_v70tier";Min=30;Class="GATE";Needs=@("ci\v70_tier.py");
   Run={ python -I ci/v70_tier.py -j 2 --out logs/tier };
   Pass=@("V70TIER RESULT GREEN");Fail=@("V70TIER RESULT RED");Flip="the failing row's switch: REACH_<ROW>=off (R5 row 14)"},
 @{Id="A06";Name="row3_ct3_crashtrail";Min=3;Class="GATE";Needs=@("tests\v70crashtrail\run.sh");
   Run={ Bash "bash tests/v70crashtrail/run.sh" };
   Pass=@("CRASHTRAIL GAUGE: PASS");Fail=@("CRASHTRAIL GAUGE: FAIL");Flip="REACH_CRASHTRAIL_V70=off only if the guard itself crashes the game"},
 @{Id="A07";Name="row4_ct2_winguard";Min=2;Class="GATE";Needs=@("tests\v70crashtrail\win_guard.sh");
   Run={ Bash ("WINFAULT_EXE='" + ((Join-Path $K4 "win_fault.exe") -replace '\\','/') + "' bash tests/v70crashtrail/win_guard.sh arm") };
   Pass=@("WINGUARD: PASS \(arm\)");Fail=@("WINGUARD: FAIL");Flip="as A06"},
 @{Id="A08";Name="cs2_crashsym";Min=3;Class="GATE";Needs=@("tests\v70crashsym\run.sh");
   Run={ Bash "CS_BIN=bin CS_SYM=native/source/sym bash tests/v70crashsym/run.sh" };
   Pass=@("CRASHSYM-ROW DMP PASS","CRASHSYM-ROW TXT PASS");Fail=@("CRASHSYM-ROW (DMP|TXT) FAIL");Flip="(none: crash symbols only; keep the PDBs with the cut, send the log)"},
 @{Id="A09";Name="row1_bgnodraw";Min=1;Class="GATE";Needs=@("tests\v70bgnodraw\g_bgnodraw.gd");
   Run={ Run-Bat (Join-Path $K4 "PC_ROW_BGNODRAW.bat") @() };
   Pass=@("BGNODRAW PASS","BGNODRAW FAIL","LOADFINISH RESULT PASS");Fail=@("LOADFINISH RESULT FAIL");Flip="REACH_BGNODRAW_V70=off"},
 @{Id="A10";Name="row2_survceilfloor";Min=1;Class="GATE";Needs=@("data\v70\survceilfloor.json");
   Run={ Run-Bat (Join-Path $K4 "PC_ROW_SURVCEILFLOOR.bat") @() };
   Pass=@("SURVCEILFLOOR PASS","SURVCEILFLOOR FAIL","SURVADMIT RESULT PASS");Fail=@("SURVADMIT RESULT FAIL");Flip="REACH_SURVCEILFLOOR_V70=off"},
 @{Id="A11";Name="row5_gearspawn";Min=3;Class="READ";Needs=@("tests\v70gearspawn\PC_ROW_GEARSPAWN.bat");
   Run={ Run-Bat "tests\v70gearspawn\PC_ROW_GEARSPAWN.bat" @($Godot) };
   Pass=@("GEARSPAWN");Fail=@();Flip="REACH_GEARSPAWN_V70=off"},
 @{Id="A12";Name="row16_i4_dropoff_shellfeel";Min=5;Class="READ";Needs=@("data\v70\dropoff.json");
   Run={ Run-Bat (Join-Path $Kit "I4_TRANSPORT_SHELL\PC_ROW_I4.bat") @() };Dir="logs\I4_ROW";
   Pass=@("(?i)dropoff|shellfeel");Fail=@();Flip="REACH_DROPOFF_V70=off, then REACH_SHELLFEEL_V70=off"},
 @{Id="A13";Name="row17_survcapdata";Min=2;Class="READ";Needs=@("data\v70\survcapdata.json");
   Run={ Run-Bat (Join-Path $Kit "J8_SURVCAP\PC_ROW_SURVCAPDATA.bat") @() };
   Pass=@("(?i)survcap");Fail=@();Flip="REACH_SURVCAPDATA_V70=off"},
 @{Id="A14";Name="cp1_cp3_crowdpass_gauge";Min=4;Class="GATE";Needs=@("tests\v70drawpass\run.sh");
   Run={ Bash "bash tests/v70drawpass/run.sh" };
   Pass=@("DRAWPASS GAUGE GREEN");Fail=@("DRAWPASS GAUGE RED");Flip="REACH_CROWDPASS_V70=off"},
 @{Id="A15";Name="systick_order_fight";Min=3;Class="GATE";Needs=@("tests\v70systick\systick_ab.sh");
   Run={ Bash "bash tests/v70systick/systick_ab.sh '$GodotFwd' fight; bash tests/v70systick/systick_ab.sh '$GodotFwd' fight move" };
   Pass=@("SYSTICK PASS fight","SYSTICK FAIL fight");Fail=@();Flip="REACH_SYSTICK_V70=off"},
 @{Id="A16";Name="mf1_mf3_motionfuse";Min=16;Class="GATE";Needs=@("tests\v70motionfuse\run.sh");
   Run={ Run-Bat (Join-Path $Kit "S4_MF_PCROWS\PC_ROW_MOTIONFUSE.bat") @($script:MfUse) };Dir="logs\MF_ROW";
   Pass=@("NATIVESTAMP RESULT GREEN","MOTIONFUSE: PASS","MOTIONFUSE: FAIL",@{Re="DESKIRMISH-FIGHT: PASS";N=4},@{Re='(?m)^\[[a-z_]+\] PASS';N=6});
   Fail=@("DESKIRMISH-FIGHT: FAIL");Flip="REACH_MOTIONFUSE_V70=off (ON mean <= OFF mean is READ from the MF3 lines)"},
 # ---- timed rows (READ): judged afterwards against R5; JOLT71 first because it decides the physics default for every frame row
 @{Id="A17";Name="row9_jolt71";Min=20;Class="READ";Needs=@("tests\v70joltbody\PC_ROW_JOLT71.bat");
   Run={ Run-Bat "tests\v70joltbody\PC_ROW_JOLT71.bat" @() };Dir="logs\JOLT71_ROW";
   Pass=@("JOLTBODY","GOLDENENGINE");Fail=@();Flip="REACH_JOLTBODY_V70=off; C over 5 %: Costa picks the engine"},
 @{Id="A18";Name="systick_aibudget100_ab";Min=10;Class="READ";Needs=@("tests\v63\aibudget\run.sh","data\v70\systick.json");
   Run={ $env:REACH_SYSTICK_V70="on"; Bash "bash tests/v63/aibudget/run.sh --arm=on --ns=100 --batch=g22systickon"; $env:REACH_SYSTICK_V70="off"; Bash "bash tests/v63/aibudget/run.sh --arm=on --ns=100 --batch=g22systickoff"; Remove-Item Env:REACH_SYSTICK_V70 };
   Pass=@(@{Re="(?m)^AIBUDGET: (?!NORUN)";N=2});Fail=@("AIBUDGET: NORUN");Flip="REACH_SYSTICK_V70=off (ON mean > OFF +2 %)"},
 @{Id="A19";Name="row24_cpusavers_aibudget";Min=15;Class="READ";Needs=@("tests\v63\aibudget\run.sh");
   Run={ foreach ($s in @("NONE","SKINJOB","AIHOT","FXBUF")) { if ($s -ne "NONE") { Set-Item ("Env:REACH_" + $s + "_V70") "off" }; "== arm $s off"; Bash ("bash tests/v63/aibudget/run.sh --arm=on --ns='100 200' --batch=g22cpu" + $s.ToLower()); if ($s -ne "NONE") { Remove-Item ("Env:REACH_" + $s + "_V70") } } };
   Pass=@(@{Re="(?m)^AIBUDGET: (?!NORUN)";N=8});Fail=@("AIBUDGET: NORUN");Flip="REACH_SKINJOB_V70=off, then REACH_AIHOT_V70=off, REACH_FXBUF_V70=off"},
 @{Id="A20";Name="aibudget200_profile_cp2";Min=6;Class="READ";Needs=@("tests\v70drawpass\prof.sh","tests\v70cppscout\scout.gd");
   Run={ Bash "DP_SECS=60 bash tests/v70drawpass/prof.sh logs/g22_prof200_off.tsv 6077 REACH_CROWDPASS_V70=off; DP_SECS=60 bash tests/v70drawpass/prof.sh logs/g22_prof200_on.tsv 6078 REACH_CROWDPASS_V70=on" };
   Pass=@(@{Re="SCOUT PASS";N=2},@{Re="PROFSRV PASS";N=2});Fail=@();Flip="REACH_CROWDPASS_V70=off (CP2 no gain); TSVs = the AIBUDGET-200 C++ go/no-go"},
 @{Id="A21";Name="row8_c22_flyinfog";Min=15;Class="READ";Needs=@("data\v70\flyinfog.json");
   Run={ Run-Bat (Join-Path $K4 "FLYINFOG_AB.bat") @("-Godot", $Godot) };
   Pass=@("(?i)flyinfog");Fail=@();Flip="REACH_FLYINFOG_V70=off"},
 @{Id="A22";Name="row10_wavemix";Min=20;Class="READ";Needs=@("tests\v70wavemix\PC_ROW_WAVEMIX.bat");
   Run={ Run-Bat "tests\v70wavemix\PC_ROW_WAVEMIX.bat" @() };Dir="logs\WAVEMIX_ROW";
   Pass=@("SURV-PEAK");Fail=@();Flip="REACH_WAVEMIX_V70=off"},
 @{Id="A23";Name="row11_wavevar";Min=25;Class="READ";Needs=@("data\v70\wavevar.json");
   Run={ Run-Bat (Join-Path $K4 "PC_ROW_WAVEVAR.bat") @() };Dir="logs\WAVEVAR_ROW";
   Pass=@("WAVEVAR");Fail=@();Flip="REACH_WAVEVAR_V70=off"},
 @{Id="A24";Name="row12_c20_cap200";Min=15;Class="READ";Needs=@();
   Run={ Run-Bat (Join-Path $K4 "C20_SOLDIERCAP_V2.bat") @("-Godot", $Godot) };
   Pass=@("(?i)n=?200");Fail=@();Flip="(none: the cap stays 140; NO -Apply here)"},
 @{Id="A25";Name="c29_w9_kill";Min=6;Class="READ";Needs=@("tests\v70w9\PC_ROW_W9_KILL.bat");
   Run={ Run-Bat "tests\v70w9\PC_ROW_W9_KILL.bat" @() };Dir="logs\W9_KILL_ROW";
   Pass=@("W9-KILL");Fail=@();Flip="REACH_KILLWARM_V70=off only if the kill frame is WORSE with it"},
 @{Id="A26";Name="c30_w9_air";Min=15;Class="READ";Needs=@("tests\v70w9\PC_ROW_W9_AIR.bat");
   Run={ Run-Bat "tests\v70w9\PC_ROW_W9_AIR.bat" @() };Dir="logs\W9_AIR_ROW";
   Pass=@("W9-AIR");Fail=@();Flip="(none: a readout for n53)"},
 @{Id="A27";Name="c_cold_sweep";Min=5;Class="READ";Needs=@("tests\v70coldload\PC_ROW_COLD.bat");
   Run={ Run-Bat "tests\v70coldload\PC_ROW_COLD.bat" @() };Dir="logs\COLD_ROW";
   Pass=@("COLDSWEEP paths");Fail=@();Flip="(none: a readout; any COLD line over 20 ms on a demo path = next killwarm-style warm)"},
 @{Id="A28";Name="row6_gemini_3_5";Min=10;Class="GATE";Needs=@();
   Run={ Run-Bat (Join-Path $K4 "PC_ROW_GEMINI_3_5.bat") @($Godot) };
   Pass=@("BOMBROOF RESULT: PASS","SPLASHSTARVE RESULT: PASS","SURV-PEAK: PASS");Fail=@("RESULT: FAIL","SURV-PEAK: FAIL");Flip="BOMBROOF: REACH_BOMBROOF_V70=off; SPLASHSTARVE: the switch named in the log header"},
 @{Id="A29";Name="row7_bastion";Min=10;Class="READ";Needs=@("tests\v70bastseat\PC_BASTION_ROWS.bat");
   Run={ Run-Bat "tests\v70bastseat\PC_BASTION_ROWS.bat" @() };Dir="logs\BASTION_PC";
   Pass=@("(?i)bast");Fail=@();Flip="the failing gauge's switch (REACH_BASTVIEW/BASTGUNNER/BASTRAMPS/BASTIONR6_V70=off)"},
 @{Id="A30";Name="row13_h4_flightfeel";Min=30;Class="READ";Needs=@();
   Run={ Run-Bat (Join-Path $K4 "RUN_FLIGHTFEEL.bat") @("-Godot", $Godot) };
   Pass=@("(?i)flight");Fail=@();Flip="the row's craft switch in results.json; stall rows REACH_STALLREVIEW_V70=off"},
 @{Id="A31";Name="aa1_n09n10_recorder";Min=30;Class="READ";Needs=@("data\v70\contactcap.json");
   Run={ Run-Bat (Join-Path $Kit "AA1\RUN_AA1_N09N10.bat") @() };
   Pass=@("(?i)contactcap|PASS|FAIL");Fail=@();Flip="(none: a diagnosis; REACH_CONTACTCAP_V70 stays ON)"},
 @{Id="A32";Name="w8_1_look_sheets";Min=5;Class="READ";Needs=@("tests\v70w8look\run.sh");
   Run={ Bash "bash tests/v70w8look/run.sh"; Get-ChildItem w8look_out\sheets -ErrorAction SilentlyContinue | ForEach-Object { "SHEET " + $_.Name } };
   Pass=@("SHEET W8_");Fail=@();Flip="(none: sheets go to Costa)"}
)

function Test-Log([string]$text, $row) {
  foreach ($p in $row.Pass) {
    if ($p -is [hashtable]) { $n = ([regex]::Matches($text, $p.Re)).Count; if ($n -lt $p.N) { return "missing '" + $p.Re + "' (" + $n + " of " + $p.N + ")" } }
    elseif (-not [regex]::IsMatch($text, $p)) { return "missing '" + $p + "'" }
  }
  foreach ($f in $row.Fail) { if ([regex]::IsMatch($text, $f)) { return "fail line '" + $f + "'" } }
  return ""
}

$script:MfUse = $MfDll
$script:Stopped = $false
$started = ($From -eq "")
foreach ($r in $Rows) {
  if (-not $started -and $r.Id -eq $From) { $started = $true }
  if (-not $started) { continue }
  if ($Only -ne "" -and $r.Id -ne $Only) { continue }
  $miss = @($r.Needs | Where-Object { -not (Test-Path $_) })
  if ($miss.Count -gt 0) { ("{0} {1} SKIP (not in this tree: {2})" -f $r.Id, $r.Name, ($miss -join ", ")) | Add-Content -Encoding UTF8 $Sum; continue }
  $log = Join-Path $Out ($r.Id + "_" + $r.Name + ".txt")
  $t0 = Get-Date
  Write-Host ("== {0} {1} ({2}, ~{3} min GUESS) {4}" -f $r.Id, $r.Name, $r.Class, $r.Min, $t0.ToString("HH:mm"))
  $global:LASTEXITCODE = 0
  & $r.Run *>&1 | ForEach-Object { "$_" } | Set-Content -Encoding UTF8 -LiteralPath $log
  $rc = $LASTEXITCODE
  # rows whose bat writes its results into its own folder (Dir): append the result-looking lines of every file written during this row
  if ($r.Dir -and (Test-Path -LiteralPath $r.Dir)) {
    Get-ChildItem -LiteralPath $r.Dir -Recurse -File -Include *.txt,*.log,*.json | Where-Object { $_.LastWriteTime -ge $t0 } | Sort-Object FullName | ForEach-Object {
      "== " + $_.FullName | Add-Content -Encoding UTF8 -LiteralPath $log
      Select-String -LiteralPath $_.FullName -Pattern 'PASS|FAIL|RESULT|GREEN|RED|VERDICT|SUMMARY|^[A-Z][A-Z0-9_-]{2,}[: ]' -Encoding UTF8 | Select-Object -First 400 | ForEach-Object { $_.Line } | Add-Content -Encoding UTF8 -LiteralPath $log
    }
  }
  $text = Get-Content -LiteralPath $log -Raw -Encoding UTF8
  if ($null -eq $text) { $text = "" }
  $why = Test-Log $text $r
  $mins = [math]::Round(((Get-Date) - $t0).TotalMinutes, 1)
  if ($why -eq "") {
    ("{0} {1} {2} OK ({3} min, exit {4})" -f $r.Id, $r.Name, $r.Class, $mins, $rc) | Add-Content -Encoding UTF8 $Sum
    if ($r.Class -eq "DLL") {
      # the PC-built pair (with PDBs) is the shipped DLL: MF1 (A16) copies this same pair back, so every row tests it
      $snap = Join-Path $Out "cs1_dll"; New-Item -ItemType Directory -Force -Path $snap | Out-Null
      Copy-Item bin\reach_soldier.windows.template_*.x86_64.dll $snap -Force
      $script:MfUse = $snap
    }
    continue
  }
  if ($r.Class -eq "DLL") {
    ("{0} {1} DLL FAIL ({2}): S4 cloud DLLs copied into bin, NO SYMBOLS for this cut" -f $r.Id, $r.Name, $why) | Add-Content -Encoding UTF8 $Sum
    Copy-Item -Path (Join-Path $MfDll "reach_soldier.windows.template_*.x86_64.dll") bin\ -Force
    continue
  }
  ("{0} {1} {2} FAIL ({3}) ({4} min, exit {6}). Flip OFF first: {5}" -f $r.Id, $r.Name, $r.Class, $why, $mins, $r.Flip, $rc) | Add-Content -Encoding UTF8 $Sum
  if (-not $NoStop) {
    ("STOPPED at {0}. Read its log and R5/G22_PASS_CRITERIA.md; set the flip line, rerun only this row with -Only {0}; if it passes, resume with -From <next id>." -f $r.Id) | Add-Content -Encoding UTF8 $Sum
    $script:Stopped = $true
    break
  }
}
"END " + (Get-Date -Format "HH:mm") | Add-Content -Encoding UTF8 $Sum
Get-Content -Encoding UTF8 $Sum
if ($script:Stopped) { exit 1 } else { exit 0 }
