# V6 regression net (refill 31): tools/v70/regnet, 5 checks, each seen RED on its planted bug; in verify.sh --regnet and --v70 (15 Dec ~10:45Z, cloud)
Diff: regnet_on_v7e.diff (sha256 5e712687...; 3 files, tools/ci only, no switch). Applies on plain v7e and on v7e + viewgate/W9/killwarm.
Static only, runs in seconds, needs no Godot: `python3 -I tools/v70/regnet/regnet.py check . [--bat <PLAY_SAFE bat>] [--plant R1..R5]`.

| # | Tonight's miss | Check | On v7e | Red (--plant) |
|---|---|---|---|---|
| R1 | dropcmp: `a == b < c` threw a SCRIPT ERROR on a path no gauge runs | CHAINCMP: no GDScript line (fps/ sim/ client/ tools/) chains 2 comparisons at one bracket level with no and/or between them | GREEN. It found exactly 1 site, controller.gd:755, the dropcmp bug itself (dropcmp_v70 is not in v7e). That site is in chaincmp_baseline.tsv, naming its fix. Drop the row when N9 lands | RED (planted line) |
| R2 | dupkeys read as GREEN (said RED, exited 0) | GATEEXIT: on a scratch copy of data/ with a planted duplicate, dupkeys must print RED AND exit non-zero; on the real tree its text and exit must agree | GREEN (planted: RED + exit 1) | RED (exit forced to 0) |
| R3 | strike misread (REACH_STRIKE_V69=off left in the LAN list) | LANOFF: X4's tools/v70/lanoff check GREEN; --drop strike_v69 must go RED | NOTRUN (lanoff not in v7e). On v7d + X4 v3 + U5: GREEN, plant RED | RED with X4 |
| R4 | tier colours (crashing red counted as a bite; NOTRUN read GREEN) | TIERHONEST: ci/v70_tier.py has the U5 "RED CRASH" rule and --selftest is GREEN | NOTRUN (U5 not in v7e). With U5: GREEN | RED (rule removed) |
| R5 | mixed CR/LF bats | BATEOL: .gitattributes keeps *.bat eol=crlf; no .bat/.cmd mixes CRLF and LF lines; every --bat is CRLF throughout | GREEN (v7e bat + tree) | RED (planted mixed bat) |

- verify.sh:
  - --regnet runs the net, then checks that each red bites (R3 only where lanoff exists). It prints VERIFY: PASS|FAIL|NOTRUN, with exit 0/1/3.
  - --v70 now also runs regnet with the static gates. Only a RED fails the tier; NOTRUN is printed. VERIFY_PLAY_SAFE_BAT adds the delivered-bat CRLF check.
- On v7e alone the result is NOTRUN, because X4 and U5 are in the v7f queue. Once they land it reads GREEN.
- When U6 (ci/v70_gates.tsv, coverage rule "an unlisted tools/v70 dir is RED") lands, it needs a row for tools/v70/regnet.
- PC row (for the G22 A block, seconds): `python -I tools\v70\regnet\regnet.py check . --bat PLAY_SAFE_40c89b29_v7e.bat` on the PC tree.
  Want REGNET RESULT GREEN. On the PC, R5 also sees the real CRLF checkout.
