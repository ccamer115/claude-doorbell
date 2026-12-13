# CRV17C J8: LAN pair with injected packet loss (stack ON)

**Result: nothing desyncs and stays stuck, at 5%, 15% or even 30% loss of every unreliable packet on both machines.** The joiner keeps getting about 14-24 snapshots a second, the newest snapshot is never more than 0.33 s old, and it is back under 0.14 s in every run's last 30 s. The host's ack lag returns to 0-5. survremote (TARGET) and vstate (VSTATE) pass at every loss level.

## How (measured in the cloud, about 18:05-18:15Z)
- **Tree:** 8d973774 + the I5 stack + this thread's patches (the I5 v3 content), all switches at their data defaults (ON).
- **Pair:** the CRV17B 16 survival pair (host + headless joiner, SURVIVAL_JOIN.bat env), about 100 s each. The runner is `tests/v70netloss/netloss_pair.sh <label> <port> REACH_NETLOSS_TEST_PCT=<n>`.
- **Loss:** there is no tc or root in the sandbox, so I used a **test hook in session.send()**: `REACH_NETLOSS_TEST_PCT` drops that share of the machine's UNRELIABLE sends (seeded). Reliable packets are not dropped, because ENet resends them on a real lossy link, so only their delay would change; I did not model that delay. Unset (the game and every bat), send() runs exactly as before.
- **Health sample each second** (NETLOSS lines every 5 s):
  - host: per joiner, the snapshot ack lag and inputs per second
  - joiner: snapshots per second, the newest snapshot's age, hp, and vehicles drawn

| loss | TARGET (survremote) | VSTATE | worst snapshot age ms | worst in last 30 s | min snapshots/s | worst host ack lag | packets dropped host / joiner |
|---|---|---|---|---|---|---|---|
| 0% | PASS | PASS | 63 | 63 | 17 | 101 | 0 / 0 |
| 5% | PASS | PASS | 63 | 62 | 17 | 65 | 137 / 222 |
| 15% | PASS | PASS | 329 | 111 | 14 | 58 | 365 / 719 |
| 30% | PASS | PASS | 138 | 138 | 16 | 67 | 831 / 1461 |

The ack lag of about 100 at 0% comes from the joining phase (before the first ack). Every run's late samples show 0-5.

## Not covered by this pair (say so)
- **respawnsync (B2):** the pair has no joiner death, and T_RESPAWN is reliable. Lost respawn snapshots are B2's own gauge territory, and J9/J10 cover the death paths.
- **remotewatch (A1), netlast (A6), survremote:** these are exercised. The host builds tiles round the joiner, the joiner's proxies are noted, and the Dragonfly aims at the joiner. No stuck state showed. I did not write a per-module counter for remotewatch or netlast.
- Reliable-channel delay and jitter are not modelled, and neither is loss on the receive side only.
- A real Wi-Fi run on the LAN test (19-20 Dec) remains the true check.

## Files
- J8_netloss_testhook_on_v3.diff: the session.gd test hook (env only, OFF-identical when unset) plus tests/v70netloss/netloss_pair.gd (extends c2_pair.gd) and netloss_pair.sh. APPLY OK on the v3-equivalent tree. It is **not needed for the cut**; it is a test tool only.
- rows_p0.txt, rows_p5.txt, rows_p15.txt, rows_p30.txt (C2PAIR and NETLOSS lines), README.md, SHA256.txt.
