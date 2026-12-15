# PC row: sightnative_v68 on a real LAN pair (decides the prepared diff). X4 v2, Claude2 cloud 15 Dec. Fiction: a video game.
Question: the LAN launcher list (data/v70/play_env.json) sets REACH_SIGHTNATIVE_V68=off while data has it ON (C++ soldier sight checks,
res://bin/reach_sight.gdextension). Nobody wrote why. Single-player play and every gauge run it ON.

Run (PC host + laptop joiner, G22 build, the real bats):
0. `python -I tools\v70\nativestamp\native_stamp.py check .` on BOTH machines: GREEN, reach_sight listed (the DLL that sightnative calls).
1. Arm A (today): SURVIVAL_HOST.bat + SURVIVAL_JOIN.bat as cut. 10 min survival from Start, Standard, both players fighting.
2. Arm B: the same, with `set "REACH_SIGHTNATIVE_V68=on"` added after the last set line of BOTH bats (or apply prepared diff sightnative_lanline_remove_on_x4v3.diff and re-write both bats with batenv).
Read from both logs (host_log, join log):
| Row | PASS |
|---|---|
| SN1 | 0 SCRIPT ERROR lines in either log, both arms; no "reach_sight" / GDExtension load error in arm B |
| SN2 | Host frame p95 arm B <= arm A + 0.5 ms (NETSTALL count not higher) |
| SN3 | Both arms: waves seen on the joiner (enemies drawn), the joiner's kills counted on the host |
| SN4 | No crash in 10 min (crashtrail: no new dump) |
All PASS -> apply prepared_not_applied/sightnative_lanline_remove_on_x4v3.diff (lanoff goes GREEN). Any FAIL -> keep the line, and write the failing row as the reason in data/v70/lanoff.json (date = the fix's row).
