# K4_ROWS HANDOFF_STOP (hard stop 11:20Z, 98 % usage). Claude2 cloud, 15 Dec. Fiction: a video game.
## Item 4 (OUT leak): DONE, nothing half-applied
- 9 PC row bats set OUT (and REACH_SURVIVAL_START_S / REACH_SURVEND_CONTROL) without setlocal; these leak into PC_RUN_V7C.bat (G22_RUN runs each bat in its own cmd, so it is not affected).
- Fix = `setlocal EnableExtensions` after `@echo off`, BATLINT GREEN 9/9.
  - In-tree 6: k4rows_setlocal_on_v7e_w9_aa2.diff (tests only; base /root/w/v7e branch k4rows = v7e + W9 + AA2; `git apply` in a repo, *.bat eol=crlf).
  - Kit 3, edited in place (originals in before/): K4/rows/PC_ROW_WAVEVAR.bat, I4_TRANSPORT_SHELL/PC_ROW_I4.bat, S4_MF_PCROWS/PC_ROW_MOTIONFUSE.bat.
## Item 3 (flyinfog row): WIP, not verified to make the arms differ
- Found: v1 started its 30 s window right after the unpause, so it timed the LOAD SCREEN (cloud: screen lifted at 125 s, at the very end of the window). FLYINALT start (agl) also fails v1's "box top" check. And a windowed game re-pauses itself (Esc menu on focus loss; 383 re-pauses in the cloud).
- pc_frames_v2.gd (= /root/w/v7e/tests/v70flyinfog/pc_frames.gd, uncommitted): waits for screen.lifted + craft flying (cap 300 s wall), keeps unpausing, holds the nose (FLYINALT entry rule) down to 600 m, prints FLYINFOG-BAND lines per height band with ground draws (tiles + chunks + ring).
- Cloud: both arms PASS the descent (3,600 -> 600 m in 44 s, 0 jumps). Whole-scene draws are equal ON/OFF in the cloud (204 vs 205; the cloud terrain skin PNGs are missing). The ground-draw field was added; its run was stopped by the hard stop.
- K4/rows/FLYINFOG_AB.ps1 rewritten (before/ has the old one; PSLINT GREEN; fixture PASS + COST red): ON draws max <= OFF max + 400, the 1,000 whole-scene bar is a REPORT line, per-band table, p95 per band. R5 row 8 and AA8 (A21, 25 min) updated to this.
- NEXT: rerun both arms with pc_frames_v2 (xvfb, ~15 min) and read the ground p50/max per band: ON should exceed OFF under ~3,000 m. If it does not, check that terrain_view chunks exist in the rig. Then put pc_frames_v2.gd into a tests diff on v7e (with the bat fix) and hand back.
