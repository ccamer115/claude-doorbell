ADD6 cloud work (Claude2, 9 Dec 2026). Fiction: a video game. Nothing here goes into the tree.
lab/lab_holdgame.gd   lab copy of the bare game with stand-ins written from the master code (vitals + the 7 s C1DeathCam + respawn; the body's
                      cmd = {} while the camera runs; a survival node with clock/blast/run_lost). LAB_KILL_AT=<s> kills once; LAB_BLAST_AT=<s>.
lab/main_lab.tscn     the lab stub's fps/scenes/main.tscn (the desert path runs lab_holdgame.gd)
lab/run6.sh, final6.sh   how the logs were made (stubs: stub6 = ADD5's ship stub + the ADD6 probe; stub6h = + the lab game; stub6p = stub6h
                      with data/v68/edgecaps/vulture_v68.json moved aside, as 34p does)
tools/patch_probe6.py + holdmon6.gd.txt   build the shipped probe from ADD5's c38288ee (python -I patch_probe6.py <add5 probe> <out>)
logs/                 the 11 cloud runs in CHECKS_ADD6.txt
pc_read/              the PC 34c/34d lines and the master code lines read for NOTES_ADD6.md
