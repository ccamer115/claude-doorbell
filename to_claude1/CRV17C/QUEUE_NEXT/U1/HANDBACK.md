# U1: chatrole_v70 ON (T_CHAT and T_CHAT_SEEN role/roster checks), real-ENet gauge GREEN, red bites
Base PC main 40c89b29. Cloud, 15 Dec ~08:55Z. Finding: P1 RESCORE_40c89b29 area 18 "T_CHAT is handled on the host without a role or roster check (session.gd:604-622)".

## What was wrong (measured on the gauge's red arm)
A joiner could send T_CHAT (the host's relay packet) straight to the host with from=1 and name "Host". The host showed it as the host's own line (CR1 red: shown 1 time). That skipped chatrate_v70, which guards only T_CHAT_UP. T_CHAT_SEEN was also read from any link, in the roster or not (CR4 red).

## Fix (ON; PLAY_SAFE `set "REACH_CHATROLE_V70=off"` after SKINJOB)
- T_CHAT is read only on a joiner and only from the host's link. T_CHAT_SEEN is read only on the host and only from a roster joiner. Refused packets are dropped and counted.
- Rate: the real chat path stays on chatrate_v70 (T_CHAT_UP, 1 line/s, bank 6). The gauge re-proves it on the pair (CR3: 30 lines in a burst, 5 shown).
- The fix needs no new rate. Once T_CHAT from a joiner is refused, chat_UP is the only way in, and that path is already rated.

## Files: U1_chatrole_on_40c89b29.diff (sha c4c49db5, 9 files incl. 2 regenerated headers, .uid excluded)
- fps/v70/chatrole/chatrole.gd, data/v70/chatrole.json
- fps/v67/net/session.gd (+4)
- tests/v70chatrole/{g_chatrole.gd, run.sh}
- swreg + docs/v70_switches.md (regenerate on the stack: reg.py chatrole_v70 ... then swdoc write)
- Bat: PLAY_SAFE_40c89b29_v7d_chatrole.bat (sha 983d8090)

## Checks
- Gauge: real session.gd host on 127.0.0.1, raw ENet clients, and a REAL joiner session.gd. ON passes CR1-CR6. The red (`-- red`) fails CR1 (spoof shown) and CR4 (stray receipt read).
- CR6: a real joiner session still shows the host's line, so the check does not cut the real path.
- tests/v70netpair/run_all.sh GREEN (10 rows). linkrefuse and peerkey are green.
- Quick gates: hdr, swreg, swdoc, u5scan, growscan and deadcode are GREEN. gaugecov (2 rows) and batdead are the same as the base.
