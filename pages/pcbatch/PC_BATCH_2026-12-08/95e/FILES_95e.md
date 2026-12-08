# FILES 95e (sha256 of every file: SHA256.txt)

| file | what |
|---|---|
| tree/data/v68/edgecaps/pelsite95.json | 95e cap file (95d's 4 caps + 9 cylinders); replaces 95d's (sha 07ad3eaa) |
| tree/tests/v68/unstick/fbwalk.gd | 08f walk test (CRLF); replaces 08e's (sha ed344b0c) |
| bat/00g_preflight.bat, 01g_lip95_on.bat, 02g_lip95_red_off.bat, 99g_run_95e.bat | rows (from 08e's; only names and the row ids change) |
| bat/preflight.ps1, bat/run_row.ps1 | as 08e (unchanged) |
| ROWS_95e.md, APPLY_95e.md, NOTES_95e.md, CHECKS.txt | how to run, how to apply, why, what was checked |
| EDGECAPS_V68_95e_edgecaps-v68-95e.handback.md | handback |
| cloud/fbwalk_08e_to_08f.diff | the test change |
| cloud/tools/crease95.py | builds the 95e file: `python3 -I crease95.py <01d dump.json> <95d pelsite95.json> "-0.89:-9.5,-8.62;-0.875:-8.47,-7.5;-0.625:-8.36,-7.5" 0.06 0.006 <out dump> <out pelsite95.json>` |
| cloud/tools/e95sweep.sh, e95wide.sh | the cloud sweeps |
| cloud/cloud_tests/rim95walk.gd | the cloud replay (mode=fine added: crouched lines with headings and start rows) |
| cloud/cloud_tests/e95_loadchk.gd | the loader check |
| cloud/logs/ | every cloud log quoted in NOTES / CHECKS |
