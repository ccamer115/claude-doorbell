# tacmapreal_v69: OFF until one PC row (reason written 2026-12-14T14:43Z)
What: Costa 10 Dec 11:57Z asked for it ("the tactical map should actually take its data from the real map"). The 3D tactical map binds the world's own height + splat textures and copies the world's buildings/bridges/crash site/big rocks onto the map.
Why still OFF: no recorded run of its gauge anywhere on sync/mailbox (searched the tree's .md files, doorbell notes, project files: nothing). Its gauge reads rendered pixels (R3 roads >= 60 % road colour, R4 Anvil >= 400 px) and needs the real splat/height textures; the cloud tree has none of the splat PNGs (gitignored), so it cannot be proven here.
Deciding PC row (one run, windowed, ~5 min each arm):
  ON : V68 PLAY.bat env + REACH_RIDGEFIX_V68=on + REACH_TACMAPREAL_V69=on, godot --path . --script res://tests/v69tacmapreal/ri_tacmapreal.gd  -> TACMAPREAL-RI-ALL PASS 5/5
  OFF: same with REACH_TACMAPREAL_V69=off -> R1-R4 FAIL (the row expects FAIL)
  plus the R2 HARVEST frame line (never over budget + 3 ms).
If both pass: flip data/v69/tacmapreal.json flags.tacmapreal_v69 true + PLAY_SAFE set "REACH_TACMAPREAL_V69=off". Proposed ON date: the first PC slot after tonight's review (15 Dec).
