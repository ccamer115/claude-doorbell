# P4 pslint: parse every .ps1 given with the real PowerShell 7 parser (no run). Fiction: a video game.
# pwsh -NoProfile -File pslint.ps1 <file.ps1> ...   -> "PSLINT ERROR <file>:<line> <message>" per parse error, then a summary.
$bad = 0
foreach ($f in $args) {
  $tok = $null; $err = $null
  $ast = [System.Management.Automation.Language.Parser]::ParseFile($f, [ref]$tok, [ref]$err)
  foreach ($e in $err) { $bad++; "PSLINT ERROR {0}:{1} {2}" -f $f, $e.Extent.StartLineNumber, $e.Message }
  # Windows PowerShell 5.1 compat: ternary, ??, && / || pipeline chains parse in 7 but not in 5.1
  $txt = Get-Content -Raw -LiteralPath $f
  $n = 0
  foreach ($line in ($txt -split "`n")) { $n++
    $code = ($line -replace '#.*$','')
    if ($code -match '\?\?' -or $code -match '\s\?\s[^:]+\s:\s' -or $code -match '\)\s*&&\s' -or $code -match '\s\|\|\s') { "PSLINT WARN {0}:{1} PS7-only syntax (Windows PowerShell 5.1 fails): {2}" -f $f, $n, $line.Trim() }
  }
  $raw = [System.IO.File]::ReadAllBytes($f)
  $nonascii = ($raw | Where-Object { $_ -gt 127 }).Count
  if ($nonascii -gt 0 -and -not ($raw[0] -eq 0xEF -and $raw[1] -eq 0xBB)) { "PSLINT WARN {0}:0 {1} non-ASCII bytes and no UTF-8 BOM (Windows PowerShell 5.1 reads it as ANSI)" -f $f, $nonascii }
}
"PSLINT {0}: {1} files, {2} parse errors" -f ($(if ($bad) {'RED'} else {'GREEN'})), $args.Count, $bad
exit ([int]($bad -gt 0))
