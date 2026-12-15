# AA7 load time at 6 players: PARKED 15 Dec 10:30Z for K4_WAVEMIX (top priority). Claude2 cloud. Fiction: a video game.

Measured in the cloud on v7e (tree /root/w/v7e = 40c89b29 + v7d + v7e, cloud stand-in art), with a real ENet pair. Probe: tests/v70aa7/aa7_probe.gd and aa7_load.sh (uncommitted, in /root/w/v7e).
- **Probe options:** AA7_COLD=1, AA7_PACK=<pck>, AA7_PRELOAD/AA7_LIST/AA7_EACH (experiments).
- **How the host starts:** it presses Start the moment each joiner says ready. There is no harness wait.

## Where the 25 s went
The Y4 SAFE pair's "25 s" was measured from the source tree. It splits into:
- the j60 harness host's fixed wait of about 5 s, which a real host does not add;
- about 20 s of the joiner's own boot.

| run (1 joiner, launched after the host is up) | first frame | on foot |
|:--|--:|--:|
| source, cold (OS cache dropped, fresh dirs) | 24.0 s | 26.3 s |
| source, warm | 21.1 / 19.9 s | 23.2 / 21.5 s |
| **exported pack** (binary scripts, as the PC ships), warm | 13.4 / 12.6 s | 14.0 / 13.1 s |

- **At six players:** host + 5 joiners launched together on 4 cloud cores reach on foot at 37-48 s (cold) and 37-40 s (warm). That is CPU sharing in the cloud: on a LAN each player has their own machine. Everyone waits for the slowest machine, then about 1-2.5 s for START.

## The finding: GDScript compile is most of the load
- **How much is compile:** the boot loads 928 scripts (187k lines).
  - Compiling them up front costs 17.9 s from source and **9.9 s in the pack**.
  - After that, the rest of the boot is about 5 s (source) and 3.2 s (pack).
- **Threaded compile helps nothing.** load_threaded_request on all 928, with and without sub-threads, gave the same time: compile is serialised.
- **The strategy-game client is compiled for a desert joiner.** client/ = 197 scripts, about 4.9 s of the 9.9 s in the pack.
  - The big entry is `client/hud/esc_menu.gd`: its preload closure is 411 scripts and 95k lines, with traffic_runtime, dev_panel_v58, drop_m04, galaxy, etc.
  - It is reached by `load()` from fps/systems/demo.gd and fps/systems/quit_clear.gd, and from fps/v58/level_menu_v58.gd.
  - net_soldiers_seat.gd's closure is 177 scripts and 37k lines.
- **Top first-load costs in the pack:** dev_panel_v58 1.8 s, traffic_runtime 1.4 s, drop_m04 0.8 s, esc_pause 0.7 s. These include their deps.
- **Non-script stages left (pack):** d: rocks 1.4 s, cities+occluders 1.2 s, build_actors 1.2 s.

## Cut candidates (not built yet)
1. Don't compile the strategy client on a desert/FPS boot: make esc_menu (and the demo.gd/quit_clear paths into it) lazy, or move the R23 Esc path off esc_menu. The estimate is up to about 4-5 s of a 13 s pack load; this is a GUESS until it is built and measured.
2. Look at net_soldiers_seat's 177-script closure on a joiner.
3. rocks / cities build (1.2-1.4 s each): spread over load-screen frames (watch the stutter).

**Owed:** a PC row with LOADLEDGER on the real pck (cloud CPU is not PC timing).
