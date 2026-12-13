# CRV17C A2: beacon before a stale mailbox address (beaconfirst_v70). Fiction: a video game.
Base: main 8d973774 (b0b31650 + main_from_b0b31650.diff + ac57a0e2_to_8d973774.diff), Godot 4.7.2 Linux headless, cloud. Nothing pushed.
Patch: `A2_beaconfirst_v70_on_8d973774.diff` (`git apply` at the repo root). Checked clean on 8d973774 alone AND on 8d973774 + CRV17 00, 12 (1+2+12), 3, 5, 6, 8, 9, 13, 14, 15 (no shared files).
Switch **beaconfirst_v70**: env `REACH_BEACONFIRST_V70=on|off` wins, then `data/v70/beaconfirst.json` flags.beaconfirst_v70 = **true** (default ON, Claude1 ruling 16:56Z). PLAY_SAFE.bat: add `set "REACH_BEACONFIRST_V70=off"`. Reader `fps/v70/beaconfirst/beaconfirst.gd`.

## Diagnosis (Astra CRV-02 #5, confirmed in code)
- `tools/buildloop/bats_lan/SURVIVAL_JOIN.bat:176` puts any mailbox address up to **30 min** old (`net_host_addr.txt`) into `REACH_NET_CODE_V67`.
- `fps/v67/net/boot.gd:66-69`: a non-empty code goes straight to `session.start_join(code)`; the LAN beacon listener is made **only** when there is no code.
- `session.gd:298-322` `_early_retry` re-joins `join_text` (the same old address) up to 20 times. So a host restarted at a new address, broadcasting on the LAN, is never heard. Confirmed by the red row below (old code: never welcomed).

## Fix (OFF = old code exactly)
- Bat: when the address came from the mailbox (no argument), also `set REACH_NET_CODE_SRC_V70=mailbox`; the echo says it is looking first. An address given to the bat is unchanged.
- `boot.gd`: join start split into `_join_side()`. Switch on + mailbox source: the beacon listener starts with the address as a **hint**, no join yet.
- `beacon.gd` (only with a hint; hint "" = old code path):
  - first matching-build beacon heard -> joins that host (as before);
  - no beacon in `wait_s` (3 s, data) or the beacon port can't be opened -> joins the mailbox address;
  - a beacon heard later while the mailbox join (incl. its early retries) was never WELCOMEd -> stops it and joins the beacon's host (same address -> keeps the attempt);
  - after a WELCOME on the mailbox address the listener closes, as the normal path does after linking.
- Not changed: codes typed in the lobby, the no-code path, the host side, mixed-build skipping (BEACON-MIXED still PASS).

## Gauge `tests/v70beaconfirst/ri_beaconfirst.gd` (measured, cloud, real ENet on localhost)
`godot --headless --path . -s res://tests/v70beaconfirst/ri_beaconfirst.gd` ; red: `REACH_BEACONFIRST_V70=off` in env.
| Row | Case | ON (PASS) | red env=off |
|---|---|---|---|
| STALE | mailbox addr dead, host beacons from 0.5 s | welcomed 656 ms on new host | **FAIL** never welcomed (stuck on old addr) |
| LATE | mailbox addr dead, host beacons from 6 s | mailbox tried at 3 s, beacon took over, welcomed 6,072 ms | **FAIL** never welcomed |
| FRESH | mailbox addr right, no beacon | welcomed 3,035 ms (3 s wait) | OK 55 ms |
| SAME | mailbox addr right + beacon | welcomed 607 ms, no take-over | OK |
| TYPED | address given to the bat (old), host beacons | kept, never replaced (as before) | OK |
ON: `BEACONFIRST RESULT PASS`, exit 0. OFF: `BEACONFIRST RESULT FAIL STALE, LATE`, exit 1. Lines: `logs/gauge_on.log`, `logs/red_off.log`. Parse check 0 errors on boot.gd, beacon.gd, beaconfirst.gd; `tests/v69lan/beacon_mixed.gd` PASS with the patch.

## Measured vs guessed
- Measured: the five rows above (one process, localhost, the beacon sent unicast to 127.0.0.1 by the gauge, not a real broadcast).
- Cost (measured): with the beacon blocked and the mailbox right, the joiner waits 3 s more before joining (FRESH 3,035 vs 55 ms). With the beacon working, it joins sooner than before (it no longer depends on the file at all).
- Not measured: two real machines on the LAN (a 2-PC row: restart the host so its address changes, keep a fresh mailbox file, run SURVIVAL_JOIN.bat with no argument: it must join the new address). The bat edit was not run on Windows here.

## Ready to fold on the PC
1. `git apply A2_beaconfirst_v70_on_8d973774.diff` at the repo root.
2. PLAY_SAFE.bat: `set "REACH_BEACONFIRST_V70=off"`. The LAN bats come from `tools/buildloop/bats_lan/` (SURVIVAL_JOIN.bat changed).
3. Gauge row above (green) + red row (env off, must FAIL STALE, LATE).
