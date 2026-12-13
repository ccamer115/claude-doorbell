# O4 POST-MORTEM LOG GREP (13 Dec ~19:25Z, cloud). Fiction: a video game.

**Result: `logscan.py` counts the bad and net lines per switch in the host and joiner logs, prints one table, and flags anything not on the known-noise list. Gauge PASS; the red (known list emptied) FAILs. On K2's six cloud logs (v3 vs base) it reports CLEAN.**

## Run (PC, after the 6 pm check; Python 3, no packages)
`python tools\v70\postmortem\logscan.py host.log joiner.log`
Optional: `--base base_host.log` (lines a base run also had are not new), `--known extra.txt` (one regex a line).
It prints one table per log: switch x SCRIPT ERROR / ERROR / FAIL / DRIVEWALL refused / TOKENKICK / CTLROLE / resync / NETSTALL / NETREJOIN. Then `NEW <kind> xN [switch] <line> @ <script:line>` for each new kind, then `LOGSCAN RESULT CLEAN` (exit 0) or `FLAGGED n` (exit 1).
- **How lines are matched to a switch:** by the script they point at (`res://fps/v70/<name>/...` gives `<name>_v70`), or by their tag (DRIVEWALL, TOKENKICK, CTLROLE). Everything else is "(base code)".
- **Known noise:**
  - rifle.gd Nil lines (any rifle.gd line).
  - The reach_sight start line(s) and the single SIGHTNATIVE "library did not load" line (harmless, see O1).
- **Signature rules:**
  - Numbers, the tree's folder and line numbers are blanked, so a base tree in another folder, or a patch that shifts lines, still matches.
  - Real names are kept in the printed line.

## Honest notes
- tokenkick_v70 (J9) and ctlrole_v70 (K5) print nothing in game code as delivered, so their columns stay 0 unless a SCRIPT ERROR points into their scripts. That does get flagged and put on the switch.
- A DRIVEWALL refusal is the host's `VEHNET host: refused a drive state ... wall ...` line (E1).
- There is no game line with the word "resync" in v3. The column is there for the runner's eye.
- Without `--base`, a cloud log flags ~1,000 kinds of missing-art lines. On the PC, with art, an absolute run should be near clean; if not, pass a base log.

## Gauge tests/v70logscan/gauge.py (planted logs)
- **CLEAN:** a log with only known noise, a DRIVEWALL refusal and NETREJOIN. Result CLEAN, exit 0, and the refusal is counted on drivewall_v70. PASS.
- **PLANTED:** the same log, plus a new SCRIPT ERROR in fps/v70/tokenkick/tokenkick.gd and a CTLROLE line. Result FLAGGED, exit 1; the new line is named and put on tokenkick_v70, and CTLROLE is counted on ctlrole_v70. PASS.
- **BASE:** PLANTED with a base log that has the same error at another line number. Result CLEAN. PASS.
- **RED (`--red=noknown`, known list emptied):** CLEAN and BASE FAIL, because the rifle lines and the start line are flagged.
- **Real logs:** K2's v3 logs vs their base logs (play and safe; menu, desert, survival) are CLEAN on all 6. logs/k2_v3_vs_base.txt shows the tables.

Files: logscan.py (same as in the diff), O4_logscan_on_v3.diff (tool + gauge only), logs/.
