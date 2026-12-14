# FBV01 (REFILL 33): FBV-01 Round 3 buildings behind fbvisual_v70, for MONDAY. Claude2, cloud, 13 Dec 2026 22:13Z; v2 22:30Z (Claude1 22:17Z: fit folded in, env switch added). Fiction: a video game.

**v2 REPLACES v1:**
- Use `fbvisual_v70_R3_v2_on_G17STACK.diff` (45c6e343). v1 is deleted.
- The prompt fit now runs as the prompt's own Label3D, so there is no extra node and boot_world ON is exactly +17.
- `REACH_FBVISUAL_V70` (on/off wins over the json) is added. PLAY_SAFE line: `set "REACH_FBVISUAL_V70=off"` (PLAY_SAFE_line.txt).

## Result
- **Switched diff:** `fbvisual_v70_R3_v2_on_G17STACK.diff` (45c6e343). It is text only (no binary hunks).
  - It applies clean on G17STACK (4a33c54b = G17 + v3 + N1b + Z1 + diff-03 + seatbool + stalltp) and also clean on G17 alone.
  - The flag is `fbvisual_v70: false` in data/v70/fbvisual.json, Astra's file unchanged.
  - Env `REACH_FBVISUAL_V70` (on/off) wins over the file. It is added to finish.gd enabled(), the one reader.
- **Binaries** go in through `PC_COPY_LIST.txt`: 6 GLBs and 2 .res files, with sha256 and bytes.
  - They come from sync to_claude2/FBV01_R3/game/.
  - All 14 game files in the drop match Astra's SHA256SUMS.txt (checked in the cloud). Its other 203 rows are review media and evidence that is not on sync, so they could not be checked.
- **Buy prompt fit:** gauge PASS at 16:9, 16:10, 21:9 and 4:3, with and without head motion. The red control FAILs.
- **Collision:** zero change. The in-game hash is identical with the flag OFF and ON (766 bodies, 21,652 shapes). A red arm with the collision source turned off changes the hash.
- **Goldens (cloud):**
  - Flag OFF moves nothing against the base (the =off proof).
  - Flag ON moves only boot_world: OmniLight3D +17 and nodes +17, exactly Astra's numbers (v2).
  - REACH_FBVISUAL_V70=off on the ON arm = base, 0 fields.

## 1. What the diff does
- **anvil_layout.gd, desert_game_node.gd, fortturret.gd:** Astra's 3 script changes (evidence/loader.diff) merged into the current file.
  - anvil_layout: 0 offsets. desert_game_node: offset 2. fortturret: offset 1.
  - Unrelated stack changes are kept: fps3drec, gfxlevel, hangarstrip in desert_game_node, and the CRV changes in fortturret.
  - anvil_layout.gd is byte-identical to Astra's carried copy.
- **data/v70/fbvisual.json, fps/v70/fbvisual/finish.gd (+ .uid):** carried unchanged.
- **NEW fps/v70/fbvisual/promptfit.gd (+ .uid):** the flight desk prompt fit, `extends Label3D`.
  - attach() gives the prompt's own Label3D this script, so there is no new node. Text, font, size and anchor stay.
  - It is called from the FBV block of desert_game_node, so only with the flag on, and only for ReqTerminal_airpad.
  - Checked in the real desert boot (logs/fit_attached_ingame.txt): the prompt label runs promptfit.gd, is processing, keeps its 3 lines, and has offset 0. The door sign is untouched.
- **finish.gd enabled():** + REACH_FBVISUAL_V70 env read (off/0/false -> false; on/1/true -> true; otherwise the json).
- **NEW tests/v70fbvisual/:**
  - g_promptfit.gd (the gauge)
  - on_*.gd (golden ON arms that set the flag in memory only)
  - p_collision.gd (the collision hash)
  - p_fitattached.gd (the in-game attach check)
- Checked: hangarstrip (crv13) does not touch the dressed terminals. They are children of game.req_v58, not of world, exterior or presentation.

## 2. Buy prompt (cue.offset.y = -96 only while the near view clips)
- Each frame, the node projects the prompt's **offset-0** text top into the active camera.
  - The top comes from the font (3 lines x 50 px x 0.0024 = 0.36 m block). Label3D.get_aabb() cannot be used: a billboard label pads its box to 0.793 m and only rebuilds it on the next frame. This was measured, and it was the first gauge bug.
  - If the top is above the screen, it sets offset.y = -96, which moves the text 0.230 m down.
  - It goes back to 0 when the top is 24 px inside the screen, when the player is further than 6 m away or the label is behind the camera, and when the node leaves the tree.
  - Because the test uses offset-0 geometry, the fitted state cannot feed back into it.
- Font, scale, anchor, text and trigger are unchanged.
- **Gauge** `tests/v70fbvisual/g_promptfit.gd`. It is a stand-in of the desk exactly as req.gd and reqinside build it, with the infantry camera (fov 75, KEEP_HEIGHT, eye 1.75 m).
  - Walk: from the door (28.5, z 23.5) to 0.65 m in front of the terminal, then a 73 deg yaw sweep, then out to 7 m.
  - Pitch 0 and -15 deg, with and without head motion (bob 0.04 m at 2 Hz, nod 2 deg, roll 1.5 deg).
  - Four aspects: 1280x720, 1280x800, 1680x720, 960x720.

| aspect | pitch 0: fitted at | missed | pitch -15: fitted at | missed | chatter | offset after exit |
|---|---|---|---|---|---|---|
| 16:9, 16:10, 21:9, 4:3 (still and moving) | 0.89-1.32 m | 0 | 0.89-2.34 m | 0 | 0 | 0 |

- RESULT **PASS**: 16/16 rows (logs/promptfit_gauge_ON.log).
- Red `--red=nofit` (the delivered prompt with no fit): **FAIL**, 16/16 rows, 300 samples where -96 would have shown all 3 lines but 0 did not (logs/promptfit_gauge_red_nofit.log).
- The vertical result does not depend on the aspect ratio, because the camera keeps its height (KEEP_HEIGHT). Wider screens only show the prompt over more of the yaw sweep.
- **Limit (measured, for Costa to know):** closer than about 0.9 m, the prompt's anchor sits 0.65 m over the eye. No 96 px step shows all 3 lines there, at either offset. That is 48-86 samples per row, at the terminal itself. Astra's -96 is right for the walk-up; standing right at the terminal you still have to look up. A bigger step would hide the text at the walk-up distance. This was not changed (Astra's value is kept).

## 3. Zero collision change (COLLISION_CHECK method)
- **Sources:** the diff touches no collision file. Anvil collision comes from data/v66/desert/anvil_collision_art.json and the *_collision.glb files. fortturret's hulls are built in code. `finish.asset()` only swaps the 6 visual GLBs in its PILOT list, and none of them is a collision GLB. Astra's own check stands: geometry, bounds and transforms are identical to R2, and 22 collision GLB pins match.
- **In the game (cloud):** `tests/v70fbvisual/p_collision.gd` boots the desert like boot_world, then hashes every CollisionObject3D (class, layer, mask, transform in mm) and every CollisionShape3D (shape params, transform in mm).
  - OFF: 766 bodies `3ca222e51ea8aa27`, 21,652 shapes `996a4385e2251c55`.
  - ON: the **same** two hashes.
  - Red (ON + REACH_ANVILCOLL_V66=off): 759 bodies `0f73dc1c...`, 21,642 shapes `59b59c71...`. The hash does change when collision changes.
  - logs/collision_hash.txt.

## 4. Goldens (cloud stand-ins; deltas count, absolute numbers are cloud numbers)
Setup:
- Three arms: base = G17STACK tree; off = base + this diff, flag false; on = the same with the flag set in memory (tests/v70fbvisual/on_*.gd; the json stays false).
- The cloud has no original building GLBs. Both trees got the V2 GLBs copied under the original names, so the buildings load in all three arms.

| golden | base vs OFF | OFF vs ON |
|---|---|---|
| boot_world | **0 fields** | v2: classes.OmniLight3D 156 -> 173 (**+17**), nodes_total 25,761 -> 25,778 (**+17**), nothing else. Surfaces 1,757 = 1,757 (see note). (v1 had +18 with a separate fit node) |
| wave_schedule | 0 | 0 |
| flight_tape | 0 | 0 |
| hit_table, damage_table, soldier_trace | 0 | 0, but **not judged**: the cloud dumps are empty (no soldier GDExtension and no nav_soldier.bin). These three stay PC rows |

- **=off proof:** with the flag false, every golden that ran is byte-identical to the base.
- **Env proof (v2, boot_world):**
  - ON arm + `REACH_FBVISUAL_V70=off`: equals base (0 fields). This is the red.
  - Plain golden script + `REACH_FBVISUAL_V70=on`: OmniLight +17, nodes +17, the same as the memory ON arm.
- **PC expected ON boot_world:** OmniLight3D 177 -> 194, nodes 32,362 -> 32,379, surfaces 7,737 -> 7,744. These are Astra's numbers, unchanged.
- Surfaces did not move in the cloud because the cloud's "original" GLBs are the V2 files themselves. The PC's +7 comes from the family material merge on the real R3 files and cannot be reproduced here.
- The SCRIPT ERROR counts (313 for boot, 1,162 for tape) are identical in all three arms. They come from cloud stand-ins (no GDExtension, missing art), and none names fbvisual or promptfit.

## 5. PC rows before turning it ON (PC only)
1. **Apply.** Apply the diff, copy the 8 binaries from PC_COPY_LIST.txt and check each sha256, then let Godot reimport. Do not copy import caches.
2. **Goldens, flag OFF.** All 6 must match the fixtures with no re-record (the =off proof on the real tree).
3. **Goldens, flag ON** (`REACH_FBVISUAL_V70=on`, or the memory arms tests/v70fbvisual/on_*.gd). Only boot_world moves, by OmniLight3D +17, nodes +17, surfaces +7. The other 5 match. Re-run boot_world with `=off`: it must be back to the fixture.
4. **Draws at 20 m** (survival, noon, Astra's 4 cameras), flag ON vs OFF.
   - Expect about +20-30 per station: Air Pad 263 -> 285 and Depot 251 -> 272 per COST.md; Command 927 -> 932; wide 831 -> 876.
   - Shadow draws should be unchanged (Air Pad 26, Depot 118).
5. **Memory:** about +28.9 MB for the three models (COST.md: 28,887,124 bytes; active texture set estimated at 18 MiB). Record the memory row flag ON vs OFF on the same walk.
6. **Frame time at G200** (200 soldiers, the PERF GATE walk, pck vs pck), flag ON vs OFF. Report ms and fps.
7. **Prompt in the real game.** Walk into the flight office at 1920x1080 and at one ultra-wide. The 3 lines should show from the door to about 0.9 m, and the prompt should drop then and return at 0 when you leave. Watch for any flicker.
8. **Collision:** run `p_collision.gd` (with and without `--fbv=on`). The two hashes must match.

## 6. PLAY_SAFE
- `set "REACH_FBVISUAL_V70=off"` (PLAY_SAFE_line.txt, CRLF).
  - It is harmless while the json is false.
  - It is the off switch once the json goes true.
- make_playsafe.py will not list it, because fbvisual.json has Astra's top-level key, not a `flags` block. Add the line by hand. check_names will find the literal in finish.gd.

## Files
- fbvisual_v70_R3_v2_on_G17STACK.diff
- PLAY_SAFE_line.txt
- PC_COPY_LIST.txt
- logs/: gauge, red, collision hashes (v1 + v2), golden dumps for every arm (incl. v2 bw_on2/off2/envoff/envon), fit_attached_ingame.txt, summary.txt
- SHA256.txt
