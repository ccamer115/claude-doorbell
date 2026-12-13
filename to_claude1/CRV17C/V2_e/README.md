# CRV17C V2_e: T_CHAT spoof guard (chatrole_v70). MONDAY. Fiction: a video game.
Base: v3 + main 895bbfae + N1b. Diff: `V2_e_chatrole_v70_on_v3_main_N1b.diff`. Data ON (data/v70/chatrole.json); red: `REACH_CHATROLE_V70=off`.

## Cause (P5 row 14)
T_CHAT (5) is the host's relayed line (host to joiner). session.gd took it from anyone, so a joiner could send one straight to the host with any name ("Host") and it showed on the host.

## Fix
Same guard as K5 ctlrole: T_CHAT is taken only by a joiner and only from peer 1. A joiner's own chat (T_CHAT_UP, named by the host from its roster) is untouched. T_START was already guarded (join + from 1).
Cost: one check per chat packet.

## Gauge
`tests/v70redteam/v2_gauge.sh chat_spoof REACH_CHATROLE_V70 <port>` (real pair):
- ON: 0 forged "Host" lines shown (blocked).
- OFF: 2 shown (open).
- Result: V2GAUGE PASS.

Not covered here: P5 row 17 (chat flood, 2,050 lines in 4 s) still has no rate limit.

PLAY_SAFE line `REACH_CHATROLE_V70=off`: see V2_c (all three lines, GREEN).
