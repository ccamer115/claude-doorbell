# AA6 host network budget at 6 players: about 0.35 Mbit/s out (peak 0.7) plus about 0.6-0.8 Mbit/s in. That fits a Wi-Fi LAN about 10x over. The first limit hit was host CPU, not the network.
Cloud, 15 Dec ~11:30Z, base 40c89b29 (cloud stand-in art), host + 5 headless joiners on 127.0.0.1 over real ENet. All 6 processes share 4 cores, so the host is CPU-starved; see "first limit".

## Measured (JLNETS once a second on the host; only seconds with all 5 joiners in the game)
| run | seconds | host out mean / p95 / max (bytes/s) | per joiner out (mean) | host in mean | host packets out/s | soldiers alive | survival clock |
|---|---|---|---|---|---|---|---|
| start | 85 | 46,839 / 60,302 / 62,725 | ~9.4 KB/s | 73,771 | 170 | 12-16 | 39-111 s |
| late (START_S 1140) | 157 | 44,061 / 70,643 / 83,834 | ~8.8 KB/s | 95,504 | 132 | 12-16 | 1172-1230 s |
| endless try (START_S 1190) | 299 | 42,177 / 67,336 / 88,279 | ~8.4 KB/s | 100,129 | 107 | 12-24 | 1220-1230 s (held) |
- Out = ENet's own total (UDP payload incl. ENet headers, no IP/UDP headers).
- Payload by type (out, the late runs): T_SNAPPART (47) 16.6-21.7 KB/s and T_VSNAP (29) 5.6-17.2 KB/s. These two are ~98 %. T_VSTATE/T_SURV/T_VHULL are each under 0.2 KB/s.
- In > out: each joiner's T_INPUT carries every input the host has not acked yet (at least 6, at most 32, 11 B each) at 60 Hz. With the host starved, acks lag and the packets grow toward 32 records (~350 B).
  - GUESS from the code: on a healthy host (6-8 records) this is ~5-7 KB/s a joiner, not 15-20.
- Joiner frames under this load: 26-33 fps (headless, starved). Joiner memory 550 MB static at 6 players.

## Fits a Wi-Fi LAN?
- Total at the host ~1.1 Mbit/s mean (0.35 out + 0.8 in), worst second ~1.5 Mbit/s.
- GUESS budget: a busy 2.4 GHz 802.11n home link gives ~10-20 Mbit/s of real throughput, so the game uses about 5-15 % of it.
- Packet rate: ~110-170 out plus ~300 in (5 x 60 inputs) a second at the host radio. GUESS: a few % of airtime at low MCS. Fine.
- Snapshots are chunked under the MTU (snapchunk), so there is no IP fragmentation on Wi-Fi.

## First limit hit
1. Host CPU (measured): on this 4-core box the host and joiners slow down (joiner 26-33 fps). In the endless try the survival clock stalled at 1230 s, so the full endless wave (cap 140) never built up. Soldiers alive peaked at 24, not the real wave. This is the limit that bites first, before any network limit.
2. Network, if the host keeps up (GUESS, scaled): soldier rows dominate T_SNAPPART. At the survceil cap of 140 alive (~6x the 24 seen), out would be ~100-150 KB/s (~1.2 Mbit/s). That is still under 10 % of a poor Wi-Fi link.
   - The next network item would be joiner upload when acks lag (input redundancy up to 32): ~20 KB/s a joiner, harmless at LAN rates.

## Owed (PC/laptop row, real art + real cores)
- Host on the PC and 5 joiners spread over the laptop plus PC copies.
- Command: `JL_S=420 JL_NET=1 bash tests/v70joinerlean/jl_lan.sh pc6 26452 5 REACH_SURVIVAL_START_S=1190` (add a real Wi-Fi joiner for the airtime check).
- It needs the AA6 probe diff: AA6_jlnet_probe_tests_only.diff, sha 6e727751. It contains jl_probe.gd + jl_lan.sh and supersedes the S7 probe diff (it adds JL_NET).
- That row gives the real endless-wave bytes. The scaled number above is a guess.

No game change, so no switch.
