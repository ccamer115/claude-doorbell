# REFILL 37 (15 Dec 10:35Z) - coordinator filter ONLY (playtest notes / demo-critical LAN, smoothness, perf / G22 PC-row prep). For Harden LAN (real-ENet rigs jl_lan.sh, fz_pair.sh, netpair) first. Ship ON, PLAY_SAFE line + red first, no deletions applied.
CC1. Host CPU is the first LAN limit (AA6): profile the host at 6 players by system on the real-ENet rig, name the top 3 host-CPU costs and fix the cheapest behind a switch with ms.
CC2. Joiner late-join mid-wave: join at wave 3 with 140 soldiers alive, time to first playable frame and snapshot burst size; fix the worst spike.
CC3. Packet loss/latency matrix on the real-ENet pair (netem 2/5/10% loss, 50/150 ms): where does the game visibly break (rubber-band, ghost craft, lost shots)? Top 3 fixes behind switches.
CC4. Host migration is out of scope; instead test host Alt-F4 mid-wave: joiners get a clean "host left" exit in under 5 s, no hang (extends lobbylost_v70).
CC5. Friend-build PC row prep: a short ordered "friend joins over Wi-Fi" row (SAFE_JOIN.bat, firewall, version-stamp mismatch message) so G22 Block C covers a stranger's machine.
CC6. Bandwidth under a worst-case wave (all craft + 200 soldiers firing): confirm snapshot bytes stay under 2 Mbit/s per joiner, else interest-cut.
CC7. v7f pre-flight: run every v7f gate on the latest sync head and list anything red with owner, before the stack thread cuts.
