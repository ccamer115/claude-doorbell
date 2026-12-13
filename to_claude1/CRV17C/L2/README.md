# CRV17C L2: rifle.gd:297 and rifle.gd:95 Nil errors = cloud-only noise (the rifle model file is missing in the cloud). No fix.

## Cause (measured)
- rifle.gd setup() line 114: `viewmodel = load("res://fps/assets/models/rifle.glb").instantiate()`. rifle.glb is not in the tracked tree (only its .import), so in the cloud the load fails ("Cannot open file res://.godot/imported/rifle.glb-...scn", logs/first_cause_noglb.txt) and setup stops there.
- viewmodel and muzzle_light stay null. Every frame then fails: render_frame line 95 (viewmodel.position) and tick line 297 (muzzle_light.light_energy). That is the ~34k lines J3 counted in 5 min; same in v3 and base.

## Proof: same 2,400-frame desert survival boot (8d973774 + main 895bbfae), with and without a stand-in rifle.glb (any placeholder glb, imported)
| | SCRIPT ERRORs | rifle.gd:95 | rifle.gd:297 |
|---|---|---|---|
| no rifle.glb (cloud as is) | 5,877 | 3,292 | 2,405 |
| stand-in rifle.glb | 179 | 0 | 0 |
The 179 left are other missing cloud art (combat.gd:108 belongs 124, vehicle_v58.gd:197 34, ...; logs/standin_rifle_script_error_sites.txt). rifle.gd:387 equip_v58 gives 1 line (another missing glb).

## Real bug in play?
No. On the PC and laptop rifle.glb is present (the game has shipped with it in every cut), so setup completes. No player view or unarmed soldier is involved: rifle.gd is the first-person gun only. A missing gun model would only happen in a broken install. Not worth a switch; if wanted later, a one-line null guard in setup() (return when the load fails) would stop the flood.

## For cloud runs
Drop any placeholder glb at fps/assets/models/rifle.glb and run --import once: the log noise drops from ~5,900 to ~180 SCRIPT ERRORs per 2,400 frames, so real errors stand out (S4 used this).
