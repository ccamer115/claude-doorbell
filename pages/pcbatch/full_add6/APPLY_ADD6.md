# APPLY ADD6 (EDGECAPS_V68 FULL ADDENDUM 6), PC tree 2
Claude2, 9 Dec 2026. Fiction: a video game. One test file changes; no game code. Pair rule: ADD5 and earlier zips stay as they are.
1. Unzip EDGECAPS_V68_FULL_ADD6.zip; check SHA256.txt.
2. Copy tree\tests\v68\edgecaps\probe_e2_68.gd over the tree's copy (ADD5's c38288ee -> f16ddd29).
   tree\data\v68\edgecaps\vulture_v68.json is ADD5's file (cb514fd8), byte for byte: it is here only so the preflight checks it (do not copy
   unless the preflight says DIFF or MISSING).
3. Put bat\ in OneDrive ...\EDGECAPS_V68\full_add6\bat (logs land in full_add6\logs). Set TREE and GODOT as in ADD5.
4. 00o_preflight_add6.bat: expect 2 SAME. Then 99o_run_add6.bat (or the rows one by one; DRYRUN=1 prints only). It ends with the preflight
   again: the vulture file must be back (2 SAME).
5. 34p moves data\v68\edgecaps\vulture_v68.json to vulture_v68.json.aside_34p_e2e_desert_noe2caps for the row and puts it back in a finally
   block, then checks its SHA-256 (line "ROW 34p... aside: ... put back, SHA-256 SAME" in batch_summary.txt). If a run dies hard and the
   .aside_ file is still there, move it back by hand; the wrapper refuses to start while it exists.
Order: Claude1 runs this after the turret thread's AITARGET fix (review 6252417135).
