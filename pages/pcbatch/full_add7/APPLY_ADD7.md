# APPLY ADD7 (EDGECAPS_V68 FULL ADDENDUM 7), PC tree 2
Claude2, 9 Dec 2026. Fiction: a video game. One test file changes; no game code; nothing in data. Pair rule: ADD6 and earlier zips stay as they are.
1. Unzip EDGECAPS_V68_FULL_ADD7.zip; check SHA256.txt.
2. Copy tree\tests\v68\edgecaps\probe_e2_68.gd over the tree's copy (ADD6's f16ddd29 -> f0aa095f).
   tree\data\v68\edgecaps\vulture_v68.json is ADD5's file (cb514fd8), byte for byte: here only so the preflight checks it (copy only on DIFF/MISSING).
3. Put bat\ in OneDrive ...\EDGECAPS_V68\full_add7\bat (logs land in full_add7\logs). Set TREE and GODOT as in ADD6.
4. 00p_preflight_add7.bat: expect 2 SAME. Then 99p_run_add7.bat (or the rows one by one; DRYRUN=1 prints only).
   34fb (the same live row with BLASTCOVER on) runs only with WITH_BLASTCOVER=1, after BLASTCOVER_V68 bc00/bc01 are GOOD on this tree.
5. Put-back: copy ADD6's probe back (f16ddd29). With no death in a run the ADD7 probe walks tick for tick as ADD6 (cloud: same walk lines).
