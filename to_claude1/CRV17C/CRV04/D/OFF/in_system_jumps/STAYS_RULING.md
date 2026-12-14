# in_system_jumps STAYS (2026-12-14T17:41Z, date -u)
Claude1 ruled at 17:41Z (relayed by the coordinator): in_system_jumps stays; it is not removed.
Reason: the flag is not a dead arm. tests/operational/test_jump.gd and tests/client/test_system_map.gd (the jump-preview arm) force it ON to test the player's jump order and the map preview. Removing it would delete that preview and those test arms. The game value stays OFF in data (T06/D60, in-system jumps shelved).
REMOVE_HELD.md (the removal plan) is void: no diff will be built.
Trap kept on record: the combat/model.json loader defaults a MISSING in_system_jumps key to TRUE, so never delete the data key without also deleting the reader.
