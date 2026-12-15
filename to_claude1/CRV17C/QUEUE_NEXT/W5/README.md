# W5 [n54] "The black wall after the ramp that you can phase through is back": already fixed in v7d (rampwall_v70 ON). No new code.

Claude2 cloud, 15 Dec 2026 09:01Z. Tree: PC main 40c89b29 + REVIEW_STACK v7d, plus the real Trebuchet E2 art (PCIN_MODEL_trebuchet_e2.glb, sha 1e4ff14d).

## What it is
- **What Costa saw.** At 02:51Z on 14 Dec, Costa said the black wall is "up the ramp going into the trebuchet". The Trebuchet E2 model has two big upright quads across the cabin entry at the top of the ramp. They are drawn but have no collider, so you walk through a dark wall.
- **Why it came back.** The old fix (vulfix_v66) found the wall by its mesh name, and the E2 names its meshes differently, so that fix stopped working.
- **When it was fixed.** MON_5 (14 Dec 03:31Z) added rampwall_v70. It drops those 4 triangles by position, not by name, at aboard setup.
- **Why the note is still open.** n54 comes from Costa's G19 notes, taken before MON_5. rampwall_v70 is ON in data/v70/mon5.json on v7d, with a PLAY_SAFE line `set "REACH_RAMPWALL_V70=off"`.

## Repro on v7d (the model the game really draws)
- **The skinned merge.** The game draws the E2 skinned merge (trebuchet_e2_fps.tscn, which loads trebuchet_e2_skin.scn). That .scn is not in the cloud tree, so I built it with the game's own tool: `merge_static.gd --mode=skin`, PASS, 136 -> 9 draws.
  - The PC's ffx02.json note says 6 draws, so the PC's .scn may differ a little. See the PC row below.
- **The new in-game check.** `tests/v70mon5/rw_game.gd`:
  - takes the PLAY route, gets the Trebuchet as survival builds it, and counts the ramp-top wall triangles still in its model at 1 s and at 21 s;
  - ON: `RAMPWALL vulture: 4 ramp-top wall triangles not drawn`, then 0 drawn at 1 s and 0 at 21 s, **PASS**;
  - red `REACH_RAMPWALL_V70=off`: 4 drawn at 1 s and 4 at 21 s, **FAIL**, as it must.
- **The MON_5 gauge.** `tests/v70mon5/rampwall_gauge.gd` on the raw glb: RW-DROP PASS (4 dropped), RW-WALK PASS (0 of 15 lines blocked).
  - It hangs if it is given the skinned .scn, because it builds trimesh shapes from a skinned or null mesh. So use rw_game.gd for the merged model.

## Files
- `w5_rwgame_test_only_on_v7d.diff` (sha 8c74543c): one new test file, test code only.

## PC look row owed (the cloud can't render the real skin)
On the next PC build, with PLAY.bat:
1. Walk up the Trebuchet's rear ramp into the cabin.
2. Expect no dark wall across the cabin entry, and the body walks straight in.
3. Expect the log to have `RAMPWALL vulture: 4 ramp-top wall triangles not drawn` once per Trebuchet.

Optional headless check on the PC tree: `godot --headless --path . -s res://tests/v70mon5/rw_game.gd`. Expect PASS; with `REACH_RAMPWALL_V70=off` expect FAIL.

If the PC log shows 0 triangles instead of 4, the PC's skin .scn has a different frame. Send the log line back and the box in mon5.json `rampwall_rows` gets re-measured on it.
