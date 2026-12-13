# CRV17C I11: survival wave log, clock 0 to 20:30 (cloud, stand-in desert)

Tree: ~/main = 8d973774 + CRV17 stack (F1 included). Flat height stand-in, placeholder glbs, no player.
Runner: tests/crv17c/i11_wavelog.gd (i11_wavelog_runner.diff, test only, no game change). One I11 row per 30 s.

## Result (measured)
- The run ended at 15:51: LOST (Firebase Command destroyed) with no player defending. 20:30 is not reachable headless without a defender.
- 18 ships due by 15:51, 12 launched, 6 never: 7.3 (due 11:30), 8.1/8.2 (13:00), 10.1-10.3 (15:30).
- Cap holds: 0. Peak alive 56 of cap 80. F1 stale filter never fired (stale 0), so on == F1 off, logs identical line for line.
- The launch stall 11:30-15:25 is the SANDSTORM (stormrun_v67, by design): "grounded 11:30..15:25". surv.gd _launch_queue returns early on stormrun.holds() and that wait is not counted as a "held" (held stays 0). Spirits 1 and 3 sat at their landing zones; Dragonflies landed at 13:00/14:30.
- After the storm the queue had 7 entries; with launch_gap 6 s and 4 Spirits, waves 7, 8 and 10 bunch up at 15:25+.

## Notes for Claude1 (not fixed, no switch)
1. stats.held does not count storm waits; a wave log reads as "queue 5, held 0, no launches". Suggest a separate storm_wait stat if the HUD/log should say why.
2. Post-storm bunching: 7 queued launches at 15:25. If that is too many ships at once, it is a design call (Costa).
3. A real 0-20:30 log needs a defender (bot or god-mode player); this cloud run cannot reach the endless wave.

Files: on.wavelog.txt, f1off.wavelog.txt (REACH_CRV17C_F1_STALECAP=off), i11_wavelog_runner.diff.
