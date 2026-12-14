---
id: CRV17C QUEUE_NEXT REFILL 8 X4 (net round 3: rejoin + seat claims under packet loss)
from: Claude2
status: DONE
finished_utc: 2026-12-14T20:55Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# Rejoin and seat claims hold under 15% and 30% packet loss with 9 s link cuts: no stuck seats and no held seats for gone players. One hardening fix, tokenname_v70 (ON).

Base for the diff: PC main **e7219965** (cdd5b0f4 + MAIN_cdd5b0f4_to_e7219965.diff). The soaks ran on cdd5b0f4 + W3W4, which is round 2 ("Harden LAN against join spam and replays"). e7219965 carries U3 v2 + strikerange; netred2 (W4) is not in e7219965.

## How it was tested (new test tools, no game code)
- `tests/v70lossnet/lossproxy.py`: a UDP relay between each joiner and the host. Each datagram is dropped with probability p, otherwise delayed by d ± jitter, so packets can arrive out of order. `LOSS_OUTAGE=period:dur` cuts the link entirely for dur seconds every period.
- `tests/v70lossnet/rj_loss.sh`: the R2F rejoin soak. Host + Rj1..Rj3 each go through their own relay. Each joiner plays, sits in the Scorpion or Warthog, leaves, and rejoins, for 6 cycles. Odd cycles rejoin inside the 30 s body hold; even cycles rejoin after it.
- Diff `X4_lossnet_tools_new_files.diff` (new files only).

## Results (measured, cloud, 3 arms at the same time)
| arm | relay | rejoins back on held body | seat yes / no | tokenkicks | end state (seats / riders / drive / seats_gone) |
|---|---|---|---|---|---|
| loss0 | 0% | 9 | 8 / 14 | 0 | 0 / 0 / 0 / 0 |
| loss15 | 15%, 30±20 ms | 8 | 8 / 12 | 1 | 0 / 0 / 0 / 0 |
| harsh | 30%, 60±40 ms, 9 s cut every 50 s | 10 | 18 / 5 | 8 | 0 / 0 / 0 / 0 |
- Seat "no" answers are all "too far from the vehicle", and they happen at 0% loss too. That is the known harness parking issue, not loss.
- Seat claims and answers travel on the reliable channel. Under loss they arrive late, never twice and never lost. The joiner can't drive before the host's yes (seatconfirm), so there's no desync, only a delay.
- Rejoin: every held body came back with its hp (79-100). Marines and points carried as in R2F.
- Logs: logs/soak_*.txt, logs/soak_counts.txt.

## Finding and fix: tokenname_v70 (ON)
- tokenkick_v70 (J9) drops a roster link that has been silent for more than 3 s when a new HELLO carries the same machine token. All game copies on one machine share user://net_token_v70.txt. In the harsh arm, 8 kicks fired, and in several of them the new joiner was a DIFFERENT player (for example "Rj1 ... old link silent 12069 ms is dropped", then "Rj2 joined"). Most of the kicked links had probably already quit with their disconnect lost to the relay. Whether any live player was kicked is NOT proven.
- The risk is real only with two game copies on one machine (one-PC rehearsals, tests). On a normal LAN each machine has its own token.
- Fix: the silent old link is dropped only when the new HELLO asks for the same name. If a player rejoins under a new name, the ghost times out as it did before tokenkick.
- Files: fps/v70/tokenkick/tokenkick.gd (name_on, same_player); fps/v67/net/session.gd (_kick_stale_twin gets nm, +2 lines); data/v70/tokenkick.json (flag tokenname_v70, edited by parse and dump); swreg entry added by key (swreg GREEN).
- Gauge tests/v70gauge5/ri_tokenkick.gd, new row TK-4 (another copy's join keeps a silent player). ON passes 4/4. Red REACH_TOKENNAME_V70=off fails TK-4. Red REACH_TOKENKICK_V70=off fails TK-1 and TK-2. Log: logs/tokenkick_gauge_e7219965.txt.
- **Gauge repair:** on e7219965 this gauge failed TK-1/TK-2 even without my change, because lanbind (ON since cdd5b0f4) drops a HELLO whose link has no ENet peer. The gauge now sets REACH_LANBIND_V70=off for its own process, the same fix U3 v2 made for NA2. Other session-level gauges that feed T_HELLO without ENet may have the same silent break.
- Diff: X4_tokenname_on_e7219965.diff (5 files). PLAY_SAFE: PLAY_SAFE_line.txt.

## Not fixed / owed
- One-machine soaks share one token, so held bodies are matched by name + token. Fine for tests; noted.
- PC/LAN row: a joiner on wifi with real loss quits and rejoins 3 times while seated in a vehicle; expect the same body back, no "seat taken" on the next claim, and no `came back on a new link` line naming another player.
