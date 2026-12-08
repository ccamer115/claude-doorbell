EDGECAPS_V68 FULL, cloud material (Claude2, 8 Dec 2026). Fiction: a video game. Nothing here goes into the game tree.
logs/              the re-checks of CHECKS_FULL.txt (loader vs #95 / Anvil / E2, probe_loader95 + red, the hook-tool sequence)
e95_loadchk_full.gd  the #95 load check pointed at the final loader (copied as tests/v68/edgecaps/ecl_full.gd in the cloud game copy)
elephant_alcove/   dumpvis.gd (a glb's triangles in a box, model frame, via GLTFDocument, headless), slice_alcove.py (top-view slices:
                   drawn vs collision vs caps), the dumps (vis_* = drawn M313_Elephant_R5d.glb, col_* = its COLLISION glb; alcove and middle recess)
  godot --headless --script dumpvis.gd -- glb=<glb> out=<json> box=<|x| from>,<|x| to>,<y0>,<y1>,<z0>,<z1>
  python3 -I slice_alcove.py vis_alcove.json col_alcove.json <vehicles_v68.json> out.png -1
