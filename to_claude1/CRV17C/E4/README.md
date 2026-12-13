# CRV17C E4: vehicle seat races and 1-RTT seat ejections (vehnet.gd:764-808)

**Verdict:**
- **The 1-RTT ejection is by design, and it is gauged already.** A joiner boards its own copy at once, sends the claim, and the host has the last word. If the host says no ("seat taken"), the joiner is put out one round trip later. The pair gauge tests/v67vehnet/veh_pair.gd NET-VEH-REFUSE covers this, including the race where the copy let the joiner in. Stale answers are dropped (`rq != req_id`), and the claim and release travel in order on the reliable channel. While the joiner waits, its drive packets are ignored by the host (`drive[i]` only exists after the grant). I found nothing to fix there.
- **One real host-side seat race, fixed behind seatrace_v70 (ON in data).** The host's own player could take the seat a joiner was driving. possession.enter's swap path (a vehicle with an AI crew aboard) asked only the crew manager, which doesn't know about a joiner's seat. So E at a Warthog that a joiner drives, with an AI Marine on the gun, put the host player in the DRIVER seat as well. That makes two drivers on one hull: the joiner's T_VDRIVE and the host's own controls both move it. A vehicle with no crew was already safe, because `occupied` refused it.

## Fix (switch seatrace_v70)
- New `fps/v70/seatrace/seatrace.gd`. `remote_holds(v, role)` checks, on the LAN host only, whether vehnet's `seats` or `riders` table has a joiner in that role of that vehicle.
- `fps/systems/possession.gd` enter(): right after `role_v58 = CrewV58.swap_pick(vehicle)`, if a joiner holds that role, the result is "Seat taken" and nothing moves. This is the same check-first rule as FIXSEAT, so the crew is not swapped out.
- With SeatDoor on, door.enter calls this same possession.enter for the player, so both paths are covered.
- Off, or not on a LAN host, behaviour is exactly as before. The swap into a seat the AI holds is unchanged.
- `data/v70/seatrace.json` flags.seatrace_v70 = true. PLAY_SAFE line: `set REACH_SEATRACE_V70=off`.

## Gauge: tests/v70seatrace/seatrace.gd (measured, headless; uses the real possession.gd, the real vehnet node and seats table, and a stand-in vehicle and crew)
- ON: TWOSEAT refused with "Seat taken", and the crew is not touched. FREE (no joiner aboard): the same press takes the driver's seat from the crew. `SEATRACE RESULT PASS`.
- RED `--control=off` (REACH_SEATRACE_V70=off): the host player is seated in the joiner's driver seat ("Seat secured"). `SEATRACE RESULT FAIL TWOSEAT`.
- The exact lines are in gauge_on_lines.txt and red_off_lines.txt.

## Not done or left as is
- A joiner can't swap with an AI crew. The host answers "seat taken" for any AI-crewed vehicle, and the joiner's copy already shows it occupied (F_OCC), so it is refused locally with no ejection. That is a feature gap (Halo-style swap for joiners), not a race, so I left it as is.
- The pair (2-process) row for this case needs a crewed vehicle in the pair scene. The in-process gauge drives the real code paths.

## Files
E4_seatrace_v70.patch (APPLY CHECK OK on 8d973774 + the CRV17/17B/17C stack in this tree), README.md, gauge_on_lines.txt, red_off_lines.txt, SHA256.txt.
