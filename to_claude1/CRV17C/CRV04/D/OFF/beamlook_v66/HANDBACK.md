# OFF row beamlook_v66: flag REMOVED (2026-12-14T15:12:07Z, cloud, base PC main fec5a422). Supersedes the ON diff (moved to superseded_ON/).
Reason: look always on since Costa's 30 Nov 2026 01:28Z approval (via Claude1); the flag had no caller. BeamLook.enabled() was its only reader and nothing in the game called it; the Titan Beetle focus beam (fps/v67/beetleguns/beam_node.gd extends beamlook.gd) draws look 'both' regardless.

## Diff beamlook_v66_REMOVE_on_fec5a422.diff (sha e5e56609..., 4 files, git apply --check clean on fec5a422)
- fps/v66/beamlook/beamlook.gd: enabled() removed (file kept: the beam extends it); header notes the removal.
- data/v66/beamlook.json: "flags" block removed; comment notes it.
- data/v70/swreg.json: beamlook_v66 entry removed.
- tests/v66beamlook/probe_beamlook.gd: row "switch ships off" -> "no switch left" (no flags in file, no enabled()).
- Left: tests/operational/outside_frozen_2026-12-02.json dated coverage entry (harmless).

## Checks (cloud)
- probe_beamlook.gd after: 12/12 PASS (FAILS 0). probe_after.log. RED REACH_BEAMLOOK_CONTROL=violet_braid: FAILS 3. red_violet_braid.log
- probe_beetlegun.gd --gate=guns --secs=20 before vs after: identical BG- lines (both FAIL 6 in the cloud: the Beetle does not fire here, cloud art missing; nothing new). beetlegun_*.log. PC row: same gate on the PC tree, expect its usual result unchanged.
- PLAY_SAFE: none (no switch).
