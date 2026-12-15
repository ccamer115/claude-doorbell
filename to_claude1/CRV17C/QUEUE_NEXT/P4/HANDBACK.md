# P4 (refill 26): cloud lint of the PC .bat/.ps1 we ship (15 Dec ~07:25Z, cloud). Fiction: a video game.
Nothing was run on Windows. Tools: tools/batlint.py (cmd static rules) and tools/pslint.ps1 (the real PowerShell 7.7 parser, plus Windows PowerShell 5.1 syntax traps).
Scope: K4 PC_RUN_V7C + rows/, every PC_ROW*/ *_AB / RUN_* bat in QUEUE_NEXT, N1 / v7c.1 / v7d / PC 40c89b29 bats, and every .bat/.cmd/.ps1 tracked in the v7d tree.

## Result
- PowerShell: 14 files, 0 parse errors, 0 PS7-only syntax, 0 BOM problems (pslint_all.txt). The param names the K4 bats pass (-Godot etc.) exist in each .ps1.
- cmd: 1 real bug (fixed), 1 class of line-ending risk (fixed where the files are ours, listed where not). No missing labels, no stale-variable reads, no unbalanced blocks, no `exit` without /b in a CALLed row, every tests/ tools/ path named exists in the v7d tree.

## Fixed (mine)
1. **K4 PC_RUN_V7C.bat step 0 always reported "nativestamp exit 0".** `%errorlevel%` sat inside `( python ... & echo ... %errorlevel% )`, which cmd expands before python runs. Now: python on its own line, `set NS_RC=%errorlevel%`, then the echo. Step 0's log file verdict was right before; only SUMMARY.txt lied.
2. **K4 rows/PC_ROW_GEMINI_3_5.bat and rows/RUN_FLIGHTFEEL.bat were LF-only:** now CRLF (content unchanged).
3. **v7d bat PLAY_SAFE_40c89b29_v7d.bat:** 11 LF-only tail lines -> CRLF. Cause: my /root/c2tools/psadd2.py appended with "\n". The tool is fixed (CRLF kept).
4. **v7d tree: new .gitattributes `*.bat text eol=crlf`, `*.cmd text eol=crlf`.** 9 tracked bats are LF in git (PLAY_DESERT, PLAY_V65, PLAY_V65_TWO_SEATS, SURVIVAL_JOIN, PC_ROW_GEARSPAWN, PC_ROW_JOLT71, PC_ROW_WAVEMIX, LAPTOP_TIMING_MON5, TIMING_TERRAIN_S1S2). They come out CRLF on a Windows checkout only if core.autocrlf is on; the attribute makes that certain.

## Not changed (shipped or other owners): for the PC / owners
- **v7c.1 bat 48dd39d6 (and N1's copy): lines 556-622 are LF-only** (69 lines; came from the v7c bat 0dc2c56b and my psadd2). No label or goto sits in that part (only `set`/`rem`), so cmd reads them right; no action needed. Shipped bats are not edited in place; v7d's bat is clean.
- LF-only originals in other folders: CRV05_GEMINI_3_5/PC_ROW_GEMINI_3_5.bat, H4/RUN_FLIGHTFEEL.bat, LANCE_FIX/PC_ROW_GEARSPAWN.bat (the K4 copies are fixed). All are short and label-light; risk is low, convert on next touch.
- PC_BASTION_ROWS.bat line 25 writes to `%OUT%\...` unquoted: fine while OUT has no space (it is a relative logs folder).

## How to rerun
    python3 -I tools/batlint.py --tree <game tree> <files...>       # RED on any ERROR
    pwsh -NoProfile -File tools/pslint.ps1 <files...>                 # RED on any parse error
Red controls seen failing: a planted bat (stale %X% in a block, goto to a missing label, an open block) -> BATLINT RED 3 ERROR; a planted ps1 (broken param/if) -> PSLINT RED 4 parse errors.
Cloud PowerShell: packages.microsoft.com Ubuntu 24.04 repo, apt install powershell (7.7.1).
