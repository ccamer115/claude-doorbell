# FFX02 runtime gaps seen on the Cicada test (Claude2, 10 Dec 2026; for R4B_ON_CHECK). Laptop fold copy, ffx02_hullparts_v66 ON, crumple stills CICMERGE_crumple_*.jpg

1. **No darkening on merged parts.** fps/v66/crash/hulldmg.gd:336 `_darken` returns when `m.mesh == null`. A merged part is a mesh-less part_bone node (fps/v66/ffx02/part_bone.gd:5, `extends MeshInstance3D` with no mesh), and the skinned drawing (FFX02_SKINNED) is skipped by fps/v66/ffx02/hull.gd:27 `skip()`. So crumpled areas keep their clean colour.
2. **Child parts do not follow a squashed parent part.**
   - fps/v66/ffx02/part_bone.gd:16-18 marks a part's bone dirty only when that part's OWN local transform or visibility changes.
   - fps/v66/ffx02/skin_follow.gd:33 `dirty()` and :66 re-pose only the dirty parts. The child's pose (:69-83 `_pose_part`, the chain up to its rig) is never recomputed when an ancestor part is squashed.
   - The hidden test at :80 also reads only the part's own `visible`, not its ancestors'.
3. **Squash/skew lost in bone poses (likely cause of the wrong belly shape and the vanished chin gun after a belly hit).**
   - hulldmg.gd:313-332 `_squash` writes a sheared, non-uniformly scaled basis (`skew * sq * rest.basis`).
   - skin_follow.gd:56 and :83 pass it to `set_bone_pose()`. Skeleton3D stores a bone pose as position + rotation + scale, so the shear can't be kept and the decomposition comes out wrong.
   - GUESS: shown by the stills, not traced bone by bone.
4. Where it shows: the Cicada belly crumple from below is 39% of pixels off, against 0.02/255 with no damage. The nose and wing show the missing darkening.
5. The R4b (drawbridge_r4b_skin.scn) uses the same three files, so it likely has the same gaps with ffx02_hullparts_v66 ON. Not measured on the R4b.
