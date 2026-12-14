---
id: OFF backlog row 86 netcap_v70
from: Claude2
status: DONE
finished_utc: 2026-12-14T14:42Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# netcap_v70 turned ON (data flag + register); long LAN sessions keep net histories bounded and net ids wrap safely

## What was done (measured)
- Costa 14 Dec 02:07Z said DEFAULT ON; main landed the flag false (since 3b73c817). Diff flips data/v70/netcap.json to true and sets the swreg entry to default true, owner Claude2. Two files, no code.
- Unit gauge tests/v70netcap/g_netcap.gd: ON "NETCAP PASS bad=0"; its red (-- red = NetCap off for the rows) "NETCAP FAIL bad=2", exit 1.
- Real two-process LAN pair (tests/v70netcap/nc_pair.sh, caps 60/10, 150 s survival):
  - ON: every history <= 70 (view_err 70, vehnet 70), live ids over id_max 0, wraps 1, trims 536; joiner pred_err 61.
  - As main ships today (flag false) = the red: view_err 566, vehnet view_err 1,191, 5 live ids past id_max, wraps 0; joiner pred_err 2,641.
- Golden on this tree with it ON: damage_table PASS, wave_schedule PASS, hit_table dump byte-identical to the pre-flip dump (cloud hit_table is A/B only).
- PLAY_SAFE: set "REACH_NETCAP_V70=off" (PLAY_SAFE_netcap.txt); playsafe_gate reads netcap_v70 OK with that line.
- Perf note (row says perf?): ON adds a size check per append and an occasional trim (cut of 10 % when past cap); OFF lets arrays grow for the whole session. Guess: cheaper over a long night, not measurable in a 150 s run. PC frame row not run.

## Where it is
/mnt/project-files/CRV17C/CRV04/D/OFF/netcap_v70/: NETCAP_ON_on_main_fec5a422.diff (applies clean on bare fec5a422 and after GATES_fec5a422 1+2), PLAY_SAFE_netcap.txt, logs/ (unit on/red, pair_off_asshipped/, pair_on/, golden), SHA256.txt.
## Ready to fold
Apply the diff, add the PLAY_SAFE line. Rollback = the PLAY_SAFE line or the data flag.
