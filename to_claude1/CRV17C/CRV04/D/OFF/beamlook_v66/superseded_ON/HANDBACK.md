# OFF row beamlook_v66: ON in data (2026-12-14T15:10:38Z, cloud, base PC main fec5a422)
Look 'both' (new hue + single pulsing core) approved by Costa 30 Nov 2026 01:28Z via Claude1 (data/v66/beamlook.json _comment).

## Finding
BeamLook.enabled() (fps/v66/beamlook/beamlook.gd:27, the only reader of the flag) has NO caller in the game. The approved look already ships: the Titan Beetle focus beam (fps/v67/beetleguns/beam_node.gd) extends beamlook.gd and draws 'both' whenever beetleguns fires. So OFF never turned anything off; ON makes the data match what plays. No behaviour change.

## Change (diff beamlook_v66_ON_on_fec5a422.diff, sha 4242ea5e..., 2 files, applies clean)
- data/v66/beamlook.json: flag true + note.
- tests/v66beamlook/probe_beamlook.gd: row "switch ships off" -> "switch ships on".

## Checks (cloud, probe_beamlook.gd, no game load)
- ON: 12/12 PASS (RESULT FAILS 0). probe_on.log
- RED REACH_BEAMLOOK_CONTROL=violet_braid: FAILS 3 (hue, braid, pulse). red_violet_braid.log

## PLAY_SAFE
set "REACH_BEAMLOOK_V66=off" would do nothing (no reader). Not added. If the PC wants a real off switch for the beam look, that is a new hook in beetleguns (not built: the look is approved).
