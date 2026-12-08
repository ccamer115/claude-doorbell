## PC_BATCH 2026-12-08e trbeye install (Claude2 L0, 8 Dec 2026). Fiction: a video game. Put-back safe; nothing is deleted.
## 1. The 3 test files in ..\tree are copied in (a file that exists and differs is first saved to ..\putback\<UTC>\<game path>).
## 2. The 2 game files are PATCHED in place, not replaced, so your own versions keep everything else:
##    data/v66/ffx02/ffx02.json  + flag "trbeye_v68": true, + value "e2_cockpit_eye_dy_trbeye": 0.45, _e2_cockpit_doc updated
##    fps/v58/aim_v58.gd         _eye_offset: E2 dy = trbeye_v68 on ? e2_cockpit_eye_dy_trbeye : e2_cockpit_eye_dy
##    Each anchor text must occur exactly once (else REFUSED and that file is left alone); line ends are kept; the file is saved first.
##    A file that already has the patch (it contains "trbeye_v68") is left alone (PATCHED-ALREADY).
## -DryRun prints what it would do and writes nothing. Put-back: putback_t.ps1 -Stamp <UTC>.
param([Parameter(Mandatory=$true)][string]$Tree, [switch]$DryRun)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path (Join-Path $Tree 'project.godot'))) { "INSTALL_T: REFUSED: no project.godot in $Tree"; exit 2 }
$pkg = (Resolve-Path (Join-Path $PSScriptRoot '..\tree')).Path
$stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ')
$pb = Join-Path $PSScriptRoot "..\putback\$stamp"
$list = @(); $n = @{ new = 0; replaced = 0; same = 0; patched = 0; already = 0; refused = 0 }
$utf8 = New-Object System.Text.UTF8Encoding($false)

function Save-Orig([string]$rel) {
  if ($DryRun) { return }
  $b = Join-Path $pb $rel; New-Item -ItemType Directory -Force (Split-Path $b) | Out-Null; Copy-Item (Join-Path $Tree $rel) $b -Force
}

foreach ($f in Get-ChildItem $pkg -Recurse -File) {
  $rel = $f.FullName.Substring($pkg.Length + 1); $t = Join-Path $Tree $rel
  if (Test-Path $t) {
    if ((Get-FileHash $t -Algorithm SHA256).Hash -eq (Get-FileHash $f.FullName -Algorithm SHA256).Hash) { $n.same++; "SAME           $rel"; continue }
    $n.replaced++; "REPLACE        $rel"; $list += "REPLACED $rel"; Save-Orig $rel
  } else { $n.new++; "NEW            $rel"; $list += "NEW $rel" }
  if (-not $DryRun) { New-Item -ItemType Directory -Force (Split-Path $t) | Out-Null; Copy-Item $f.FullName $t -Force }
}

$LF = "`n"
$patches = @(
  @{ rel = 'data\v66\ffx02\ffx02.json'; pairs = @(
    @(('  "ffx02_trebuchet_e2_merge_v66": true,' + $LF), ('  "ffx02_trebuchet_e2_merge_v66": true,' + $LF + '  "trbeye_v68": true,' + $LF)),
    @(('  "e2_cockpit_eye_dy": 0.30,' + $LF), ('  "e2_cockpit_eye_dy": 0.30,' + $LF + '  "e2_cockpit_eye_dy_trbeye": 0.45,' + $LF)),
    @('e2_cockpit_eye_dy raises the cockpit camera 0.30 m (15 deg over the nose; 0 = 6.8 deg).",',
      'e2_cockpit_eye_dy raises the cockpit camera 0.30 m (eye 6.20 m in the model). TRBEYE V68 (Claude1 8 Dec 11:01Z, a bug fix; switch trbeye_v68, env REACH_TRBEYE_V68=off = 0.30 as before): with the switch on, e2_cockpit_eye_dy_trbeye 0.45 is used instead, so the eye is at seat 5.45 + default row 0.45 + 0.45 = 6.35 m, the approved camera point of 7 Dec (cockpit.camera_point_model_m in the E2 sockets file). E2 only: T1 has no dy and keeps the aim default row.",')
  ) },
  @{ rel = 'fps\v58\aim_v58.gd'; pairs = @(
    ,@(("`tvar dy := float(load(`"res://fps/v66/ffx02/loader.gd`").value(`"e2_cockpit_eye_dy`", 0.0)) if _e2_pit(v) else 0.0   # TRB_E2_COCKPIT: +0.30 m = 15 deg over the nose" + $LF),
       ("`tvar dy := 0.0" + $LF +
       "`tif _e2_pit(v):   # TRB_E2_COCKPIT: +0.30 m over the default row; TRBEYE V68 (Claude1 8 Dec 11:01Z): +0.45 m = the approved camera point 6.35 m" + $LF +
       "`t`tvar F = load(`"res://fps/v66/ffx02/loader.gd`")" + $LF +
       "`t`tdy = float(F.value(`"e2_cockpit_eye_dy_trbeye`", 0.45)) if F.flag(`"trbeye_v68`") else float(F.value(`"e2_cockpit_eye_dy`", 0.0))" + $LF))
  ) }
)
foreach ($p in $patches) {
  $t = Join-Path $Tree $p.rel
  if (-not (Test-Path $t)) { $n.refused++; "REFUSED        $($p.rel) (missing)"; continue }
  $s = [System.IO.File]::ReadAllText($t, $utf8)
  if ($s.Contains('trbeye_v68')) { $n.already++; "PATCHED-ALREADY $($p.rel)"; continue }
  $crlf = $s.Contains("`r`n"); if ($crlf) { $s = $s.Replace("`r`n", "`n") }
  $bad = ''
  foreach ($pr in $p.pairs) {
    $c = ([regex]::Matches($s, [regex]::Escape($pr[0]))).Count
    if ($c -ne 1) { $bad = "anchor found $c times: $($pr[0].Substring(0, [Math]::Min(60, $pr[0].Length)).Trim())"; break }
    $s = $s.Replace($pr[0], $pr[1])
  }
  if ($bad) { $n.refused++; "REFUSED        $($p.rel) ($bad; left alone)"; continue }
  $n.patched++; "PATCH          $($p.rel)"; $list += "PATCHED $($p.rel)"
  if (-not $DryRun) {
    Save-Orig $p.rel
    if ($crlf) { $s = $s.Replace("`n", "`r`n") }
    [System.IO.File]::WriteAllText("$t.tmp", $s, $utf8); Move-Item "$t.tmp" $t -Force
  }
}
if (-not $DryRun -and $list.Count -gt 0) { New-Item -ItemType Directory -Force $pb | Out-Null; $list | Set-Content (Join-Path $pb 'PUTBACK.txt') -Encoding utf8 }
'INSTALL_T: {0}{1} new, {2} replaced, {3} same, {4} patched, {5} already patched, {6} refused (saved under putback\{7})' -f $(if ($DryRun) { 'DRYRUN ' } else { '' }), $n.new, $n.replaced, $n.same, $n.patched, $n.already, $n.refused, $stamp
if ($n.refused -gt 0) { exit 1 }
