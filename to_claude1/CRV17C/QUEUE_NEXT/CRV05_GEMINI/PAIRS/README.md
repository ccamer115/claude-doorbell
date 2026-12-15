# CRV05-GEMINI two-machine (real ENet) checks: bombroof #3, crewseat #1, pilotlost #2 (15 Dec, cloud)
Base: 11273cdc + v6 + v7a + engoffclear + engoffpause + G8 + G1 + G2 (local tag gem2 86babf5c). Apply PAIRS_on_gem2.diff after G2_pilotlost_on_G1.diff.
All runs: host + joiner as 2 headless Godot 4.7.2 processes on localhost ENet, respawnauth hangar rig (no desert art in cloud).

## 1. bombroof_v70 (#3): PASS, no fix needed
tests/v70bombpair (diff bombpair/BOMBPAIR_tests_on_item3.diff, tests only, needs item3_bombroof_on_v7a.diff). Real surv.drop_bomb -> survnet mirror.
ON: ROOF 8.50/8.50, BRIDGE 30.50/30.50, OPEN 0.50/0.50, MOVING (30 m/s release) 8.50/8.50 m up, host vs joiner 0.000 m apart.
Red off (both): every burst at -49.5 (falls through). Red joinoff: host right, joiner -49.5, 58-80 m apart.

## 2. crewseat_v70 (#1): REAL GAP FOUND AND FIXED
The pair showed a joiner could NOT board a Warthog the host drives: possession.enter refused "Seat unavailable" locally (vehicle occupied, no AI crew),
so the host's crew-row code never got a claim. Same the other way (host player can't board a joiner-driven Warthog).
Fix (inside crewseat_v70, no new switch): crewseat.lan_pick (nearest seat role by board point, on LAN, a crewed ground vehicle other humans hold;
the host's claim answer still decides) + crewseat.lan_left (leaving a LAN crew seat while another human stays: vehicle stays occupied, seat role
back to driver, no stop()). Hooks: possession.enter (1 line + role set), exit_vehicle and release (1 branch each).
tests/v70crewpair/run_pair.sh: host drives + joiner gunner C1-C7 PASS; CP_MODE=hostgun (joiner drives + host gunner) H1-H4 PASS.
Reds (REACH_CREWSEAT_V70=off): C2 C3 C5 C6 C7 FAIL; hostgun H2 H3 FAIL. Pre-fix gem2 ON also failed C2 C3 C5 (logs).
Rig note: the host simulates joiner bodies from inputs, so the rig places the joiner body on both machines (a teleport alone never reaches the host).

## 3. pilotlost_v70 (#2): crash half PASS after a new fix; rider-exit half DROPPED
- Rider bail: tests/v70pilotpair PP_MODE=bail, a joiner in the Pelican chin-gun door row, nobody flying, craft 15 m up drifting 6 m/s: E works
  ON and OFF. vehsweep_exit_v66 (ON since Costa 28 Nov) already lets anyone out of a moving craft; my rider_free was redundant (and would have
  allowed an exit in space). Removed: pilotlost.rider_free, its possession hook, gauge rows PL4-PL6. My earlier diagnosis of that half was wrong.
- Crash fate: PP_MODE=crash (real crash/mgr.on_destroyed with the joiner aboard). Host side killed it, but the JOINER NEVER DIED on its own
  machine: world.on_proxy_hit puts hp back to 100 in the same frame, so a one-hit kill from full health reads 100 -> 100 (no drop). Any single
  host-side hit of 100+ on a full-health joiner has the same bug.
  NEW deathsync_v70 ON (fps/v70/deathsync, data/v70/deathsync.json): the host ORs the joiner's death count into its player record flags
  (bits 16/32 = deaths mod 4, bit 64 = present); the joiner dies once per step; the old "hp back to full" guess stands down while present.
  Pair crash ON P0-P3 PASS; red dsoff P2 FAIL (joiner deaths_seen 0); red pilotlost off P1 P2 FAIL. Gauge tests/v70deathsync 7/7, red fails DS1 DS3 DS5 DS6.
PLAY_SAFE: add set "REACH_DEATHSYNC_V70=off" (bat here: PLAY_SAFE_11273cdc_v7_pairs.bat). Rig note: the cloud hangar has no ship hull, so
exterior.is_space() calls the rig space; the rig keeps the Pelican's in_space false on both machines.

## Gates on the full tree (logs/gates): hdr 218, swreg, swdoc, readers, gaugecov 231, u5scan, growscan, deadcode, covmap 251, playsafe 244 GREEN.
Regression: tests/v70netpair/run_all.sh GREEN after the change (logs/netpair_all2.log); crewseat, pilotlost, seatrole, seatconfirm, seatrace,
netauth2, netred2 gauges GREEN.
## PC rows owed
P-CS: LAN, 2 machines: host drives a Warthog, friend boards the gunner seat and fires; then swap (friend drives, host guns); driver gets out, gunner stays.
P-DS: LAN: friend rides a Pelican door seat, host crashes it hard (destroyed): friend's screen shows death and respawn.
