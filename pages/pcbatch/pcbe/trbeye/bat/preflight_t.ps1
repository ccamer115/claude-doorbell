## PC_BATCH 2026-12-08e trbeye preflight (Claude2 L0). Read only. Fiction: a video game.
## Test files: SAME / DIFF / MISSING against ..\tree. Game files: PATCHED (has trbeye_v68), READY (all anchors found once: install will patch) or ANCHOR (install will refuse it).
param([Parameter(Mandatory=$true)][string]$Tree)
$pkg = (Resolve-Path (Join-Path $PSScriptRoot '..\tree')).Path
$out = Join-Path $PSScriptRoot '..\logs'; New-Item -ItemType Directory -Force $out | Out-Null
$rows = foreach ($f in Get-ChildItem $pkg -Recurse -File) {
  $rel = $f.FullName.Substring($pkg.Length + 1); $t = Join-Path $Tree $rel
  $st = if (-not (Test-Path $t)) { 'MISSING' } elseif ((Get-FileHash $t -Algorithm SHA256).Hash -eq (Get-FileHash $f.FullName -Algorithm SHA256).Hash) { 'SAME' } else { 'DIFF' }
  '{0,-8} {1}' -f $st, $rel.Replace('\', '/')
}
$utf8 = New-Object System.Text.UTF8Encoding($false)
$chk = @{ 'data\v66\ffx02\ffx02.json' = @('  "ffx02_trebuchet_e2_merge_v66": true,', '  "e2_cockpit_eye_dy": 0.30,', 'e2_cockpit_eye_dy raises the cockpit camera 0.30 m (15 deg over the nose; 0 = 6.8 deg).",');
          'fps\v58\aim_v58.gd' = @('	var dy := float(load("res://fps/v66/ffx02/loader.gd").value("e2_cockpit_eye_dy", 0.0)) if _e2_pit(v) else 0.0   # TRB_E2_COCKPIT: +0.30 m = 15 deg over the nose') }
$rows += foreach ($rel in ($chk.Keys | Sort-Object)) {
  $t = Join-Path $Tree $rel
  if (-not (Test-Path $t)) { '{0,-8} {1} (missing)' -f 'ANCHOR', $rel.Replace('\', '/'); continue }
  $s = [System.IO.File]::ReadAllText($t, $utf8).Replace("`r`n", "`n")
  if ($s.Contains('trbeye_v68')) { '{0,-8} {1} (sha256 {2})' -f 'PATCHED', $rel.Replace('\', '/'), (Get-FileHash $t -Algorithm SHA256).Hash.Substring(0, 8).ToLower(); continue }
  $miss = @($chk[$rel] | ? { ([regex]::Matches($s, [regex]::Escape($_))).Count -ne 1 }).Count
  '{0,-8} {1} (sha256 {2}; laptop fold base aim 611f2d0f, ffx02 cb040644)' -f $(if ($miss) { 'ANCHOR' } else { 'READY' }), $rel.Replace('\', '/'), (Get-FileHash $t -Algorithm SHA256).Hash.Substring(0, 8).ToLower()
}
$rows | Set-Content (Join-Path $out 'preflight_t.txt'); $rows
'PREFLIGHT_T: {0} SAME, {1} DIFF, {2} MISSING; game files {3} READY, {4} PATCHED, {5} ANCHOR' -f @($rows | ? { $_ -like 'SAME*' }).Count, @($rows | ? { $_ -like 'DIFF*' }).Count, @($rows | ? { $_ -like 'MISSING*' }).Count, @($rows | ? { $_ -like 'READY*' }).Count, @($rows | ? { $_ -like 'PATCHED*' }).Count, @($rows | ? { $_ -like 'ANCHOR*' }).Count
