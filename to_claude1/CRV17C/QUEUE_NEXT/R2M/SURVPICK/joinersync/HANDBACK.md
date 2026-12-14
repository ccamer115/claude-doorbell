# SURVPICK joiner sync: a joiner's end screen names the host's difficulty (under survpick_v70, ON)
Fixes the R3 review note (CRV17C/Q14R5/R3REVIEW/REVIEW_R3.md, R2M SURVPICK row): "Joiner surv.difficulty not synced (end-screen text only)".
Diff: `SURVPICK_JOINERSYNC_after_SURVPICK.diff` (5 files, +195/-1). Apply after SURVPICK 82b67341. No new switch: PLAY_SAFE `REACH_SURVPICK_V70=off` covers it (off = nothing sent, nothing read).

## Cause
A joiner's survival difficulty was its own launch setting. The end screen takes the host's lines when survnet's OP_END arrives, but every other place (summary(), the local end-screen fallback, the log line) used the joiner's own name. With a lobby pick, the host and joiner can differ.

## Fix
- **Host:** `survpick.host_tick` (one line in survnet `_host_tick`) sends its difficulty name to each joiner. It uses survnet T_SURV op 22 OP_DIFF, reliable. Op 22 is clear of 20 killcredit and 21 killfeednet.
- **Resends:** the name goes out again on a change and every 5 s, because a joiner still loading drops survival packets.
- **Joiner:** `survpick.join_rx` (one routed `op == 22` line in survnet `_on_packet`) takes only a name from Standard/Hard/Legend; anything else changes nothing.
- It is display only. A joiner runs no director.

## Checks (cloud, measured)
- `tests/v70survpick/g_survpick.gd` passes 7/7, rc 0. New row SP7: a host on Legend sends 2 reliable op-22 packets for 2 joiners and no repeat inside 5 s. Read back through survnet's own packet start, they turn a joiner on Standard into `Time survived 0:00 (Legend)`, and a stray name is ignored.
  - Red REACH_SURVPICK_V70=off: SP1 and SP7 fail, rc 1.
- Real two-instance ENet pair on 127.0.0.1, `tests/v70survpick/diff_pair.sh` (survival join bat env, host Legend, joiner Standard): PASS. The joiner reads legend after Start (rx 1), and its end-screen label reads "(Legend)", rc 0.
  - Red (host REACH_SURVPICK_V70=off, sent 0): the joiner stays Standard, FAIL, rc 1.
- boot_world ON/OFF identical (272a6d2c). warnscan GREEN, swreg GREEN, dupkeys GREEN.

## Owed
- Laptop/PC pair eyes-on of the real end screen after a loss (the cloud pair checks the label the end screen prints, not a rendered loss).
