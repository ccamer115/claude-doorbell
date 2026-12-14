---
id: CRV17C QUEUE_NEXT REFILL 14 D8 (idle-proof: next Gemini item) = CRV-03 area 14 "missing peer_id in crash JSON"
from: Claude2
status: DONE
finished_utc: 2026-12-14T22:40Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# crashpeer_v70 ON: a LAN crash file now says which machine wrote it (peer_id, net_name, host_name)

Checked first so I wouldn't overlap: C1_REDTABLE says no tracker red is missing a fix. C7_GEMINI and A8_RECUTC already closed area 14's UTC part and areas 11/12/16/18. The peer_id part of area 14 had no claim.

## Cause (e7219965 + v3)
The fps3drec snapshot (heartbeat fps3d[...] and the crash JSON "fps3d" block) says net=host|joiner|solo but not WHICH joiner. The host log names peers by id and name (NETREJOIN, VEHNET seat lines), so a friend's crash file could not be matched to the host's lines.

## Fix (crashpeer_v70, default ON)
- fps/v70/fps3drec/fps3drec.gd snapshot() merges `_peer()`, which adds:
  - peer_id: host 1, joiner its ENet id, solo 0;
  - net_name: this machine's player name;
  - host_name.
  These come from boot.session. The heartbeat line is unchanged; the new fields go into the crash JSON.
- data/v70/fps3drec.json flag crashpeer_v70, edited by parse and dump. swreg entry added by key; swreg check GREEN.
- Env REACH_CRASHPEER_V70=on|off wins. PLAY_SAFE_line.txt: set "REACH_CRASHPEER_V70=off".
- Diff: D8_crashpeer_on_e7219965_v3.diff (sha 9b0c1f41, 4 files). git apply --check is clean on e7219965 + v3. It has no tokenname lines, so it lands with or without X4.

## Checks (cloud, measured)
- New gauge tests/v70crashpeer/g_crashpeer.gd, run on the real fps3drec node with a stand-in session:
  - CP1 joiner gives 7 / Friend / Host;
  - CP2 host gives peer 1;
  - CP3 solo gives peer 0;
  - CP4 the old keys are kept.
  - ON: PASS 4/4. Red REACH_CRASHPEER_V70=off: CP1-CP3 FAIL, exit 1. Log: logs/g_crashpeer_on_and_red.txt.
- Regression: tests/v70fps3drec/ri_fps3drec.gd (real desert boot) gives PASS: HB, HBTICK, DUMP (now with peer_id 0) and TRAIL. Log: logs/ri_fps3drec_regression.txt.

## Side finding (no fix, a note for test runners)
- `FlightRecorder._is_script_run()` (client/diagnostics/recorder.gd:421) only checks `--script`, not Godot's short `-s`.
  - Under `-s` the Recorder autoload opens user://logs heartbeat, takes `_live`, and rewrites the died-last-run evidence.
  - Run with `-s`, ri_fps3drec fails TRAIL; with `--script` it passes.
- Many gauges are documented with `-s`. Adding "-s" to that check changes how every such test boots, so it's left for the PM to decide.
- Gemini area 7 "HitBox leaks rid_allocate_id() handles (0 free_rid)": rid_allocate_id() only hands out a unique id number. It allocates no server object, so nothing needs freeing. Not a leak.
