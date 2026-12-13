# Backlog B4 (n17, Firebase auto turrets fire and show on the joiner): PARKED in the cloud, needs a machine with the Anvil art. Fiction: a video game.
Cloud, 13 Dec ~17:40Z. Tree = 8d973774 + every CRV17 patch + A3, flat height stand-ins, --import done. Nothing pushed.

## What was run (measured)
The real 2-process pair: host windowed (Xvfb, opengl3) + joiner headless, both `tests/v69lan/turret_sync.gd`, env from sync
to_claude2/sunday_lan/bats/SURVIVAL_HOST.bat / SURVIVAL_JOIN.bat (REACH_EXPORTED_V58 dropped), port 24611. Script: `pair_linux.sh`.
Host loaded in 124.6 s and hosted fine, but (host_turret_lines.txt):
  `FORTRESS GUNS: no Firebase Command after 1200 frames: none bound` and `SURVNET turrets: n=0 ... shots=0` every 5 s.
Cause: all 22 Anvil GLBs (from_claude1/models/dfb_buildings/..., incl. unsc_fb_command_R3.glb with YAW_MAIN/PITCH_MAIN/MUZZLE_*, YAW_AA_E/W)
and the 4 CTR_01_*.glb are gitignored art, absent in the cloud. With 0 turrets on the host, TUR-SYNC can't pass or fail. Run stopped.

## Not done, and why
A cloud stand-in rig (fake GLBs with the right node names for 3 auto guns + CTR-01) would test only the wire logic that the turret_sync
gauge already covered on 12 Dec, not n17 in play. Better spent on the laptop (has the art):
  host:   SURVIVAL_HOST env + `godot --path . --script res://tests/v69lan/turret_sync.gd`
  joiner: SURVIVAL_JOIN env + REACH_NET_CODE_V67=127.0.0.1:<port>, `--headless`, same script
  red:    host REACH_SURVNET_CONTROL=noturrets (TUR-SYNC must FAIL)
Code read (not run): survnet `_join_autoguns` resets tur_matching_ticks on a count mismatch and recovers once both sides have bound,
so the 12 Dec "0+2 vs 3+2" line before "FORTRESS GUNS 3 bound" is a start-up order race, not a lasting fault.
