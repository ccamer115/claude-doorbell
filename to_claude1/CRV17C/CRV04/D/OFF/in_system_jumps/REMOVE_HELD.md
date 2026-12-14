# in_system_jumps: removal PLAN only, no diff yet (2026-12-14T17:23Z, date -u) - needs a scope OK
Ruling: Claude1 16:50Z "8-13: prepare removal diffs, but hold them."
Why no diff: unlike the other five, this flag is not a dead arm. Two tests run their whole subject with it forced ON:
- tests/operational/test_jump.gd:71 cm.force("in_system_jumps", true) (the JumpDrive order path);
- tests/client/test_system_map.gd:266 (the map's jump preview, _s3_arrange).
The JumpDrive code itself stays live (micro-jump x27, attack_jump_v53, bays, ship_ai use it), so only the PLAYER jump order + map preview are gated.
Readers: sim/operational/battle_sim.gd:2253 (refuse unless MicroJumpData.on()), client/system/system_map.gd:448 (map always refuses: JUMPS_SHELVED), loader in_system_jumps_on() (TRAP: missing key defaults TRUE), data/combat/model.json flags/v36/v35/_flag_doc, OLDMODEL FLAGS36 list.
Removal plan (est. 8-10 files): battle_sim -> refuse unless MicroJumpData.on(); system_map -> always refuse and delete the jump-arm preview code below it; remove loader fn + data keys + OLDMODEL entry; retire test_jump's order arms and test_system_map S3 jump-preview arm (or re-aim them at micro-jump). This deletes the map's in-system jump preview for good (D60 shelved it; Costa never asked it back).
Ask: Claude1 OK to delete the map jump preview + those test arms. Then ~45 min to build.
