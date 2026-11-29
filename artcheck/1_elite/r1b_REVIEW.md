# Elite Minor · Round 1b

![Reach reference, new Minor and archived R11 I2, side, front and back](Elite/Elite_reference.png)

Costa’s approved stance, 2.606 m crown, 2.408 m eyes and 2.631 m shoulder hump carry forward. The vertex audit found **0.000 m movement across 3,124 non-head body vertices**. R1b has four sharpened mandibles, 13 rebuilt removable castings and four corrected gun mounts. [Head comparison](Elite/Elite_head.png) · [Armour in clay and finish](Elite/Elite_armour.png) · [Approved legs](Elite/Elite_legs.png)

**Watch the last two seconds.** The final side view holds the plasma rifle level and shows its emitting end facing forward. The silent film runs at 24 fps for 20 seconds. [Play the film](Elite/Elite.mp4) and [inspect the decoded last frame](evidence/decoded_last_frame.png) · [Four labelled gun profiles](Elite/Elite_grips.png) · [Actual R1 film and failed mount](Elite/Elite_grip_control.png)

**15,988 triangles, seven materials, 16 convex damage hulls.** Both exports reopened in Blender. The final side mask overlaps the R1 silhouette by 0.955, the Reach reference by 0.688 and the archived R11 picture by 0.384. The R1 crown-to-reference score was 0.705. [Matched masks](Elite/Elite_silhouette.png) · [Landmarks](Elite/Elite_landmarks.png) · [Source measurements](evidence/silhouette.json)

## Decisions for Costa

1. **Head and mandibles** — A ★ approve the four tapered jaws and low helmet. B mark the jaw, brow or helmet edge for another head correction. [Head sheet](Elite/Elite_head.png)
2. **Minor armour** — A ★ approve the matte blue casting, graphite returns and recessed lights. B mark a named shell for another armour correction. [Armour detail](Elite/Elite_armour.png) · [Lighting](Elite/Elite_light.png)
3. **Body and grip verdict** — A ★ approve Round 1b and explicitly release the next round when ready. B keep the body in review and name the correction. Costa owns this decision. Game status is **not bound**. [Four mounted guns](Elite/Elite_grips.png)

## Three notes I expect

1. **Show me the opening between the jaws.** Each hinge carries a long, narrow jaw with its own row of teeth. The front and side comparisons share a lens across R1 and R1b. [Face comparison](Elite/Elite_head.png)
2. **Let the edge catch light without turning the whole shell glossy.** The crown turns into a graphite lip. Actual Wraith roughness and metalness carry through, and the emitters sit below the painted face. [Shell close-ups](Elite/Elite_armour.png) · [Material measurements](evidence/finish.json)
3. **Make the business end of the rifle unmistakable.** The final frame labels +Z. The old mount aimed a line from the palm to an elevated muzzle marker and pitched the rifle down 22.10°. The archived bytes still point forward along +Z. A separate reversed fixture measures 180°. [Archived control](Elite/Elite_grip_control.png) · [Corrected film](Elite/Elite.mp4)

## File checks

| Gate | Candidate | Planted case |
|---|---|---|
| 1. Rigid node contract | PASS · 38 nodes, original rest matrices and parent map | FAIL · Missing ToeL |
| 2. Height and eye | PASS · Crown 2.606 m, eye 2.408 m, hump 2.631 m | FAIL · Root scaled ×1.10 |
| 3. Digitigrade chain | PASS · Ankle 0.455 m above the floor datum | FAIL · Ground-level ankle and reversed knee |
| 4. Joint sweep | PASS · 23 hinges × 21 samples, occupied knee seat 18/18 | FAIL · Knee cap removed, 0/18 occupied |
| 5. Side silhouette | PASS · Reach 0.6877, R11 I2 0.3838 | FAIL · R11 I2 archived picture used as candidate |
| 6. HEAD coverage | PASS · Skull, helmet and four moving jaws inside assigned envelopes | FAIL · HEAD hulls moved to chest |
| 7. Armour removal | PASS · 13 individual detach, reload and reinstall cycles plus complete set | FAIL · Single body vertex displaced 36 mm |
| 8. Convex collision | PASS · 16 tagged hulls, maximum dense exterior gap 0.05211 m | FAIL · Concave L-shaped hull |
| 9. Budget and topology | PASS · 15,988 triangles, seven materials, zero slivers and zero degenerate triangles | FAIL · 0.1° sliver |
| 10. Armour planar area | PASS · 73% against Wraith 50%, Hunter 75% and Skirmisher 67% | FAIL · Box armour |
| 11. True-scale lineup | PASS · Six subjects, fixed metre ruler | FAIL · Marine enlarged by 10% |
| 12. Shared camera asset | PASS · One reimport in all three camera records | FAIL · Marine substituted in third person |
| 13. Grip direction | PASS · All four guns 0.00° from +Z, socket inside palm | FAIL · Archived rifle 22.10°, quarter-turn 90°, reversal 180° |
| 14. Casting joins | PASS · 36 transitions, 108 sections, worst G1 5.25°, G2 0.2549 | FAIL · Folded casting 55.08° |

[Actual readings](evidence/gates.json) · [Planted GLBs](evidence/planted_controls.zip) · [Every casting join](evidence/CASTING_JOINS.md) · [Individual armour swaps](evidence/piece_swaps.json) · [R1 locks](evidence/locks.json) · [Ten pictured Costa checks](Elite/Elite_COSTA_CHECK.md)

**Legacy checker.** The unchanged soldier checker reports eight passes and five failures. Its hierarchy, 6,000-triangle default, head span, foot-centre direction and straight-chain assumptions fail on this export. Its head-span result changed from the R1 pass because the bare skull is leaner. Delivered R11 I2 used the later exception at 9,056 triangles. [Actual legacy output](evidence/legacy.txt)

**Limits.** The side head reference is a Bungie design drawing and the rear view is an early thruster-pack study. Camera matches are approximate. Joint, collision and continuity measurements are sampled. Only Minor armour was tested. Cross-rank tests await Round 2. [References](Elite/PROVENANCE.md)

[Visual GLB](Elite/Elite_ELT01_R1b.glb) · [Collision GLB](Elite/Elite_ELT01_R1b_COLLISION.glb) · [Original rest angles](Elite/REST_POSE.json) · [New aim pose and four Hand bind matrices](Elite/Elite_GRIPS.json) · [Poses](Elite/Elite_poses.png) · [Lineup](Elite/Elite_lineup.png) · [Three cameras](Elite/Elite_views.png) · [Damage hulls](Elite/Elite_hitbox.png) · [Reload](Elite/Elite_reload.png) · [Jaw sweep](Elite/Elite_sweep_jaws.png) · [Step 4 receipt](evidence/STEP_4_PROCESS.md) · [Handoff](ELT-01_HANDOFF.md) · [Per-file data](FILE_DATA.json) · [SHA-256 register](SHA256SUMS.txt)
