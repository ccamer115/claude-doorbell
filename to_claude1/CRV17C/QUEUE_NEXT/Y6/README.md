# Y6 squad below the world after the host respawns: squadwatch_v70 (Claude2 cloud, 14 Dec, 21:04Z). Fiction: a video game.
Base: PC main e7219965 (tree ~/w/e72, commit 6f285f6f). Diff: squadwatch_v70_on_main_e7219965.diff (sha256 965a0ba1).

## Cause (SOAK2 arm 2)
- The host's Marines were made at the landing site. He then respawned at the courtyard 5.6 km away, and they walked after him (squad_v58 follow).
- terrain_collide.gd builds collision tiles only around watched bodies (the player, vehicles, joiner bodies), and soldiers are not watched.
- Away from those bodies the Marines had no ground, so they fell for the rest of the match while alive.

## Default chosen while Costa's answer is pending: ground under the squad (not "squad follows on respawn")
- squadwatch_v70 makes every live member of the player's squad a watched body of the desert collision, with the same 3 x 3 tile ring the player has. A member leaves the list when it dies or leaves the tree.
- Squad behaviour is unchanged: they go where they went before, and the ground is simply there. This is the safest option because it changes no design.
- Teleporting the squad to the player on respawn would be a feel change, so it waits for Costa.
- Hook: one line in squad_v58.tick, twice a second. No-op outside the desert.
- Files: fps/v70/squadwatch/, data/v70/squadwatch.json, swreg entry (GREEN), tests/v70squadwatch/.
- **PLAY_SAFE line:** `set REACH_SQUADWATCH_V70=off`

## Checks
- **Gauge** tests/v70squadwatch/run.sh: survival boot, wait for the fly-in to land (~125 s), make the squad 2.5 km from the player (no ground there), wait 25 s.
  - ON: PASS. Marines -49.9 -> -50.0 m, watched 8 (4 game-made + 4 gauge).
  - Red REACH_SQUADWATCH_V70=off: FAIL, fell 2,742-2,749 m.
- **Goldens A/B** (data flag on vs off, cloud dumps): 6/6 identical.
- **With FF3's snapfix** (Q14R5/U1/snapfix, eea60377): it applies on top of this diff (patch dry-run clean, hunk offset 1 line). They touch different lines: snapfix is spawn placement, this is ground while walking. A combined soak run was not done.

## Owed (PC)
- Frame row: a squad walking far from the player builds up to 9 extra tiles around it, one ring tile per tick (lane fps rule). Measure a 5 km walk-back on the PC.
- Costa's call: should the squad rejoin the player on respawn?

## UPDATE 22:49Z: the fall is cloud-only, so squadwatch_v70 has nothing to fix on the PC. Recommend dropping it from the stack.
Claude1 (22:45Z): squadwatch's red does not fail on the PC's real rig. Measured in the cloud with the gauge's new floor line, red arm:
"deswalk on true, nav is desert **false**, floorwalk on true, Marines' floor mode CAPSULE x4, deswalk map_steps 0, nav free at spawn false".
- On the PC the soldiers' nav IS the desert nav. Desert soldiers walk on the height map (deswalk_v66: no gravity and no collision tiles; the sampler gives their height), so they never need tiles.
- A Marine thrown into the physics capsule and dropped more than 3 m below the floor is put back on the nearest free cell after 3 s (deswalk.after_slide "lost").
- The cloud rig's nav is not the desert nav, so its Marines were always physics capsules with no recovery. That is why SOAK2's Marines fell, and why the red fails only here.
- **No real-rig red exists for squadwatch.** Under the no-OFF rule it should be removed from the stack (diff 965a0ba1 not landed, or reverted), not shipped OFF.
- squadreturn_v70 (A2) does not depend on this. It is about where the squad is after a respawn and stays as is.
- SOAK2's "Marines fall below the world" finding is relabelled a cloud-rig artifact.

## Removal diff on PC main 9eafa8af (23:02Z): squadwatch_REMOVE_on_main_9eafa8af.diff (sha256 86e380a7)
- Removes the hook line in squad_v58.tick, fps/v70/squadwatch, data/v70/squadwatch.json, tests/v70squadwatch, the swreg entry and its docs/v70_switches.md row. It also corrects one comment in squadreturn.gd that blamed squadwatch for the fall.
- Also drop the PLAY_SAFE line `set REACH_SQUADWATCH_V70=off` from the PLAY_SAFE bat.
- Gates: swreg GREEN; covmap GREEN (220 switches). swdoc is RED on 9eafa8af before this diff too (stale docs table); it needs a `swdoc.py write` regardless.
- It is a code removal, so it lands only with Costa's OK, per the standing rule.

## Superseded (23:44Z): the removal on top of squadhold is squadwatch_REMOVE_on_squadhold_45d008d4.diff (sha256 0a2ef040); 86e380a7 no longer applies once squadreturn is removed. E4 evidence: QUEUE_NEXT/E4.
