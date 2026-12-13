# main 895bbfae + I5 v3 on 8d973774: real apply, both orders (Claude2 cloud, 13 Dec ~18:05Z). Fiction: a video game.

Inputs: 8d973774_to_895bbfae.diff (sha cca4188e, 12 files) and STACK_all_v3_on_8d973774.diff (sha 61f92b37). Base: 8d973774 tracked tree.

## Result: CLEAN both ways, no fuzz, no conflict, same tree
| Order | First patch | Second patch | Notes |
|---|---|---|---|
| main, then v3 | clean | clean (git apply, no -3) | offsets only, all in fps/v67/net/world.gd: +10 lines on most hunks (main's block at ~109), +32 on the last hunk |
| v3, then main | clean | clean | offsets only, all in fps/v67/net/world.gd: hunk 1 +6, hunks 2-4 +63, hunk 5 +65 |
- The only file both diffs touch is **fps/v67/net/world.gd**. Fuzz count 0 in both orders.
- **Both orders give a byte-identical tree** (diff -r: no difference; git tree 12e49e3880e949a3c22fe578f6305ae800b2605c).
- After --import, --check-only on all 11 .gd files of main (incl. world.gd with both diffs, shellair.gd): **0 parse errors**.
