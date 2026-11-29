# Reach Elite Minor • Round 1

![Bungie reference, new Minor and old Elite in matching views](Elite/Elite_reference.png)

**One candidate for Costa’s anatomy review.** [Legs at rest, crouched and in stride](Elite/Elite_legs.png) · [Head, four jaws and the Reach game close-up](Elite/Elite_head.png) · [20-second silent film at 1×](Elite/Elite.mp4)

The combat hunch puts the crown at **2.606 m**, the eye at **2.408 m** and the shoulder hump at **2.631 m**. The high ankle is 0.455 m off the floor and 0.447 m behind the knee. The separately straightened pose reaches 3.023 m. The side outline overlaps the Reach concept by **0.705 IoU**, and R11 I2 by **0.385**. The concept omits the near arm. The separate axial comparison scored 0.698. [Matched masks](Elite/Elite_silhouette.png) · [Measured landmarks](Elite/Elite_landmarks.png)

**15,704 visual triangles, seven materials and 16 convex hulls.** The Minor has two fingers and two thumbs per hand, thirteen detachable pieces of armour, and a full grey-brown body beneath them. The collision file has HEAD, TORSO and LIMBS zones. [Visual GLB](Elite/Elite_ELT01_R1.glb) · [Collision GLB](Elite/Elite_ELT01_R1_COLLISION.glb) · [Rest pivots, joint angles and review poses](Elite/REST_POSE.json)

## Three notes I expect

1. **Bring the jaws together around the mouth.** I removed the round rim and curved four tapered jaw tips inward. The revised close-up pairs the frontal opening with the Reach game face. [Face study](Elite/Elite_head.png)
2. **Keep the ankle and toe load visible in a sprint.** The whole left leg now fits the stride frame, including both toe tips and the ball marker. The greave stops above the hock. [Leg study](Elite/Elite_legs.png)
3. **Keep the shoulder mass above the skull without hiding the eyes.** The shoulder hump rises about 2.5 cm above the crown. The shortened rear helmet clears the shoulder in the neck sweep. [Spine and neck](Elite/Elite_sweep_axis.png) · [Same body at 50 m](Elite/Elite_desert_50m.png)

[Scale lineup](Elite/Elite_lineup.png) · [Four poses](Elite/Elite_poses.png) · [Three cameras](Elite/Elite_views.png) · [Lighting](Elite/Elite_light.png) · [Damage zones](Elite/Elite_hitbox.png) · [Four mounted guns](Elite/Elite_grips.png) · [Armour removal and reload](Elite/Elite_reload.png) · [Ten pictured Costa checks](Elite/Elite_COSTA_CHECK.md)

## File checks

| Gate | Candidate | Planted control |
|---|---|---|
| 1. Rigid contract | PASS · 38 rigid nodes, including the right-hand grip | FAIL · ToeL renamed |
| 2. Head height and eye | PASS · Head 2.606 m, eye 2.408 m | FAIL · root scale ×1.10 |
| 3. Digitigrade leg | PASS · Ankle 0.455 m, knee 0.231 m forward of hip | FAIL · ground-level ankle and reversed knee |
| 4. Joint sweep | PASS · 23 hinges × 21 positions, 18/18 knee-cap samples occupied | FAIL · ShinL cap removed |
| 5. Full silhouette | PASS · Reach 0.705, R11 I2 0.385 | FAIL · R11 I2 picture as candidate |
| 6. Head hulls | PASS · Skull and both jaw envelopes cover all four moving jaws | FAIL · head hulls moved to chest |
| 7. Minor remove and reload | PASS · 13 armour children detached and reloaded, zero body changes | FAIL · one torso vertex moved 36 mm |
| 8. Convex tagged collision | PASS · 16 hulls, bidirectional sampled maximum 0.0521 m | FAIL · concave L-shaped mesh |
| 9. Budget and slivers | PASS · 15,704 triangles, seven materials, zero slivers | FAIL · 0.1° sliver |
| 10. Armour style | PASS · Armour 64% planar, Wraith 50%, Hunter 75%, Skirmisher 67% | FAIL · hard box armour |
| 11. True scale lineup | PASS · Six subjects on one ground line | FAIL · Marine I5 scaled ×1.10 |
| 12. Same native model across cameras | PASS · One reimport hash in all three camera records | FAIL · Marine substituted at third person |
| 13. Grip and aim | PASS · Four mounted final guns within 0.001 m of the palm socket | FAIL · mounted gun rotated 90° |

[Actual readings and all planted failures](evidence/gates.json) · [Check calibration and tolerances](evidence/CALIBRATION.md) · [Arm sweeps](Elite/Elite_sweep_arms.png) · [Leg sweeps](Elite/Elite_sweep_legs.png) · [Jaw sweeps](Elite/Elite_sweep_jaws.png)

**Legacy result.** The untouched soldier checker returned FAIL for hierarchy, triangle budget, foot-centre direction and straight chains. Nine checks passed, including head span. R11 I2 contained 9,056 triangles under Costa’s later exception. The stock checker uses the earlier 6,000 default. [Unedited output](evidence/legacy.txt)

**Limits.** The rear reference is an early thruster paintover. Picture cameras and covered joint locations are approximate. Collision fit and movement use sampled measurements. The upright study exceeds the usual species range because the project calls for a 2.60 m head in a combat hunch. Cross-rank swaps await Round 2. This presentation is awaiting Costa’s art decision. Game status is **not bound**. [Sources](Elite/PROVENANCE.md) · [Opinion and proportions](evidence/ELT-01_ROUND1_OPINION.md) · [File data](FILE_DATA.json) · [SHA-256 register](SHA256SUMS.txt)
