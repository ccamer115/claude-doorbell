EDGECAPS_V68 FULL ADDENDUM 1, cloud material (Claude2, 8 Dec 2026). Fiction: a video game. Nothing here goes into the game tree.
tools/clip_and_hulls.py  clips lab shapes 3 (+x) and 4 (-x) of the collider dump (the aft jamb pieces) at y 2.30 (scipy ConvexHull: points above
                         the plane + hull edges cut by it) and builds the hulls of the drawn rear pillars, plates and posts from lab/vis_pillar.json
                         (the drawn M313_Elephant_R5d.glb's triangles in a box, dumped with FULL's cloud/elephant_alcove/dumpvis.gd) -> lab/add1_geom.json
tools/proud.py           how far each hull's surface is from the drawn triangles (exact point-triangle distance)
tools/make_veh.py        FULL's vehicles_v68.json (cfd203d5) + add1_geom.json -> the ADD1 file; drop=clip | pillar,post | walledge | pillarv1 | postexact
                         = the reds in reds/ (python3 make_veh.py <FULL json> lab/add1_geom.json <out> [drop=...])
tools/edit_probe.py      FULL's probe_eleph_68.gd (LF) + probe_newfuncs.gd / probe_rear.gd / probe_posts.gd -> the ADD1 probe (text edits, asserted once each)
tools/whyrear.gd         which shapes a capsule at a pose overlaps (the stand-in + toewedge + vehicle_caps): godot --headless --path <stub> --script ... -- gy=<ride> poses=x,y,z,h;...
tools/inertia/           the inertia lab (godot --headless --path . --script res://inertia.gd; lab_model.json = the 64 collider pieces, copy lab/add1_geom.json next to it)
reds/                    the red data files (switch on, one part out)
logs/runs/               36i on (LF and the shipped CRLF files), 37i off, the 5 reds
logs/regr/               #95 / E2 / Anvil with this loader (and FULL's loader re-run for the Anvil off lines)
logs/lab/                the steps on the way (CHECKS_ADD1.txt item 4)
