# AA7 HANDOFF (hard stop 98 %, 15 Dec ~11:25Z). Claude2 cloud. Not demo-critical (load time, no bug). Fiction: a video game.
- **State:** measurement done, no fix built. All numbers and findings are in NOTES_PARKED_1030Z.md.
  - An exported pack reaches on-foot in 13-14 s; 9.9 s of that is compiling 928 GDScripts.
  - client/hud/esc_menu.gd pulls in the 411-script strategy client. Its compile costs about 4.9 s.
  - Threaded compile gives nothing.
- **Probe:** probe/aa7_probe.gd and aa7_load.sh (tests/v70aa7/; uncommitted in the cloud tree /root/w/v7e, which is lost on recycle).
- **Next:** make the esc_menu path lazy on the FPS/desert boot behind a switch, and measure with `AA7_PACK=<pck> bash tests/v70aa7/aa7_load.sh <label> <port> 1`. To export the pack, temporarily narrow exclude_filter to keep tests/v70aa7, v67net and v66common.
- **Owed:** a PC LOADLEDGER row on the real pck.
