# CRV17C B2: n20 LAN joiner snaps back on respawn / rifle hits refused after death (respawnsync_v70). Fiction: a video game.
Base: main 8d973774, Godot 4.7.2 Linux headless, cloud. Nothing pushed.
Patch: `B2_respawnsync_v70_on_8d973774.diff` (`git apply` at the repo root). Checked clean on 8d973774 alone AND on 8d973774 + CRV17 00, 12, 3, 5, 6, 8, 9, 13, 14, 15 + CRV17C A2.
Switch **respawnsync_v70**: env `REACH_RESPAWNSYNC_V70=on|off` wins, then `data/v70/respawnsync.json` = **true** (default ON). PLAY_SAFE.bat: `set "REACH_RESPAWNSYNC_V70=off"`.

## Verify lan_17 on main: what it covers, and what's left
- **Covered (measured, HOSTKILL row with the switch OFF = OK):** when the HOST's AI kills the joiner (world.on_proxy_hit), its copy goes to BaseRespawn.target and the joiner's own respawn goes to the same spot. 0.00 m apart, 1 death each side.
- **Remainder (measured, LOCAL row with the switch OFF = FAIL):** a death that the joiner's OWN game decides never reaches the host. That covers a hard landing (demo.gd:643), the joiner's own strike (strike/node.gd:584), a wreck while seated (vehnet.gd:1395), Titan Beetle splash (beetleguns.gd:332/349), ship_systems discharge, and local health below the host's record. The joiner respawns at the base, the host's copy stays at the death spot, the next snapshot is 750 m off, and the joiner is **snapped back to where it died** (snaps 1). Until it is snapped back, every rifle claim fails "not from the body" (world.gd:1358, 2 m limit across).

## Fix (OFF = old code exactly)
- `fps/v70/respawnsync/respawnsync.gd` (new): after its respawn, the joiner sends **T_RESPAWN = 45** (c->h, reliable ch 0) with its input seq, position and yaw. The id is free: world uses 20-27, 38, 40-41; vehnet 28-36 + 44; survnet 37; gearnet 60-61.
- Host: the spot must be within `accept_m` (30 m, GUESS) of BaseRespawn.target or the game start, or it is refused and logged. Otherwise the copy moves there, hp is set to 100 (a death is counted if the hp was below full), vehicle claims are released, and queued and late inputs from before the respawn are dropped.
- Joiner: clears its pending predictions from before the respawn. It reads no hp DROP until the host's record is full again (`hp_hold_s` 2 s max), so an old snapshot's hp can't cause a second death.
- Hooks: `vitals._recover_c1` and `foefire._player_up_c1` (one line each, after BaseRespawn.apply); `world.gd` (3 lines: type gate, host match, `_own_hp` first line).

## Gauge `tests/v70respawnsync/ri_respawnsync.gd` + `run_pair.sh` (measured, cloud, 2 real game processes, real ENet)
`GODOT=<godot> tests/v70respawnsync/run_pair.sh` (green); `... run_pair.sh off` (red, env off on both). This is the hangar row like net_core (flat floor), plus a floor at the base respawn spot (0, -50, 4), because the cloud has no terrain.
| Row | ON | red env=off |
|---|---|---|
| LOCAL: joiner's own game kills it at the start, respawns 750.9 m away at the base | 3 s later 0.00 m from its respawn, host copy 0.00 m, snaps 0, PASS | **FAIL**: snapped straight back to the death spot (snaps 1) |
| HOSTKILL (lan_17 keep row): host wounds 60, then kills | 0.00 m apart, deaths +1 / host 1, PASS | OK (lan_17 works) |
ON: `RESPAWNSYNC RESULT PASS`, exit 0. OFF: `RESPAWNSYNC RESULT FAIL LOCAL`, exit 1. Logs: `logs/gauge_on_*.log`, `logs/red_off_*.log`. Parse 0 errors (world, vitals, foefire, respawnsync, gauge; after --import).

## Second finding (NOT patched, needs a call)
A kill from FULL hp inside one snapshot interval (a single hit of 100 or more, or several hits within 50 ms) is invisible to the joiner. on_proxy_hit takes the hp 100 -> 0 -> 100 in one call, so every snapshot says 100 and `_own_hp` never sees the drop or the jump. The host moves its copy to the base; the joiner is snapped there with no death (no deathcam, no points loss). Seen while building the gauge: a single 5,000 hit did nothing on the joiner, which is why HOSTKILL wounds first. Fix idea: carry the host's death count in the player record (codec change, proto bump) or a reliable T_DIED. Claude1's call.

## Not measured / guesses
- accept_m 30 and hp_hold_s 2 are guesses. Not run in the desert or on 2 PCs. The PC row: on a joiner, jump off something high (or walk into your own strike) far from base, respawn, and fire at a soldier: no snap back, hits count.
- The joiner did not move on W key presses in this headless pair (the rows don't need walking: the hangar start is 750 m from the base spot).

## Ready to fold
1. `git apply B2_respawnsync_v70_on_8d973774.diff`. 2. PLAY_SAFE.bat `set "REACH_RESPAWNSYNC_V70=off"`. 3. Run the pair green and red as above (Linux; on Windows run the two godot lines from run_pair.sh by hand).
