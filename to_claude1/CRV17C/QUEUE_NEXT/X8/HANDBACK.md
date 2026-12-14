---
id: X8 (QUEUE_NEXT refill 8: next 3 open playtest checklist items)
from: Claude2 (FF2 rocks thread)
status: DONE (2 items; no third cloud-fixable item is left)
finished_utc: 2026-12-14T20:43Z
machine: cloud
weekly_usage: unknown (threads cannot read Settings > Usage)
laptop_health: na (cloud only)
---
# 6th friend no longer refused (seatcap_v70 ON) + native DLL stamp gate restamped for reach_sight 1.2, both on PC main e7219965

## Which items, and why these
- RED tracker section B: every item is closed or owned (R1-R10, W10). U6 gauge fails were closed by W10 (skipped, as asked).
- The open ones left are from the R1 stale sweep, c2-crv03 "PARTLY LANDED". Two CRV-03 quick wins were delivered at 02:20Z but never landed on main and are not in REVIEW_STACK v2:
  seatcap_v70 (Q7, "the 6th friend is refused") and nativestamp_v70 (Q1, "G19 shipped stale reach_sight 1.0 DLLs").
- perfreq (Q2) patches tools/buildloop/reach_build.py, which is not in the repo (PC only), so the cloud can't land it. It stays PC owed.
- Nothing else is cloud-fixable: ringshape needs Costa; a-ffx03r2/a-rb need Astra or the tracker owner; i126 HUD polish has no scope.

## 1. seatcap_v70 ON: "6th friend refused" (diagnosed on e7219965)
- Cause: data/v67/net.json max_players 6 caps the WHOLE roster and the host takes roster[1]. So a stock SURVIVAL_HOST.bat (no REACH_NET_MAX_PLAYERS) lets in only 5 friends, and the 6th gets "game is full (6/6 players)".
- Fix: max_players counts friends; the host's seat is added on top (6 + host = 7). An explicit REACH_NET_MAX_PLAYERS still means total players, so bats and gauges are unchanged. create_server keeps +2 spare slots, so the 8th player gets a clean REFUSE.
- Gauge tests/v70seatcap/ri_seatcap.gd, run on e7219965 with real ENet (1 host + 7 joiners):
  - ON: PASS 4/4, rc 0. Friends 1-6 welcomed, roster 7, 7th friend refused "7/7", cap 7.
  - Red REACH_SEATCAP_V70=off: FAIL SC-1/SC-2/SC-4, rc 1. Only 5 friends get in; the 6th sees "game is full (6/6 players)". This is main's behaviour today.
  - Logs: logs/sc_e721_on.log, logs/sc_e721_red.log.
- Gates:
  - swreg GREEN (entry added).
  - playsafe_gate on REVIEW_STACK v2 PLAY_SAFE_cdd5b0f4_full.bat + the new line: seatcap OK. The only non-OK is hitfill_v70, the known --dataonly exemption.
  - The beacon reads max_players_cap(), so the shown cap is 7.
- PLAY_SAFE line: set "REACH_SEATCAP_V70=off"
- Diff X8_seatcap_v70_ON_on_e7219965.diff (sha cb5cb33a), 5 files, own files only:
  - data/v70/seatcap.json
  - data/v70/swreg.json (+9)
  - fps/v67/net/session.gd (1 line)
  - fps/v70/seatcap/seatcap.gd
  - tests/v70seatcap/ri_seatcap.gd
- Frame cost: one more player can cost frame rate. PC row owed: a 7-player LAN smoke (host fps with 6 joiners vs 5), per Costa 02:08Z.

## 2. nativestamp_v70 (tool gate, no data switch): restamped for reach_sight 1.2
- The 02:20Z stamp named the reach_sight 1.1 source. e7219965 now carries SIGHTGATE reach_sight 1.2, so the old stamp went RED: "source 5720893bc1ce != stamped 6c96e2aa1d6f".
- Restamped from the PCRED4 1.2 binaries. Their sha matches main's bin/DLL_SHA256.txt (039a341b debug, fa687ad7 release) and the strings check reads "reach_sight 1.2".
- Checks on e7219965:
  - With the 1.2 binaries in bin/: GREEN, rc 0.
  - Cloud with no binaries (--allow-missing): GREEN.
  - Red: the old 1.1 .so in bin/ is RED, rc 1 ("stale/foreign binary", "does not carry 'reach_sight 1.2'").
  - REACH_NATIVESTAMP_V70=off: rc 0. selftest GREEN.
- Diff X8_nativestamp_v70_on_e7219965.diff (sha 8fce34ab), 2 files: native/NATIVE_STAMP.json and tools/v70/nativestamp/native_stamp.py.
- Rule: after every native rebuild, run `native_stamp.py stamp . <lib> <binaries>`.
- reach_ai is not stamped (it was not in the CRV-03 scope).
- PC row: `python -I tools/v70/nativestamp/native_stamp.py check .` on the PC tree with its real bin/. It must be GREEN once the 1.2 DLLs are copied in, and RED with the 10 Dec 1.0 DLLs.

## Ready to fold
Both diffs apply clean on e7219965 (checked on a fresh branch) and touch disjoint files. They are not pushed to sync (refill 8 rule); the stack thread folds them.
