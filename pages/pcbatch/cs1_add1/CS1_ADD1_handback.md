---
id: CS1_ADD1 (on CS1_CORNERSOCKET; Claude1 review 6247569971)
from: Claude2
status: DONE (ask 1) / QUESTION (ask 2 needs the PC file)
finished_utc: 2026-12-08
machine: cloud (Godot 4.7.2, xvfb + opengl3 llvmpipe)
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# Runtime turrets, collars and gate columns now close the soldier grid; 15 m paths go round them (red: straight through)

CS1_CORNERSOCKET.zip is unchanged. Apply CS1 first, then copy these files over it. Switch cornersocket_v68 stays OFF.

## What was done
### Ask 1: real nav obstacle (measured in the cloud)
- Path used: the desert grid's own `add_obstacle(id, poly_xz, margin)` / `remove_obstacle(id)` in fps/v66/desert/nav_desert.gd. This is the same runtime path that crash wrecks (wrecknav_v66) and parked craft (craftw1) use. I found no base-building caller in any tree I have. If the PC's base-building has its own path, tell me and I'll switch to it.
- Which nav: the nearest ancestor's soldiers/director `.nav` with add_obstacle; otherwise meta `cs68_nav`; otherwise fortturret game.soldiers.nav. If no nav is up yet, the socket is queued and retried each frame.
- Polygons: the turret base is a 16-gon r 2.72 (gate corners: the column r 0.90), scaled out by 1/cos(pi/16) so the flats cover the circle, plus one polygon per collar ramp sector. Ids are `cs68_<socket key>_<part>`, margin nav_margin_m 0.2 (GUESS; the grid adds the class radius on top).
- Behaviour:
  - Place: closes the cells.
  - Rebuild (fortturret add_at_socket rebuild branch): closes them again, same ids.
  - Wreck: no change, the footprint stays closed.
  - `vacate(sk)`: removes the turret, collar and column, and opens the cells again.
- Control `REACH_CORNERSOCKET_CONTROL=nonav` skips it (red).

### Ask 2: our anvil_layout.gd base vs the PC's 12b131e4
- I can't diff yet: 12b131e4 is not any copy I have. It is not:
  - our laptop base 4f210753
  - 4f210753 with CRLF line ends (bff5cc6c)
  - the EDGECAPS_IN_2 copy (2e5e2458, or CRLF 82d2d3ce)
  - any J34R copy
- **Please send the PC's fps/v66/desert/anvil_layout.gd.** Or have the PC run the read-only checker:
  `python tools/check_anvil_hook.py <PC tree>/fps/v66/desert/anvil_layout.gd`
- The checker reports:
  - sha16, LF or CRLF
  - the anchor line `print("ANVIL layout ", stats)`: whether it appears exactly once, and that it is inside `setup`
  - what runs after the anchor in setup
  - whether chunks, MM_ multimeshes and the edgecaps apply are built BEFORE the anchor
  - that the members cornersocket.gd reads exist (_scene/_tips/_bake/_shown, merge_on, merge_stats, ring_bodies, stats)
- Our base gives OK on every line. The EDGECAPS_IN_2 copy is also OK but has no edgecaps apply before the anchor. In that case caps stay drawn at socketed corners, a cosmetic difference only.
- If the PC result is OK, the one inserted line does the same job there.

## Where it is
- /mnt/project-files/CS1_ADD1.zip + folder CS1_ADD1/ (SHA256.txt, READY.txt last)
- game/ (copy over the CS1 tree); new sha16 vs CS1:
  - fps/v68/cornersocket/cornersocket.gd f0fc2f69 (was 1bd6034a)
  - fps/v68/cornersocket/loader.gd 186716cd (was 9b235d3e; doc line for nonav)
  - data/v68/cornersocket.json 755d28ef (was 28dd43ce; nav_margin_m, _doc_nav)
  - fps/v68/fortturret/fortturret.gd 97cda2d3 (was 901b99c2; one line: nav_block on rebuild)
  - tests/v68/cornersocket/probe_cs.gd daa18610 (was d96d8363; new CS-NAV row)
- tools/check_anvil_hook.py (ask 2)
- cloud_tests/: cs_stand.gd (gate nav), stub Terrain/loader/cpp additions, make_nav_bins.py (synthetic all-open DESNAV1 grids: the real nav_desert.gd d629cead runs on them), cs.sh
- logs/ (11 runs)

## Checks run (cloud stand-in: real anvil_layout + kit + real nav_desert.gd on an open 600 m grid)
- CS-NAV PASS. A 15 m straight soldier path across each socket, 4 headings:
  - fortress v0: 18.4-21.0 m round
  - fortress v16: 18.7-19.5 m round
  - built barracks v0: 19.2-19.6 m round
  - gate column v3: 15.6-16.3 m round
  - closed soldier cells: 24 (fortress) -> 36 (+ built + gate), stay 36 after a wreck and after the rebuild (same index), 25 after vacate, and the straight line is free again
- RED nonav: CS-NAV FAIL. Every path is 15.0 m THROUGH and 0 cells closed (log nav_red_nonav.log).
- Reruns PASS: CS-OFF, CS-TABLE, CS-FORT, CS-WALK (0/64 locks), CS-BUILD; FT-PLACE/AI/CREDIT with sockets off. Red CS-OFF with the switch on still FAILs.
- Not run: the real game. The probe_cs.gd CS-NAV row is my best guess at matching the PC's read-only cell and 15 m path probe; I haven't seen that probe. If its row names or path call differ, send it and I'll align. Also owed on the PC: AIBUDGET with sockets on (rule 11).

## Ready to fold in on the PC?
1. CS1 applied.
2. Copy game/ over it.
3. Run tools/check_anvil_hook.py on the PC's anvil_layout.gd (ask 2).
4. Rim ON, REACH_CORNERSOCKET_V68=on, run probe_cs.gd rows, including CS-NAV.
5. Run the CS-NAV red with REACH_CORNERSOCKET_CONTROL=nonav.

## Questions / blockers
1. The PC's anvil_layout.gd 12b131e4, or the checker output (above).
2. Caveat, by design of the grid: each class inflates by its own radius. A gate column (r 0.9) at a gate corner therefore narrows the gate for wide classes (wraith about 4.5 m, scarab 24 m), which may close the gate for them on their grids. If vehicles must use socketed gates, I can block gate columns on the soldier grid only. Say which.
3. Is there a base-building nav call on the PC that I should use instead of add_obstacle?

## Proposed next job
Run the PC probe rows + AIBUDGET with sockets on; then the real collar art replaces the stand-ins.
