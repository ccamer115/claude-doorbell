## PC_BATCH 2026-12-08 row runner (Claude2 L0). Fiction: a video game. Test runs only: it changes no file in the tree.
## Sets the row's env (optionally the TESTS menu row's env first, from the tree's own data/ui/tests_menu_v59.json; the run's env wins),
## starts ONE Godot (by pid), waits, stops only that pid on timeout, copies the listed user:// outputs next to the log and prints the verdict lines.
## 95d copy (Claude2 EDGECAPS_V68 95d): the same runner plus -Extra (engine args before --script, e.g. --fixed-fps 60); logs land in 95d\logs.
param(
  [Parameter(Mandatory=$true)][string]$Tree,
  [Parameter(Mandatory=$true)][string]$Godot,
  [Parameter(Mandatory=$true)][string]$Row,
  [string]$Script = '',          # res:// path for --script; empty = run the scene below
  [string]$Scene = '',           # res:// scene (desert rows: res://fps/scenes/main.tscn)
  [string]$MenuRow = '',         # a tests_menu_v59.json row id whose env is applied first
  [string]$Env = '',             # K=V;K=V  (applied after the menu row)
  [string]$UserArgs = '',        # passed after --
  [switch]$Headless,
  [switch]$Windowed,
  [string]$Outputs = '',         # user:// file names to copy back, ; separated
  [string]$Grep = 'VERDICT|PASS|FAIL',
  [int]$TimeoutS = 900,
  [switch]$DryRun,               # print the env and command line, start nothing (set DRYRUN=1 before a .bat)
  [string]$Extra = ''            # 95d: engine args placed before --script (space separated), e.g. --fixed-fps 60
)
$out = Join-Path $PSScriptRoot "..\logs"; New-Item -ItemType Directory -Force $out | Out-Null; $out = (Resolve-Path $out).Path
$log = Join-Path $out "$Row.log"
if (-not (Test-Path (Join-Path $Tree 'project.godot'))) { "ROW $Row NOT RUN: no project.godot in TREE=$Tree" | % { $_; $_ | Add-Content -Encoding utf8 (Join-Path $out 'batch_summary.txt') }; exit 2 }
if (-not (Test-Path -LiteralPath $Godot -PathType Leaf)) { "ROW $Row NOT RUN: no Godot exe at GODOT=$Godot" | % { $_; $_ | Add-Content -Encoding utf8 (Join-Path $out 'batch_summary.txt') }; exit 5 }
if (@(Get-Process Godot*, ProjectReach* -EA 0).Count -gt 0) { "ROW $Row NOT RUN: another Godot is running (one at a time)" | % { $_; $_ | Add-Content -Encoding utf8 (Join-Path $out 'batch_summary.txt') }; exit 3 }
$set = @{}
if ($MenuRow) {
  $menu = Get-Content (Join-Path $Tree 'data\ui\tests_menu_v59.json') -Raw | ConvertFrom-Json
  function Find-Row($o, $id) { if ($null -eq $o) { return $null }; if ($o -is [System.Array]) { foreach ($x in $o) { $r = Find-Row $x $id; if ($r) { return $r } }; return $null }
    if ($o -is [psobject]) { if ($o.PSObject.Properties['id'] -and $o.id -eq $id -and $o.PSObject.Properties['env']) { return $o }; foreach ($p in $o.PSObject.Properties) { if ($p.Value -is [psobject] -or $p.Value -is [System.Array]) { $r = Find-Row $p.Value $id; if ($r) { return $r } } } }; return $null }
  $mr = Find-Row $menu $MenuRow
  if ($null -eq $mr) { "ROW $Row NOT RUN: menu row $MenuRow not found" | % { $_; $_ | Add-Content -Encoding utf8 (Join-Path $out 'batch_summary.txt') }; exit 4 }
  foreach ($p in $mr.env.PSObject.Properties) { $set[$p.Name] = [string]$p.Value }
}
foreach ($kv in ($Env -split ';')) { if ($kv -match '^\s*([^=]+)=(.*)$') { $set[$Matches[1].Trim()] = $Matches[2] } }
$set['REACH_NOGRAB'] = '1'
if (-not $set.ContainsKey('REACH_DESERTRIM_V67')) { $set['REACH_DESERTRIM_V67'] = 'on' }   # 8 Dec 08:33Z: the demo runs Rim v4 (Claude1); a row's own env still wins
foreach ($k in $set.Keys) { [Environment]::SetEnvironmentVariable($k, $set[$k], 'Process') }
$ud = Join-Path $env:APPDATA 'Godot\app_userdata\Project Reach'
foreach ($o in ($Outputs -split ';' | ? { $_ })) { $f = Join-Path $ud $o; if (Test-Path $f) { Move-Item $f "$f.before_$Row" -Force } }
$a = @()
if ($Headless) { $a += '--headless' }
if ($Windowed) { $a += @('--windowed', '--resolution', '1280x720') }
$a += @('--log-file', "`"$log`"", '--path', "`"$Tree`"")
if ($Extra) { $a += ($Extra -split ' ' | ? { $_ }) }
if ($Script) { $a += @('--script', $Script) } else { $a += $Scene }
if ($UserArgs) { $a += '--'; $a += ($UserArgs -split ' ') }
"ROW $Row start $((Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')) env: $(($set.Keys | Sort-Object | % { "$_=$($set[$_])" }) -join ' ')" | Set-Content (Join-Path $out "$Row.env.txt")
if ($DryRun -or $env:DRYRUN -eq '1') { "DRYRUN $Row :: $Godot $($a -join ' ')"; Get-Content (Join-Path $out "$Row.env.txt"); exit 0 }
$p = Start-Process -FilePath $Godot -ArgumentList $a -PassThru -EA Stop; $null = $p.Handle; $t0 = Get-Date; $k = ''
while (-not $p.HasExited) { Start-Sleep 2; if (((Get-Date) - $t0).TotalSeconds -gt $TimeoutS) { $k = 'timeout'; taskkill /T /F /PID $p.Id | Out-Null; break } }
foreach ($o in ($Outputs -split ';' | ? { $_ })) { $f = Join-Path $ud $o; if (Test-Path $f) { Copy-Item $f (Join-Path $out "${Row}__$o") -Force } else { "ROW ${Row}: output $o missing" | Add-Content (Join-Path $out "$Row.env.txt") } }
$lines = @(Select-String -Path $log -Pattern $Grep -EA 0 | % { $_.Line })
$errs = @(Select-String -Path $log -Pattern 'SCRIPT ERROR|Parse Error' -EA 0).Count
$sum = "ROW $Row exit=$($p.ExitCode) secs=$([int]((Get-Date) - $t0).TotalSeconds) killed=$k script_errors=$errs :: $(($lines | Select-Object -Last 3) -join ' | ')"
$sum | % { $_; $_ | Add-Content -Encoding utf8 (Join-Path $out 'batch_summary.txt') }
$lines | Select-Object -Last 40
