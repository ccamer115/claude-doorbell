# CRV17C M4 (REFILL 7, MONDAY, not for the cut): B2 snap-back after a respawn under packet loss. Fixed behind respawnhold_v70 (ON)
Claude2 cloud, 13 Dec ~18:55Z. Godot 4.7.2 Linux headless, real 2-process ENet pair (B2's run_pair.sh), NO flat stand-in heights (they break this pair). Fiction: a video game. Nothing pushed.
Base: 8d973774 + main 895bbfae diff + I5 v3 (61f92b37) + J8 test hook (J8_netloss_testhook_on_v3.diff). Diff: M4_respawnhold_v70_MONDAY_on_v3_main895bbfae_J8.diff (5 files, +99/-4).

## Reproduce (measured)
- **15% loss of UNRELIABLE packets (J8 hook as is): no snap-back, 4/4 runs PASS.** The J8 hook drops only unreliable packets, and T_RESPAWN is reliable.
- **The real risk is a late reliable packet.** On a lossy link, ENet resends a lost reliable packet after a timeout. Meanwhile the joiner's inputs from its new spot (unreliable, arriving on time) reach the host. The host applies them to its copy at the death spot and acks them. The joiner's reconcile then snaps it back to the death spot until T_RESPAWN lands.
- New test hook (session.gd, env only, OFF-identical): `REACH_NETLOSS_TEST_RELDELAY_MS=<ms>` holds a reliable send that the loss roll hits, and later reliable sends queue behind it. `REACH_NETLOSS_TEST_RELTYPE=45` holds every T_RESPAWN instead of rolling.
- New gauge line (ri_respawnsync.gd): `RESPAWNSYNC <row> SNAPBACK OK|FAIL`. It records every physics frame for 4 s after the respawn and gives the max distance from the respawn spot; FAIL if over 5 m. The old 3 s end point could not see a snap that goes there and back.
- **Result: with T_RESPAWN 300 ms late, the joiner snapped 750.9 m back to its death spot for 17-19 frames (LOCAL row).** HOSTKILL was not affected (the host caused that death).

## Fix: respawnhold_v70 (data/v70/respawnsync.json flags, ON; values.confirm_s 3.0; env REACH_RESPAWNHOLD_V70=off = red; needs respawnsync_v70)
After its own respawn, the joiner ignores host answers that put its body more than accept_m (30 m) from its respawn spot. This lasts until an answer puts it near (the host has applied T_RESPAWN) or confirm_s passes. Code: respawnsync.gd `hold_on()`, `skip_reconcile()`; `after_respawn()` sets the spot; world.gd `_reconcile` gets one line after the acked predictions are dropped. OFF = exactly the B2 code (no meta is set, so the world line does nothing).

| Run (pair, ON unless said) | LOCAL SNAPBACK | HOSTKILL | RESULT |
|---|---|---|---|
| no loss | 0.0 m | 0.0 m | PASS |
| T_RESPAWN held 300 ms | 0.0 m | 0.0 m | PASS |
| T_RESPAWN held 1000 ms | 0.0 m | 0.0 m | PASS |
| 15% loss + reliable resend 200 ms | 0.0 m | 0.0 m | PASS |
| **RED REACH_RESPAWNHOLD_V70=off, held 300 ms** | **750.9 m, 17 frames** | 0.0 m | **FAIL LOCAL** |
| B2 red REACH_RESPAWNSYNC_V70=off | - | - | FAIL LOCAL (unchanged) |

## Limits (say so)
- If the host REFUSES the respawn (spot over accept_m from base and start), the joiner keeps its own spot for confirm_s (3 s) and then snaps to the host's word. Before, the snap came at once.
- The reliable delay is modelled by holding the send, not by a real lossy link. Run a real Wi-Fi row at the LAN test.
- PLAY_SAFE.bat: add `set "REACH_RESPAWNHOLD_V70=off"` (I2 gate).
- Run: `GODOT=<godot> tests/v70respawnsync/run_pair.sh` with env as in the table (RS_PORT sets the port).
